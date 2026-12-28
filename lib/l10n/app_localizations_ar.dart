// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTagline => 'اعثر على أصدقائك وسط الزحام.';

  @override
  String get privacyLine => 'المواقع مشفّرة: لا يراها إلا أصدقاؤك.';

  @override
  String get yourName => 'اسمك الأول';

  @override
  String get start => 'ابدأ';

  @override
  String get myGroups => 'مجموعاتي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get noGroupYet => 'لا مجموعات بعد';

  @override
  String get noGroupHint => 'أنشئ مجموعتك أو انضم إلى مجموعة صديق.';

  @override
  String get create => 'إنشاء';

  @override
  String get join => 'انضمام';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو',
      many: '$count عضوًا',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
      zero: 'لا أعضاء',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'أنت وحدك حاليًا';

  @override
  String get newGroup => 'مجموعة جديدة';

  @override
  String get groupName => 'اسم المجموعة';

  @override
  String get inviteAfterHint => 'ستدعو أصدقاءك بعد ذلك مباشرة.';

  @override
  String get joinGroupTitle => 'انضم إلى مجموعة';

  @override
  String get scanQr => 'مسح رمز QR';

  @override
  String get scanQrUnavailable => 'مسح QR (لا كاميرا هنا)';

  @override
  String get orPasteLink => 'أو الصق الرابط الذي وصلك';

  @override
  String get invalidInvite => 'دعوة غير صالحة';

  @override
  String get groupJoined => 'تم الانضمام';

  @override
  String get scanTitle => 'مسح رمز QR';

  @override
  String get cameraDenied => 'تم رفض الكاميرا';

  @override
  String get cameraUnavailable => 'الكاميرا غير متاحة';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get joinConfirmTitle => 'أتنضم إلى المجموعة؟';

  @override
  String invitedBy(String name) {
    return 'دعوة من $name';
  }

  @override
  String get otherRelayWarning =>
      'تستخدم هذه المجموعة مرحّلًا آخر. الانضمام إليها يغيّر مرحّلك: لن يمكن الوصول إلى مجموعاتك الحالية.';

  @override
  String get cancel => 'إلغاء';

  @override
  String inviteTitle(String group) {
    return 'دعوة إلى $group';
  }

  @override
  String get inviteScanHint => 'اطلب من صديقك مسح رمز QR هذا';

  @override
  String get shareLink => 'مشاركة الرابط';

  @override
  String get copyLink => 'نسخ الرابط';

  @override
  String get linkCopied => 'تم نسخ الرابط';

  @override
  String get inviteWarning =>
      'هذا الرابط يفتح المجموعة لكل من يملكه: لا تعطه إلا لأصدقائك.';

  @override
  String get groupFallback => 'مجموعة';

  @override
  String get leaveGroupQuestion => 'مغادرة المجموعة؟';

  @override
  String get leaveGroupBody => 'لن يتمكن أصدقاؤك من تحديد موقعك هنا بعد الآن.';

  @override
  String get leave => 'مغادرة';

  @override
  String get removeMember => 'إزالة من المجموعة';

  @override
  String removeMemberQuestion(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get removeMemberBody =>
      'يختفي من القائمة لدى الجميع. إذا فتح التطبيق مجددًا يعود.';

  @override
  String get removeAction => 'إزالة';

  @override
  String get viewInvite => 'عرض الدعوة';

  @override
  String get leaveGroup => 'مغادرة المجموعة';

  @override
  String get me => 'أنا';

  @override
  String get addMembers => 'إضافة أعضاء';

  @override
  String get back => 'رجوع';

  @override
  String get members => 'الأعضاء';

  @override
  String get viewRadar => 'عرض الرادار';

  @override
  String get viewCompass => 'عرض البوصلة';

  @override
  String get stopGuidance => 'إيقاف التوجيه';

  @override
  String get refresh => 'تحديث';

  @override
  String get follow5min => 'تتبّع 5 دقائق';

  @override
  String stopWithTime(String time) {
    return 'إيقاف $time';
  }

  @override
  String get aloneInGroup => 'أنت وحدك في هذه المجموعة.';

  @override
  String get inviteFriends => 'دعوة أصدقاء';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'الأصدقاء · يظهر منهم $count',
    );
    return '$_temp0';
  }

  @override
  String get waiting => 'انتظار…';

  @override
  String get searching => 'جارٍ البحث…';

  @override
  String get nobodyToFind => 'لا أحد للبحث عنه';

  @override
  String get justNow => 'الآن';

  @override
  String secondsAgo(int n) {
    return 'قبل $n ث';
  }

  @override
  String minutesAgo(int n) {
    return 'قبل $n د';
  }

  @override
  String hoursAgo(int n) {
    return 'قبل $n س';
  }

  @override
  String distanceMeters(String n) {
    return '$n م';
  }

  @override
  String distanceKm(String n) {
    return '$n كم';
  }

  @override
  String get compassUnavailable => 'البوصلة غير متاحة — الشمال في الأعلى';

  @override
  String get compassUnreliable =>
      'البوصلة غير دقيقة — عايِرها (حرّك الهاتف على شكل 8)';

  @override
  String get compassN => 'ش';

  @override
  String get compassE => 'ق';

  @override
  String get compassS => 'ج';

  @override
  String get compassW => 'غ';

  @override
  String get relayConnected => 'متصل';

  @override
  String get relayConnecting => 'جارٍ الاتصال…';

  @override
  String get relayOffline => 'غير متصل';

  @override
  String get relayNotConfigured => 'المرحّل غير مُعدّ';

  @override
  String get relayAlertNone => 'لا يوجد مرحّل. امسح دعوة أو أدخل عنوانه.';

  @override
  String get relayAlertOffline =>
      'تعذّر الوصول إلى المرحّل. تُعاد المحاولة تلقائيًا.';

  @override
  String get stayFindable => 'البقاء ظاهرًا';

  @override
  String get stayFindableOff => 'حتى والشاشة مطفأة';

  @override
  String get stayFindableOn => 'يجدك أصدقاؤك والشاشة مطفأة';

  @override
  String get stayFindableNeedPerms =>
      'اسمح بالوصول إلى الموقع وبالإشعارات لتبقى ظاهرًا.';

  @override
  String get allReady => 'كل شيء جاهز';

  @override
  String get gpsOff => 'GPS متوقف';

  @override
  String get turnOn => 'تشغيل';

  @override
  String get locationDenied => 'إذن الموقع مرفوض';

  @override
  String get allow => 'سماح';

  @override
  String get locationAlways => 'الموقع: اختر «السماح طوال الوقت»';

  @override
  String get adjust => 'ضبط';

  @override
  String get notificationsBlocked => 'الإشعارات محظورة';

  @override
  String get batteryRestricted => 'البطارية: قد يوقف Android التطبيق';

  @override
  String get fix => 'إصلاح';

  @override
  String get notifText => 'يستطيع أصدقاؤك العثور عليك';

  @override
  String get notifChannelDesc => 'يبقيك ظاهرًا لأصدقائك.';

  @override
  String get settingsProfile => 'الملف الشخصي';

  @override
  String get myName => 'اسمي الأول';

  @override
  String get nameSaved => 'تم حفظ الاسم';

  @override
  String get relaySaved => 'تم حفظ المرحّل';

  @override
  String get positionSaved => 'تم حفظ الموقع';

  @override
  String get settingsConnection => 'الاتصال';

  @override
  String get relayAddress => 'عنوان المرحّل';

  @override
  String get save => 'حفظ';

  @override
  String get relayHint => 'لا حاجة إلى أي ضبط: الدعوة تغيّره عند اللزوم.';

  @override
  String get bluetoothTitle => 'Bluetooth بين الهواتف';

  @override
  String get bluetoothSubtitle => 'تجريبي، بدون شبكة';

  @override
  String get settingsPositionDesktop => 'موقعي (حاسوب)';

  @override
  String get latitude => 'خط العرض';

  @override
  String get longitude => 'خط الطول';

  @override
  String get settingsHelp => 'مساعدة';

  @override
  String get replayTutorial => 'إعادة عرض الشرح';

  @override
  String updateAvailable(String version) {
    return 'الإصدار $version متاح';
  }

  @override
  String get install => 'تثبيت';

  @override
  String get later => 'لاحقًا';

  @override
  String appVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get checkUpdate => 'تحقق';

  @override
  String get upToDate => 'لديك أحدث إصدار';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeAuto => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String autoStopAt(String time) {
    return 'يتوقف عند $time';
  }

  @override
  String get noTimeLimit => 'بلا حد';

  @override
  String get change => 'تغيير';

  @override
  String get stayFindableFor => 'البقاء ظاهرًا لمدة';

  @override
  String hoursShort(int n) {
    return '$n س';
  }

  @override
  String get otherDuration => 'أخرى…';

  @override
  String get durationHours => 'عدد الساعات';

  @override
  String get meetingPoint => 'نقطة اللقاء';

  @override
  String get meetingPointExplain =>
      'ضع علامة حيث أنت. يمكن لبوصلة أصدقائك أن تشير إليها.';

  @override
  String get meetingPointName => 'الاسم (اختياري)';

  @override
  String get meetingPointHint => 'خيمة، سيارة…';

  @override
  String get meetingPointSetHere => 'ضع هنا';

  @override
  String get meetingPointRemove => 'حذف';

  @override
  String meetingPointBy(String name) {
    return 'وضعها $name';
  }

  @override
  String get positionUnavailable => 'الموقع غير متاح';

  @override
  String get rally => 'نداء التجمّع';

  @override
  String get rallySent => 'تم إرسال النداء';

  @override
  String get rallyNotSent => 'غير متصل: لم يُرسل';

  @override
  String rallyNotifTitle(String name) {
    return '$name ينادي الجميع للتجمّع';
  }

  @override
  String get rallyChannel => 'نداء التجمّع';

  @override
  String get rallyMine => 'لقد ناديت الجميع';

  @override
  String get rallyYes => 'أنا قادم';

  @override
  String get rallyNo => 'لن آتي';

  @override
  String rallyComing(String name) {
    return '$name قادم';
  }

  @override
  String rallyNotComing(String name) {
    return '$name لن يأتي';
  }

  @override
  String get veryClose => 'قريب جدًا';

  @override
  String get skip => 'تخطي';

  @override
  String get next => 'التالي';

  @override
  String get letsGo => 'هيا بنا';

  @override
  String get tuto1Title => 'اتبع السهم';

  @override
  String get tuto1Body =>
      'اضغط على مجموعة: تشير البوصلة إلى أقرب صديق لك مع المسافة. اضغط على اسم آخر لتغيير الصديق.';

  @override
  String get tuto2Title => 'ادعُ أصدقاءك';

  @override
  String get tuto2Body =>
      'أنشئ مجموعة واعرض رمز QR الخاص بها. يمسحه أصدقاؤك فيصبحون في المجموعة دون أي ضبط.';

  @override
  String get tuto3Title => 'ابقَ ظاهرًا';

  @override
  String get tuto3Body =>
      'فعّل «البقاء ظاهرًا»: يجدك أصدقاؤك حتى والشاشة مطفأة، للمدة التي تختارها. وإن أعاق ذلك أحد إعدادات الهاتف، أخبرك التطبيق به.';

  @override
  String get tuto4Title => 'بينكم فقط';

  @override
  String get tuto4Body =>
      'موقعك مشفّر: لا يقرؤه إلا أعضاء المجموعة. ولا يُرسَل إلا عندما يطلبه صديق.';

  @override
  String get tuto5Title => 'اتفقوا على نقطة لقاء';

  @override
  String get tuto5Body =>
      'اضغط على العلم لوضع نقطة لقاء حيث أنت. الجرس ينادي الجميع: يصل إشعار إلى أصدقائك ويردّون إن كانوا قادمين.';
}
