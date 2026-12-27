// NON VÉRIFIÉ SUR APPAREIL : compile, mais le Bluetooth ne se teste qu'avec
// deux téléphones réels.
package com.friendslocalizer.friends_localizer

import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothGattDescriptor
import android.bluetooth.BluetoothGattServer
import android.bluetooth.BluetoothGattServerCallback
import android.bluetooth.BluetoothGattService
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.bluetooth.le.AdvertiseCallback
import android.bluetooth.le.AdvertiseData
import android.bluetooth.le.AdvertiseSettings
import android.bluetooth.le.BluetoothLeAdvertiser
import android.bluetooth.le.BluetoothLeScanner
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanFilter
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.ParcelUuid
import android.util.Log
import java.io.ByteArrayOutputStream
import java.util.UUID

/**
 * Service de premier plan qui exécute le mesh Bluetooth entre téléphones proches.
 *
 * Chaque téléphone joue les deux rôles à la fois :
 *  - « périphérique » : il s'annonce et expose une caractéristique NOTIFY/WRITE ;
 *  - « central » : il cherche les autres, s'y connecte et s'abonne.
 * Une trame est envoyée sur TOUS les liens ouverts, dans les deux sens (le
 * moteur de mesh, côté Dart, élimine les doublons).
 *
 * Une trame (~300 octets) dépasse ce qu'un paquet Bluetooth transporte : elle
 * est découpée en morceaux, chacun précédé d'un octet (bit 0 = premier morceau,
 * bit 1 = dernier), puis recollée à l'arrivée. Les envois sont mis en file par
 * lien : Android n'accepte qu'un paquet à la fois.
 *
 * Tout l'état est manipulé sur le fil principal (les callbacks Bluetooth, qui
 * arrivent sur d'autres fils, y sont renvoyés).
 */
@SuppressLint("MissingPermission") // permissions vérifiées par BleMeshPlugin avant le démarrage
class BleMeshService : Service() {

    companion object {
        val SERVICE_UUID: UUID = UUID.fromString("0000fe40-0000-1000-8000-00805f9b34fb")
        val CHAR_UUID: UUID = UUID.fromString("0000fe41-0000-1000-8000-00805f9b34fb")
        val CCCD_UUID: UUID = UUID.fromString("00002902-0000-1000-8000-00805f9b34fb")
        const val CHANNEL_ID = "fl_ble"
        const val NOTIF_ID = 42
        const val TAG = "BleMesh"

        private const val FLAG_FIRST = 1
        private const val FLAG_LAST = 2
        private const val DEFAULT_MTU = 23
        private const val WANTED_MTU = 517
        private const val MAX_FRAME = 4096
        private const val MAX_QUEUE = 512
        private const val MAX_CENTRAL_LINKS = 6

        /** Pont vers le plugin pour remonter les événements vers Dart. */
        @Volatile var listener: BleMeshListener? = null

        /** Instance courante du service, pour que le plugin appelle `broadcast`. */
        @Volatile var instance: BleMeshService? = null
    }

    /** Un lien ouvert avec un voisin (dans un sens donné). */
    private inner class Peer(val sendChunk: (ByteArray) -> Boolean) {
        var mtu = DEFAULT_MTU
        var ready = false
        var busy = false
        val queue = ArrayDeque<ByteArray>()
        val rx = ByteArrayOutputStream()
        var rxActive = false

        fun enqueue(frame: ByteArray) {
            if (!ready) return
            val size = (mtu - 3 - 1).coerceAtLeast(1) // 3 octets d'en-tête ATT + 1 de drapeaux
            val count = (frame.size + size - 1) / size
            if (queue.size + count > MAX_QUEUE) return // lien saturé : on jette la trame
            var offset = 0
            for (i in 0 until count) {
                val len = minOf(size, frame.size - offset)
                val chunk = ByteArray(len + 1)
                var flags = 0
                if (i == 0) flags = flags or FLAG_FIRST
                if (i == count - 1) flags = flags or FLAG_LAST
                chunk[0] = flags.toByte()
                System.arraycopy(frame, offset, chunk, 1, len)
                queue.addLast(chunk)
                offset += len
            }
            pump()
        }

        fun pump() {
            if (busy) return
            val chunk = queue.removeFirstOrNull() ?: return
            busy = try { sendChunk(chunk) } catch (e: Exception) { false }
            if (!busy) queue.clear() // envoi refusé : on abandonne ce qui attendait
        }

        fun sent() {
            busy = false
            pump()
        }

        fun receive(chunk: ByteArray) {
            if (chunk.isEmpty()) return
            val flags = chunk[0].toInt()
            if (flags and FLAG_FIRST != 0) {
                rx.reset()
                rxActive = true
            }
            if (!rxActive) return // milieu d'une trame dont on a raté le début
            rx.write(chunk, 1, chunk.size - 1)
            if (rx.size() > MAX_FRAME) {
                rx.reset()
                rxActive = false
                return
            }
            if (flags and FLAG_LAST != 0) {
                val frame = rx.toByteArray()
                rx.reset()
                rxActive = false
                listener?.onFrame(frame)
            }
        }
    }

    private val main = Handler(Looper.getMainLooper())
    private var adapter: BluetoothAdapter? = null
    private var advertiser: BluetoothLeAdvertiser? = null
    private var scanner: BluetoothLeScanner? = null
    private var gattServer: BluetoothGattServer? = null
    private var notifyChar: BluetoothGattCharacteristic? = null

    /** Liens où JE suis périphérique (clé = adresse du central). */
    private val serverPeers = HashMap<String, Peer>()

    /** Liens où JE suis central (clé = adresse du périphérique). */
    private val clientPeers = HashMap<String, Peer>()
    private val clientGatts = HashMap<String, BluetoothGatt>()

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        try {
            // Android 14 (API 34) exige le type de service dans l'appel startForeground
            // dès lors que le manifeste déclare foregroundServiceType.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    NOTIF_ID, buildNotification(),
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE
                )
            } else {
                startForeground(NOTIF_ID, buildNotification())
            }
            val mgr = getSystemService(Context.BLUETOOTH_SERVICE) as BluetoothManager
            val a = mgr.adapter
            adapter = a
            if (a == null || !a.isEnabled) {
                Log.w(TAG, "Bluetooth éteint ou absent")
                stopSelf()
                return
            }
            startPeripheral(mgr, a)
            startCentral(a)
            instance = this
        } catch (e: Exception) {
            Log.e(TAG, "démarrage impossible", e)
            stopSelf()
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int = START_NOT_STICKY

    override fun onDestroy() {
        instance = null
        try { advertiser?.stopAdvertising(advertiseCallback) } catch (_: Exception) {}
        try { scanner?.stopScan(scanCallback) } catch (_: Exception) {}
        try { gattServer?.close() } catch (_: Exception) {}
        clientGatts.values.forEach { try { it.close() } catch (_: Exception) {} }
        clientGatts.clear()
        clientPeers.clear()
        serverPeers.clear()
        super.onDestroy()
    }

    // ---- Rôle PÉRIPHÉRIQUE : annonce + serveur GATT ----

    private fun startPeripheral(mgr: BluetoothManager, a: BluetoothAdapter) {
        val server = mgr.openGattServer(this, gattServerCallback) ?: return
        val service = BluetoothGattService(SERVICE_UUID, BluetoothGattService.SERVICE_TYPE_PRIMARY)
        val ch = BluetoothGattCharacteristic(
            CHAR_UUID,
            BluetoothGattCharacteristic.PROPERTY_NOTIFY or
                BluetoothGattCharacteristic.PROPERTY_WRITE or
                BluetoothGattCharacteristic.PROPERTY_WRITE_NO_RESPONSE,
            BluetoothGattCharacteristic.PERMISSION_WRITE
        )
        ch.addDescriptor(
            BluetoothGattDescriptor(
                CCCD_UUID,
                BluetoothGattDescriptor.PERMISSION_READ or BluetoothGattDescriptor.PERMISSION_WRITE
            )
        )
        service.addCharacteristic(ch)
        server.addService(service)
        gattServer = server
        notifyChar = ch

        advertiser = a.bluetoothLeAdvertiser
        val settings = AdvertiseSettings.Builder()
            .setAdvertiseMode(AdvertiseSettings.ADVERTISE_MODE_BALANCED)
            .setConnectable(true)
            .setTxPowerLevel(AdvertiseSettings.ADVERTISE_TX_POWER_HIGH)
            .build()
        val data = AdvertiseData.Builder()
            .addServiceUuid(ParcelUuid(SERVICE_UUID))
            .build()
        advertiser?.startAdvertising(settings, data, advertiseCallback)
    }

    private val advertiseCallback = object : AdvertiseCallback() {
        override fun onStartFailure(errorCode: Int) {
            Log.e(TAG, "advertise failed: $errorCode")
        }
    }

    @Suppress("DEPRECATION")
    private fun notifyChunk(device: BluetoothDevice, chunk: ByteArray): Boolean {
        val server = gattServer ?: return false
        val ch = notifyChar ?: return false
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            server.notifyCharacteristicChanged(device, ch, false, chunk) ==
                android.bluetooth.BluetoothStatusCodes.SUCCESS
        } else {
            ch.value = chunk
            server.notifyCharacteristicChanged(device, ch, false)
        }
    }

    private val gattServerCallback = object : BluetoothGattServerCallback() {
        override fun onConnectionStateChange(device: BluetoothDevice, status: Int, newState: Int) {
            if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                main.post {
                    serverPeers.remove(device.address)
                    rxOnlyPeers.remove(device.address)
                    pendingMtu.remove(device.address)
                }
            }
        }

        override fun onMtuChanged(device: BluetoothDevice, mtu: Int) {
            main.post { serverPeers[device.address]?.mtu = mtu; pendingMtu[device.address] = mtu }
        }

        override fun onDescriptorWriteRequest(
            device: BluetoothDevice, requestId: Int, descriptor: BluetoothGattDescriptor,
            preparedWrite: Boolean, responseNeeded: Boolean, offset: Int, value: ByteArray?
        ) {
            val enabling = descriptor.uuid == CCCD_UUID && value != null &&
                value.contentEquals(BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE)
            if (responseNeeded) {
                gattServer?.sendResponse(device, requestId, BluetoothGatt.GATT_SUCCESS, offset, null)
            }
            if (descriptor.uuid != CCCD_UUID) return
            main.post {
                if (enabling) {
                    val peer = Peer { chunk -> notifyChunk(device, chunk) }
                    peer.mtu = pendingMtu[device.address] ?: DEFAULT_MTU
                    peer.ready = true
                    serverPeers[device.address] = peer
                    listener?.onNeighbor() // un central s'est abonné = nouveau voisin
                } else {
                    serverPeers.remove(device.address)
                }
            }
        }

        override fun onCharacteristicWriteRequest(
            device: BluetoothDevice, requestId: Int, characteristic: BluetoothGattCharacteristic,
            preparedWrite: Boolean, responseNeeded: Boolean, offset: Int, value: ByteArray?
        ) {
            if (responseNeeded) {
                gattServer?.sendResponse(device, requestId, BluetoothGatt.GATT_SUCCESS, offset, null)
            }
            if (characteristic.uuid != CHAR_UUID || value == null) return
            val copy = value.copyOf()
            main.post {
                // Un central peut écrire sans s'être abonné : on garde quand même
                // un tampon de réassemblage pour lui.
                val peer = serverPeers[device.address]
                    ?: rxOnlyPeers.getOrPut(device.address) { Peer { false } }
                peer.receive(copy)
            }
        }

        override fun onNotificationSent(device: BluetoothDevice, status: Int) {
            main.post { serverPeers[device.address]?.sent() }
        }
    }

    /** MTU négocié avant l'abonnement (l'ordre des callbacks n'est pas garanti). */
    private val pendingMtu = HashMap<String, Int>()

    /** Tampons de réception pour les centraux qui écrivent sans être abonnés. */
    private val rxOnlyPeers = HashMap<String, Peer>()

    // ---- Rôle CENTRAL : recherche + connexion + abonnement ----

    private fun startCentral(a: BluetoothAdapter) {
        scanner = a.bluetoothLeScanner
        val filter = ScanFilter.Builder()
            .setServiceUuid(ParcelUuid(SERVICE_UUID)).build()
        val settings = ScanSettings.Builder()
            .setScanMode(ScanSettings.SCAN_MODE_BALANCED).build()
        scanner?.startScan(listOf(filter), settings, scanCallback)
    }

    private val scanCallback = object : ScanCallback() {
        override fun onScanResult(callbackType: Int, result: ScanResult) {
            val device = result.device
            main.post {
                if (instance == null) return@post
                if (clientGatts.containsKey(device.address)) return@post
                if (clientGatts.size >= MAX_CENTRAL_LINKS) return@post
                // TRANSPORT_LE force le GATT en BLE (évite un fallback BR/EDR sur les
                // appareils dual-mode, qui rendrait le service GATT invisible).
                try {
                    val gatt = device.connectGatt(
                        this@BleMeshService, false, gattClientCallback,
                        BluetoothDevice.TRANSPORT_LE
                    )
                    if (gatt != null) clientGatts[device.address] = gatt
                } catch (e: Exception) {
                    Log.w(TAG, "connexion impossible", e)
                }
            }
        }

        override fun onScanFailed(errorCode: Int) {
            Log.e(TAG, "scan failed: $errorCode")
        }
    }

    @Suppress("DEPRECATION")
    private fun writeChunk(gatt: BluetoothGatt, chunk: ByteArray): Boolean {
        val ch = gatt.getService(SERVICE_UUID)?.getCharacteristic(CHAR_UUID) ?: return false
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            gatt.writeCharacteristic(
                ch, chunk, BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE
            ) == android.bluetooth.BluetoothStatusCodes.SUCCESS
        } else {
            ch.writeType = BluetoothGattCharacteristic.WRITE_TYPE_NO_RESPONSE
            ch.value = chunk
            gatt.writeCharacteristic(ch)
        }
    }

    private fun dropClient(gatt: BluetoothGatt) {
        val address = gatt.device.address
        clientPeers.remove(address)
        clientGatts.remove(address)
        pendingMtu.remove(address)
        try { gatt.close() } catch (_: Exception) {}
    }

    private val gattClientCallback = object : BluetoothGattCallback() {
        override fun onConnectionStateChange(gatt: BluetoothGatt, status: Int, newState: Int) {
            main.post {
                if (newState == BluetoothProfile.STATE_CONNECTED && status == BluetoothGatt.GATT_SUCCESS) {
                    // On demande d'abord des paquets plus gros ; la suite dans onMtuChanged.
                    if (!gatt.requestMtu(WANTED_MTU)) gatt.discoverServices()
                } else if (newState == BluetoothProfile.STATE_DISCONNECTED) {
                    dropClient(gatt)
                }
            }
        }

        override fun onMtuChanged(gatt: BluetoothGatt, mtu: Int, status: Int) {
            main.post {
                if (status == BluetoothGatt.GATT_SUCCESS) pendingMtu[gatt.device.address] = mtu
                gatt.discoverServices()
            }
        }

        @Suppress("DEPRECATION")
        override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
            main.post {
                val ch = gatt.getService(SERVICE_UUID)?.getCharacteristic(CHAR_UUID)
                val cccd = ch?.getDescriptor(CCCD_UUID)
                if (ch == null || cccd == null) {
                    gatt.disconnect() // pas un téléphone FriendsLocalizer
                    return@post
                }
                gatt.setCharacteristicNotification(ch, true)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    gatt.writeDescriptor(cccd, BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE)
                } else {
                    cccd.value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
                    gatt.writeDescriptor(cccd)
                }
            }
        }

        override fun onDescriptorWrite(
            gatt: BluetoothGatt, descriptor: BluetoothGattDescriptor, status: Int
        ) {
            if (descriptor.uuid != CCCD_UUID) return
            main.post {
                val address = gatt.device.address
                val peer = Peer { chunk -> writeChunk(gatt, chunk) }
                peer.mtu = pendingMtu[address] ?: DEFAULT_MTU
                peer.ready = true
                clientPeers[address] = peer
                listener?.onNeighbor() // abonnement confirmé = voisin
            }
        }

        override fun onCharacteristicWrite(
            gatt: BluetoothGatt, characteristic: BluetoothGattCharacteristic, status: Int
        ) {
            main.post { clientPeers[gatt.device.address]?.sent() }
        }

        // Android 13+ : la valeur est fournie avec l'appel.
        override fun onCharacteristicChanged(
            gatt: BluetoothGatt, characteristic: BluetoothGattCharacteristic, value: ByteArray
        ) {
            if (characteristic.uuid != CHAR_UUID) return
            val copy = value.copyOf()
            main.post { clientPeers[gatt.device.address]?.receive(copy) }
        }

        // Android 12 et avant.
        @Deprecated("Deprecated in API 33")
        @Suppress("DEPRECATION")
        override fun onCharacteristicChanged(
            gatt: BluetoothGatt, characteristic: BluetoothGattCharacteristic
        ) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) return
            if (characteristic.uuid != CHAR_UUID) return
            val copy = characteristic.value?.copyOf() ?: return
            main.post { clientPeers[gatt.device.address]?.receive(copy) }
        }
    }

    // ---- Diffusion : sur tous les liens ouverts, dans les deux sens ----

    fun broadcast(frame: ByteArray) {
        if (frame.size > MAX_FRAME) return
        main.post {
            serverPeers.values.forEach { it.enqueue(frame) }
            clientPeers.values.forEach { it.enqueue(frame) }
        }
    }

    private fun buildNotification(): Notification {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "Bluetooth entre téléphones", NotificationManager.IMPORTANCE_LOW)
            )
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        return builder
            .setContentTitle("FriendsLocalizer")
            .setContentText("Bluetooth actif entre téléphones proches")
            .setSmallIcon(android.R.drawable.stat_sys_data_bluetooth)
            .build()
    }
}

/** Pont d'événements implémenté par le plugin (remonte vers Dart). */
interface BleMeshListener {
    fun onFrame(frame: ByteArray)
    fun onNeighbor()
}
