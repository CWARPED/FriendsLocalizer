// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTagline => '人混みの中でも、友達が見つかる。';

  @override
  String get privacyLine => '位置情報は暗号化され、友達にしか見えません。';

  @override
  String get yourName => 'あなたの名前';

  @override
  String get start => 'はじめる';

  @override
  String get myGroups => 'マイグループ';

  @override
  String get settings => '設定';

  @override
  String get noGroupYet => 'グループはまだありません';

  @override
  String get noGroupHint => 'グループを作成するか、友達のグループに参加しましょう。';

  @override
  String get create => '作成';

  @override
  String get join => '参加';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'メンバー$count人',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => '今はあなただけ';

  @override
  String get newGroup => '新しいグループ';

  @override
  String get groupName => 'グループ名';

  @override
  String get inviteAfterHint => 'このあとすぐ友達を招待できます。';

  @override
  String get joinGroupTitle => 'グループに参加';

  @override
  String get scanQr => 'QRコードをスキャン';

  @override
  String get scanQrUnavailable => 'QRをスキャン（この端末ではカメラを使えません）';

  @override
  String get orPasteLink => 'または受け取ったリンクを貼り付け';

  @override
  String get invalidInvite => '無効な招待です';

  @override
  String get groupJoined => 'グループに参加しました';

  @override
  String get scanTitle => 'QRをスキャン';

  @override
  String get cameraDenied => 'カメラが許可されていません';

  @override
  String get cameraUnavailable => 'カメラを使用できません';

  @override
  String get retry => '再試行';

  @override
  String get joinConfirmTitle => 'このグループに参加しますか？';

  @override
  String invitedBy(String name) {
    return '$nameさんからの招待';
  }

  @override
  String get otherRelayWarning =>
      'このグループは別のリレーを使っています。参加するとリレーが切り替わり、今のグループにはつながらなくなります。';

  @override
  String get cancel => 'キャンセル';

  @override
  String inviteTitle(String group) {
    return '$groupに招待';
  }

  @override
  String get inviteScanHint => 'このQRを友達にスキャンしてもらいましょう';

  @override
  String get shareLink => 'リンクを共有';

  @override
  String get copyLink => 'リンクをコピー';

  @override
  String get linkCopied => 'リンクをコピーしました';

  @override
  String get inviteWarning => 'このリンクがあれば誰でもグループに参加できます。友達にだけ渡してください。';

  @override
  String get groupFallback => 'グループ';

  @override
  String get leaveGroupQuestion => 'グループを退出しますか？';

  @override
  String get leaveGroupBody => '友達はこのグループであなたを探せなくなります。';

  @override
  String get leave => '退出';

  @override
  String get removeMember => 'グループから外す';

  @override
  String removeMemberQuestion(String name) {
    return '$nameさんを外しますか？';
  }

  @override
  String get removeMemberBody => '全員のリストから消えます。本人がアプリを開くと戻ります。';

  @override
  String get removeAction => '外す';

  @override
  String get viewInvite => '招待を表示';

  @override
  String get leaveGroup => 'グループを退出';

  @override
  String get me => '自分';

  @override
  String get addMembers => 'メンバーを追加';

  @override
  String get back => '戻る';

  @override
  String get members => 'メンバー';

  @override
  String get viewRadar => 'レーダー表示';

  @override
  String get viewCompass => 'コンパス表示';

  @override
  String get stopGuidance => '案内を終了';

  @override
  String get refresh => '更新';

  @override
  String get follow5min => '5分間追跡';

  @override
  String stopWithTime(String time) {
    return '停止 $time';
  }

  @override
  String get aloneInGroup => 'このグループにはあなたしかいません。';

  @override
  String get inviteFriends => '友達を招待';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '友達 · $count人を表示中',
    );
    return '$_temp0';
  }

  @override
  String get waiting => '待機中…';

  @override
  String get searching => '検索中…';

  @override
  String get nobodyToFind => '探す相手がいません';

  @override
  String get justNow => 'たった今';

  @override
  String secondsAgo(int n) {
    return '$n秒前';
  }

  @override
  String minutesAgo(int n) {
    return '$n分前';
  }

  @override
  String hoursAgo(int n) {
    return '$n時間前';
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
  String get compassUnavailable => 'コンパスを使えません — 上が北です';

  @override
  String get compassUnreliable => 'コンパスの精度が低下 — 8の字に動かして調整してください';

  @override
  String get compassN => '北';

  @override
  String get compassE => '東';

  @override
  String get compassS => '南';

  @override
  String get compassW => '西';

  @override
  String get relayConnected => '接続済み';

  @override
  String get relayConnecting => '接続中…';

  @override
  String get relayOffline => 'オフライン';

  @override
  String get relayNotConfigured => 'リレー未設定';

  @override
  String get relayAlertNone => 'リレーがありません。招待をスキャンするか、アドレスを入力してください。';

  @override
  String get relayAlertOffline => 'リレーに接続できません。自動で再試行します。';

  @override
  String get stayFindable => 'いつでも見つかる';

  @override
  String get stayFindableOff => '画面オフでも';

  @override
  String get stayFindableOn => '画面オフでも友達が見つけられます';

  @override
  String get stayFindableNeedPerms => 'いつでも見つかるようにするには、位置情報と通知を許可してください。';

  @override
  String get allReady => '準備完了';

  @override
  String get gpsOff => 'GPSがオフです';

  @override
  String get turnOn => 'オンにする';

  @override
  String get locationDenied => '位置情報が許可されていません';

  @override
  String get allow => '許可';

  @override
  String get locationAlways => '位置情報：「常に許可」を選択';

  @override
  String get adjust => '設定';

  @override
  String get notificationsBlocked => '通知がブロックされています';

  @override
  String get batteryRestricted => 'バッテリー：Androidがアプリを停止することがあります';

  @override
  String get fix => '修正';

  @override
  String get notifText => '友達があなたを見つけられます';

  @override
  String get notifChannelDesc => '友達があなたを見つけられる状態を保ちます。';

  @override
  String get settingsProfile => 'プロフィール';

  @override
  String get myName => '自分の名前';

  @override
  String get nameSaved => '名前を保存しました';

  @override
  String get relaySaved => 'リレーを保存しました';

  @override
  String get positionSaved => '位置を保存しました';

  @override
  String get settingsConnection => '接続';

  @override
  String get relayAddress => 'リレーのアドレス';

  @override
  String get save => '保存';

  @override
  String get relayHint => '設定は不要です。必要なときは招待が自動で変更します。';

  @override
  String get bluetoothTitle => '端末間のBluetooth';

  @override
  String get bluetoothSubtitle => '試験的機能、ネットワーク不要';

  @override
  String get settingsPositionDesktop => '自分の位置（パソコン）';

  @override
  String get latitude => '緯度';

  @override
  String get longitude => '経度';

  @override
  String get settingsHelp => 'ヘルプ';

  @override
  String get replayTutorial => 'チュートリアルをもう一度見る';

  @override
  String updateAvailable(String version) {
    return 'バージョン$versionがあります';
  }

  @override
  String get install => 'インストール';

  @override
  String get later => 'あとで';

  @override
  String appVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get checkUpdate => '確認';

  @override
  String get upToDate => '最新バージョンです';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get themeAuto => '自動';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String autoStopAt(String time) {
    return '$timeに停止';
  }

  @override
  String get noTimeLimit => '制限なし';

  @override
  String get change => '変更';

  @override
  String get stayFindableFor => '見つかる状態を続ける時間';

  @override
  String hoursShort(int n) {
    return '$n時間';
  }

  @override
  String get otherDuration => 'その他…';

  @override
  String get durationHours => '時間数';

  @override
  String get meetingPoint => '待ち合わせ場所';

  @override
  String get meetingPointExplain => '今いる場所に目印を置きます。友達のコンパスがそこを指せます。';

  @override
  String get meetingPointName => '名前（任意）';

  @override
  String get meetingPointHint => 'テント、車…';

  @override
  String get meetingPointSetHere => 'ここに置く';

  @override
  String get meetingPointRemove => '削除';

  @override
  String meetingPointBy(String name) {
    return '$nameさんが設定';
  }

  @override
  String get positionUnavailable => '位置情報を取得できません';

  @override
  String get rally => 'みんなを呼ぶ';

  @override
  String get rallySent => '呼びかけを送信しました';

  @override
  String get rallyNotSent => 'オフライン：送信できません';

  @override
  String rallyNotifTitle(String name) {
    return '$nameさんがみんなを呼んでいます';
  }

  @override
  String get rallyChannel => '集合の呼びかけ';

  @override
  String get rallyMine => 'みんなを呼びました';

  @override
  String get rallyYes => '行きます';

  @override
  String get rallyNo => '行きません';

  @override
  String rallyComing(String name) {
    return '$nameさんが向かっています';
  }

  @override
  String rallyNotComing(String name) {
    return '$nameさんは来ません';
  }

  @override
  String get veryClose => 'すぐ近く';

  @override
  String get skip => 'スキップ';

  @override
  String get next => '次へ';

  @override
  String get letsGo => 'さあ始めよう';

  @override
  String get tuto1Title => '矢印をたどろう';

  @override
  String get tuto1Body =>
      'グループをタップすると、コンパスが一番近くの友達の方向と距離を示します。別の名前をタップすると、探す相手を切り替えられます。';

  @override
  String get tuto2Title => '友達を招待しよう';

  @override
  String get tuto2Body => 'グループを作成して、QRコードを見せましょう。友達がスキャンするだけで参加完了。設定は何もいりません。';

  @override
  String get tuto3Title => 'いつでも見つかるように';

  @override
  String get tuto3Body =>
      '「いつでも見つかる」をオンにすると、画面がオフでも、選んだ時間のあいだ友達があなたを見つけられます。端末の設定が妨げになっているときは、アプリがお知らせします。';

  @override
  String get tuto4Title => '仲間だけの共有';

  @override
  String get tuto4Body =>
      'あなたの位置は暗号化され、グループのメンバーしか読めません。送信されるのは、友達がリクエストしたときだけです。';

  @override
  String get tuto5Title => '待ち合わせ場所を決めよう';

  @override
  String get tuto5Body =>
      '旗をタップすると、今いる場所に待ち合わせ場所を置けます。ベルでみんなを呼ぶと、友達に通知が届き、来るかどうか返事できます。';
}
