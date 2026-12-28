// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTagline => 'Encuentra a tus amigos entre la gente.';

  @override
  String get privacyLine => 'Posiciones cifradas: solo tus amigos las ven.';

  @override
  String get yourName => 'Tu nombre';

  @override
  String get start => 'Empezar';

  @override
  String get myGroups => 'Mis grupos';

  @override
  String get settings => 'Ajustes';

  @override
  String get noGroupYet => 'Aún sin grupos';

  @override
  String get noGroupHint => 'Crea el tuyo o únete al de un amigo.';

  @override
  String get create => 'Crear';

  @override
  String get join => 'Unirse';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miembros',
      one: '$count miembro',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'Solo tú por ahora';

  @override
  String get newGroup => 'Nuevo grupo';

  @override
  String get groupName => 'Nombre del grupo';

  @override
  String get inviteAfterHint => 'Invitarás a tus amigos justo después.';

  @override
  String get joinGroupTitle => 'Unirse a un grupo';

  @override
  String get scanQr => 'Escanear código QR';

  @override
  String get scanQrUnavailable => 'Escanear un QR (sin cámara aquí)';

  @override
  String get orPasteLink => 'o pega el enlace recibido';

  @override
  String get invalidInvite => 'Invitación no válida';

  @override
  String get groupJoined => 'Te has unido';

  @override
  String get scanTitle => 'Escanear el QR';

  @override
  String get cameraDenied => 'Cámara denegada';

  @override
  String get cameraUnavailable => 'Cámara no disponible';

  @override
  String get retry => 'Reintentar';

  @override
  String get joinConfirmTitle => '¿Unirse al grupo?';

  @override
  String invitedBy(String name) {
    return 'Invitación de $name';
  }

  @override
  String get otherRelayWarning =>
      'Este grupo usa otro repetidor. Al unirte cambiará tu repetidor: tus grupos actuales dejarán de estar accesibles.';

  @override
  String get cancel => 'Cancelar';

  @override
  String inviteTitle(String group) {
    return 'Invitar a $group';
  }

  @override
  String get inviteScanHint => 'Pide a tu amigo que escanee este QR';

  @override
  String get shareLink => 'Compartir enlace';

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String get linkCopied => 'Enlace copiado';

  @override
  String get inviteWarning =>
      'Este enlace abre el grupo a quien lo tenga: dáselo solo a tus amigos.';

  @override
  String get groupFallback => 'Grupo';

  @override
  String get leaveGroupQuestion => '¿Salir del grupo?';

  @override
  String get leaveGroupBody => 'Tus amigos ya no podrán localizarte aquí.';

  @override
  String get leave => 'Salir';

  @override
  String get removeMember => 'Quitar del grupo';

  @override
  String removeMemberQuestion(String name) {
    return '¿Quitar a $name?';
  }

  @override
  String get removeMemberBody =>
      'Desaparece de la lista de todos. Si vuelve a abrir la app, reaparece.';

  @override
  String get removeAction => 'Quitar';

  @override
  String get viewInvite => 'Ver la invitación';

  @override
  String get leaveGroup => 'Salir del grupo';

  @override
  String get me => 'yo';

  @override
  String get addMembers => 'Añadir miembros';

  @override
  String get back => 'Atrás';

  @override
  String get members => 'Miembros';

  @override
  String get viewRadar => 'Vista radar';

  @override
  String get viewCompass => 'Vista brújula';

  @override
  String get stopGuidance => 'Detener la guía';

  @override
  String get refresh => 'Actualizar';

  @override
  String get follow5min => 'Seguir 5 min';

  @override
  String stopWithTime(String time) {
    return 'Detener $time';
  }

  @override
  String get aloneInGroup => 'Solo estás tú en este grupo.';

  @override
  String get inviteFriends => 'Invitar amigos';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amigos · $count en pantalla',
      one: 'Amigos · $count en pantalla',
    );
    return '$_temp0';
  }

  @override
  String get waiting => 'esperando…';

  @override
  String get searching => 'Buscando…';

  @override
  String get nobodyToFind => 'Nadie a quien buscar';

  @override
  String get justNow => 'ahora mismo';

  @override
  String secondsAgo(int n) {
    return 'hace $n s';
  }

  @override
  String minutesAgo(int n) {
    return 'hace $n min';
  }

  @override
  String hoursAgo(int n) {
    return 'hace $n h';
  }

  @override
  String distanceMeters(String n) {
    return '$n m';
  }

  @override
  String distanceKm(String n) {
    return '$n km';
  }

  @override
  String get compassUnavailable => 'Brújula no disponible: norte arriba';

  @override
  String get compassUnreliable =>
      'Brújula poco fiable: calíbrala (movimiento en 8)';

  @override
  String get compassN => 'N';

  @override
  String get compassE => 'E';

  @override
  String get compassS => 'S';

  @override
  String get compassW => 'O';

  @override
  String get relayConnected => 'Conectado';

  @override
  String get relayConnecting => 'Conectando…';

  @override
  String get relayOffline => 'Sin conexión';

  @override
  String get relayNotConfigured => 'Sin repetidor';

  @override
  String get relayAlertNone =>
      'Sin repetidor. Escanea una invitación o escribe su dirección.';

  @override
  String get relayAlertOffline =>
      'Repetidor inaccesible. Reintento automático.';

  @override
  String get stayFindable => 'Seguir localizable';

  @override
  String get stayFindableOff => 'Aun con la pantalla apagada';

  @override
  String get stayFindableOn => 'Tus amigos te encuentran, pantalla apagada';

  @override
  String get stayFindableNeedPerms =>
      'Permite ubicación y notificaciones para seguir localizable.';

  @override
  String get allReady => 'Todo listo';

  @override
  String get gpsOff => 'GPS apagado';

  @override
  String get turnOn => 'Encender';

  @override
  String get locationDenied => 'Ubicación denegada';

  @override
  String get allow => 'Permitir';

  @override
  String get locationAlways => 'Ubicación: elige «Siempre»';

  @override
  String get adjust => 'Ajustar';

  @override
  String get notificationsBlocked => 'Notificaciones bloqueadas';

  @override
  String get batteryRestricted => 'Batería: Android puede cerrar la app';

  @override
  String get fix => 'Corregir';

  @override
  String get notifText => 'Tus amigos pueden encontrarte';

  @override
  String get notifChannelDesc => 'Te mantiene localizable para tus amigos.';

  @override
  String get settingsProfile => 'Perfil';

  @override
  String get myName => 'Mi nombre';

  @override
  String get nameSaved => 'Nombre guardado';

  @override
  String get relaySaved => 'Repetidor guardado';

  @override
  String get positionSaved => 'Posición guardada';

  @override
  String get settingsConnection => 'Conexión';

  @override
  String get relayAddress => 'Dirección del repetidor';

  @override
  String get save => 'Guardar';

  @override
  String get relayHint =>
      'Nada que configurar: una invitación lo cambia si hace falta.';

  @override
  String get bluetoothTitle => 'Bluetooth entre teléfonos';

  @override
  String get bluetoothSubtitle => 'Experimental, sin red';

  @override
  String get settingsPositionDesktop => 'Mi posición (ordenador)';

  @override
  String get latitude => 'Latitud';

  @override
  String get longitude => 'Longitud';

  @override
  String get settingsHelp => 'Ayuda';

  @override
  String get replayTutorial => 'Volver a ver el tutorial';

  @override
  String updateAvailable(String version) {
    return 'Versión $version disponible';
  }

  @override
  String get install => 'Instalar';

  @override
  String get later => 'Más tarde';

  @override
  String appVersion(String version) {
    return 'Versión $version';
  }

  @override
  String get checkUpdate => 'Comprobar';

  @override
  String get upToDate => 'Tienes la última versión';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String autoStopAt(String time) {
    return 'Se detiene: $time';
  }

  @override
  String get noTimeLimit => 'Sin límite';

  @override
  String get change => 'Cambiar';

  @override
  String get stayFindableFor => 'Seguir localizable durante';

  @override
  String hoursShort(int n) {
    return '$n h';
  }

  @override
  String get otherDuration => 'Otra…';

  @override
  String get durationHours => 'Número de horas';

  @override
  String get meetingPoint => 'Punto de encuentro';

  @override
  String get meetingPointExplain =>
      'Deja una marca donde estás. La brújula de tus amigos puede apuntar a ella.';

  @override
  String get meetingPointName => 'Nombre (opcional)';

  @override
  String get meetingPointHint => 'Tienda, coche…';

  @override
  String get meetingPointSetHere => 'Marcar aquí';

  @override
  String get meetingPointRemove => 'Eliminar';

  @override
  String meetingPointBy(String name) {
    return 'puesto por $name';
  }

  @override
  String get positionUnavailable => 'Posición no disponible';

  @override
  String get rally => 'Llamar a todos';

  @override
  String get rallySent => 'Llamada enviada';

  @override
  String get rallyNotSent => 'Sin conexión: no enviado';

  @override
  String rallyNotifTitle(String name) {
    return '$name llama a reunirse';
  }

  @override
  String get rallyChannel => 'Llamada al grupo';

  @override
  String get rallyMine => 'Has llamado a todos';

  @override
  String get rallyYes => 'Voy';

  @override
  String get rallyNo => 'No voy';

  @override
  String rallyComing(String name) {
    return '$name va para allá';
  }

  @override
  String rallyNotComing(String name) {
    return '$name no va';
  }

  @override
  String get veryClose => 'muy cerca';

  @override
  String get skip => 'Omitir';

  @override
  String get next => 'Siguiente';

  @override
  String get letsGo => '¡Vamos!';

  @override
  String get tuto1Title => 'Sigue la flecha';

  @override
  String get tuto1Body =>
      'Toca un grupo: la brújula apunta a tu amigo más cercano, con la distancia. Toca otro nombre para cambiar de amigo.';

  @override
  String get tuto2Title => 'Invita a tus amigos';

  @override
  String get tuto2Body =>
      'Crea un grupo y muestra su código QR. Tus amigos lo escanean y ya están en el grupo, sin configurar nada.';

  @override
  String get tuto3Title => 'Sigue localizable';

  @override
  String get tuto3Body =>
      'Activa «Seguir localizable»: tus amigos te encuentran con la pantalla apagada, el tiempo que elijas. Si un ajuste del teléfono lo impide, la app te dice cuál.';

  @override
  String get tuto4Title => 'Solo entre amigos';

  @override
  String get tuto4Body =>
      'Tu posición está cifrada: solo los miembros del grupo pueden leerla. Solo se envía cuando un amigo la pide.';

  @override
  String get tuto5Title => 'Queda con tus amigos';

  @override
  String get tuto5Body =>
      'Toca la bandera para fijar un punto de encuentro donde estás. La campana llama a todos: tus amigos reciben un aviso y dicen si van.';
}
