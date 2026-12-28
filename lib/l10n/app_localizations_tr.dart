// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTagline => 'Arkadaşlarını kalabalıkta bul.';

  @override
  String get privacyLine => 'Konumlar şifreli: yalnızca arkadaşların görür.';

  @override
  String get yourName => 'Adın';

  @override
  String get start => 'Başla';

  @override
  String get myGroups => 'Gruplarım';

  @override
  String get settings => 'Ayarlar';

  @override
  String get noGroupYet => 'Henüz grup yok';

  @override
  String get noGroupHint => 'Grup oluştur ya da birine katıl.';

  @override
  String get create => 'Oluştur';

  @override
  String get join => 'Katıl';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count üye',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'Şimdilik yalnız sen';

  @override
  String get newGroup => 'Yeni grup';

  @override
  String get groupName => 'Grup adı';

  @override
  String get inviteAfterHint => 'Arkadaşlarını hemen ardından davet edeceksin.';

  @override
  String get joinGroupTitle => 'Bir gruba katıl';

  @override
  String get scanQr => 'QR kodu tara';

  @override
  String get scanQrUnavailable => 'QR tara (burada kamera yok)';

  @override
  String get orPasteLink => 'ya da aldığın linki yapıştır';

  @override
  String get invalidInvite => 'Geçersiz davet';

  @override
  String get groupJoined => 'Gruba katıldın';

  @override
  String get scanTitle => 'QR\'ı tara';

  @override
  String get cameraDenied => 'Kamera izni yok';

  @override
  String get cameraUnavailable => 'Kamera kullanılamıyor';

  @override
  String get retry => 'Yeniden dene';

  @override
  String get joinConfirmTitle => 'Gruba katılınsın mı?';

  @override
  String invitedBy(String name) {
    return '$name davet etti';
  }

  @override
  String get otherRelayWarning =>
      'Bu grup başka bir röle kullanıyor. Katılırsan rölen değişir: şimdiki gruplarına artık ulaşılamaz.';

  @override
  String get cancel => 'İptal';

  @override
  String inviteTitle(String group) {
    return '$group grubuna davet';
  }

  @override
  String get inviteScanHint => 'Arkadaşın bu QR\'ı tarasın';

  @override
  String get shareLink => 'Linki paylaş';

  @override
  String get copyLink => 'Linki kopyala';

  @override
  String get linkCopied => 'Link kopyalandı';

  @override
  String get inviteWarning =>
      'Bu linke sahip olan herkes gruba girebilir: yalnızca arkadaşlarına ver.';

  @override
  String get groupFallback => 'Grup';

  @override
  String get leaveGroupQuestion => 'Gruptan çıkılsın mı?';

  @override
  String get leaveGroupBody => 'Arkadaşların seni artık burada bulamayacak.';

  @override
  String get leave => 'Çık';

  @override
  String get removeMember => 'Gruptan çıkar';

  @override
  String removeMemberQuestion(String name) {
    return '$name çıkarılsın mı?';
  }

  @override
  String get removeMemberBody =>
      'Herkesin listesinden kaybolur. Uygulamayı yeniden açarsa geri gelir.';

  @override
  String get removeAction => 'Çıkar';

  @override
  String get viewInvite => 'Daveti göster';

  @override
  String get leaveGroup => 'Gruptan çık';

  @override
  String get me => 'ben';

  @override
  String get addMembers => 'Üye ekle';

  @override
  String get back => 'Geri';

  @override
  String get members => 'Üyeler';

  @override
  String get viewRadar => 'Radar görünümü';

  @override
  String get viewCompass => 'Pusula görünümü';

  @override
  String get stopGuidance => 'Yönlendirmeyi kes';

  @override
  String get refresh => 'Yenile';

  @override
  String get follow5min => '5 dk takip et';

  @override
  String stopWithTime(String time) {
    return 'Durdur $time';
  }

  @override
  String get aloneInGroup => 'Bu grupta yalnızsın.';

  @override
  String get inviteFriends => 'Arkadaş davet et';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Arkadaşlar · $count gösteriliyor',
    );
    return '$_temp0';
  }

  @override
  String get waiting => 'bekleniyor…';

  @override
  String get searching => 'Aranıyor…';

  @override
  String get nobodyToFind => 'Aranacak kimse yok';

  @override
  String get justNow => 'az önce';

  @override
  String secondsAgo(int n) {
    return '$n sn önce';
  }

  @override
  String minutesAgo(int n) {
    return '$n dk önce';
  }

  @override
  String hoursAgo(int n) {
    return '$n sa önce';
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
  String get compassUnavailable => 'Pusula kullanılamıyor — kuzey yukarıda';

  @override
  String get compassUnreliable =>
      'Pusula güvenilir değil — kalibre et (8 çizerek)';

  @override
  String get compassN => 'K';

  @override
  String get compassE => 'D';

  @override
  String get compassS => 'G';

  @override
  String get compassW => 'B';

  @override
  String get relayConnected => 'Bağlı';

  @override
  String get relayConnecting => 'Bağlanıyor…';

  @override
  String get relayOffline => 'Çevrimdışı';

  @override
  String get relayNotConfigured => 'Röle ayarlanmadı';

  @override
  String get relayAlertNone => 'Röle yok. Bir davet tara ya da adresini gir.';

  @override
  String get relayAlertOffline => 'Röleye ulaşılamıyor. Yeniden deneniyor.';

  @override
  String get stayFindable => 'Bulunabilir kal';

  @override
  String get stayFindableOff => 'Ekran kapalıyken bile';

  @override
  String get stayFindableOn => 'Ekran kapalıyken de bulunursun';

  @override
  String get stayFindableNeedPerms =>
      'Bulunabilir kalmak için konum ve bildirim izni ver.';

  @override
  String get allReady => 'Hazırsın';

  @override
  String get gpsOff => 'GPS kapalı';

  @override
  String get turnOn => 'Aç';

  @override
  String get locationDenied => 'Konum reddedildi';

  @override
  String get allow => 'İzin ver';

  @override
  String get locationAlways => 'Konum: “Her zaman” seç';

  @override
  String get adjust => 'Ayarla';

  @override
  String get notificationsBlocked => 'Bildirimler engelli';

  @override
  String get batteryRestricted => 'Pil: Android uygulamayı kapatabilir';

  @override
  String get fix => 'Düzelt';

  @override
  String get notifText => 'Arkadaşların seni bulabilir';

  @override
  String get notifChannelDesc => 'Arkadaşlarının seni bulabilmesini sağlar.';

  @override
  String get settingsProfile => 'Profil';

  @override
  String get myName => 'Adım';

  @override
  String get nameSaved => 'Ad kaydedildi';

  @override
  String get relaySaved => 'Röle kaydedildi';

  @override
  String get positionSaved => 'Konum kaydedildi';

  @override
  String get settingsConnection => 'Bağlantı';

  @override
  String get relayAddress => 'Röle adresi';

  @override
  String get save => 'Kaydet';

  @override
  String get relayHint =>
      'Ayarlanacak bir şey yok: gerekirse bir davet bunu değiştirir.';

  @override
  String get bluetoothTitle => 'Telefonlar arası Bluetooth';

  @override
  String get bluetoothSubtitle => 'Deneysel, ağ gerekmez';

  @override
  String get settingsPositionDesktop => 'Konumum (bilgisayar)';

  @override
  String get latitude => 'Enlem';

  @override
  String get longitude => 'Boylam';

  @override
  String get settingsHelp => 'Yardım';

  @override
  String get replayTutorial => 'Eğitimi yeniden izle';

  @override
  String updateAvailable(String version) {
    return '$version sürümü hazır';
  }

  @override
  String get install => 'Yükle';

  @override
  String get later => 'Sonra';

  @override
  String appVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get checkUpdate => 'Denetle';

  @override
  String get upToDate => 'En son sürümü kullanıyorsun';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeAuto => 'Otomatik';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String autoStopAt(String time) {
    return 'Bitiş: $time';
  }

  @override
  String get noTimeLimit => 'Süresiz';

  @override
  String get change => 'Değiştir';

  @override
  String get stayFindableFor => 'Bulunabilir kalma süresi';

  @override
  String hoursShort(int n) {
    return '$n sa';
  }

  @override
  String get otherDuration => 'Diğer…';

  @override
  String get durationHours => 'Saat sayısı';

  @override
  String get meetingPoint => 'Buluşma noktası';

  @override
  String get meetingPointExplain =>
      'Bulunduğun yere bir işaret bırak. Arkadaşlarının pusulası onu gösterebilir.';

  @override
  String get meetingPointName => 'Ad (isteğe bağlı)';

  @override
  String get meetingPointHint => 'Çadır, araba…';

  @override
  String get meetingPointSetHere => 'Buraya koy';

  @override
  String get meetingPointRemove => 'Sil';

  @override
  String meetingPointBy(String name) {
    return '$name koydu';
  }

  @override
  String get positionUnavailable => 'Konum alınamıyor';

  @override
  String get rally => 'Herkesi çağır';

  @override
  String get rallySent => 'Çağrı gönderildi';

  @override
  String get rallyNotSent => 'Çevrimdışı: gönderilmedi';

  @override
  String rallyNotifTitle(String name) {
    return '$name herkesi çağırıyor';
  }

  @override
  String get rallyChannel => 'Toplanma çağrısı';

  @override
  String get rallyMine => 'Herkesi çağırdın';

  @override
  String get rallyYes => 'Geliyorum';

  @override
  String get rallyNo => 'Gelmiyorum';

  @override
  String rallyComing(String name) {
    return '$name geliyor';
  }

  @override
  String rallyNotComing(String name) {
    return '$name gelmiyor';
  }

  @override
  String get veryClose => 'çok yakın';

  @override
  String get skip => 'Geç';

  @override
  String get next => 'İleri';

  @override
  String get letsGo => 'Başlayalım';

  @override
  String get tuto1Title => 'Oku takip et';

  @override
  String get tuto1Body =>
      'Bir gruba dokun: pusula sana en yakın arkadaşını mesafesiyle birlikte gösterir. Arkadaş değiştirmek için başka bir ada dokun.';

  @override
  String get tuto2Title => 'Arkadaşlarını davet et';

  @override
  String get tuto2Body =>
      'Bir grup oluştur ve QR kodunu göster. Arkadaşların kodu tarar ve gruba girer; hiçbir ayar gerekmez.';

  @override
  String get tuto3Title => 'Bulunabilir kal';

  @override
  String get tuto3Body =>
      '“Bulunabilir kal” özelliğini aç: arkadaşların ekran kapalıyken bile, seçtiğin süre boyunca seni bulur. Bir telefon ayarı engel olursa uygulama hangisi olduğunu söyler.';

  @override
  String get tuto4Title => 'Yalnızca aranızda';

  @override
  String get tuto4Body =>
      'Konumun şifrelenir: yalnızca grup üyeleri okuyabilir. Yalnızca bir arkadaşın istediğinde gönderilir.';

  @override
  String get tuto5Title => 'Buluşma noktası belirleyin';

  @override
  String get tuto5Body =>
      'Bulunduğun yere buluşma noktası koymak için bayrağa dokun. Zil herkesi çağırır: arkadaşların bildirim alır ve gelip gelmeyeceğini söyler.';
}
