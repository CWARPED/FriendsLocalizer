// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTagline => '在人群中找到你的朋友。';

  @override
  String get privacyLine => '位置已加密：只有你的朋友能看到。';

  @override
  String get yourName => '你的名字';

  @override
  String get start => '开始';

  @override
  String get myGroups => '我的群组';

  @override
  String get settings => '设置';

  @override
  String get noGroupYet => '还没有群组';

  @override
  String get noGroupHint => '创建一个，或加入朋友的群组。';

  @override
  String get create => '创建';

  @override
  String get join => '加入';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 位成员',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => '目前只有你';

  @override
  String get newGroup => '新建群组';

  @override
  String get groupName => '群组名称';

  @override
  String get inviteAfterHint => '创建后即可邀请朋友。';

  @override
  String get joinGroupTitle => '加入群组';

  @override
  String get scanQr => '扫描二维码';

  @override
  String get scanQrUnavailable => '扫描二维码（此设备无摄像头）';

  @override
  String get orPasteLink => '或粘贴收到的链接';

  @override
  String get invalidInvite => '邀请无效';

  @override
  String get groupJoined => '已加入群组';

  @override
  String get scanTitle => '扫描二维码';

  @override
  String get cameraDenied => '相机权限被拒绝';

  @override
  String get cameraUnavailable => '相机不可用';

  @override
  String get retry => '重试';

  @override
  String get joinConfirmTitle => '加入该群组？';

  @override
  String invitedBy(String name) {
    return '邀请人：$name';
  }

  @override
  String get otherRelayWarning => '该群组使用另一个中继。加入后你的中继会被更换：你现有的群组将无法再连接。';

  @override
  String get cancel => '取消';

  @override
  String inviteTitle(String group) {
    return '邀请加入$group';
  }

  @override
  String get inviteScanHint => '让朋友扫描这个二维码';

  @override
  String get shareLink => '分享链接';

  @override
  String get copyLink => '复制链接';

  @override
  String get linkCopied => '链接已复制';

  @override
  String get inviteWarning => '任何拿到此链接的人都能加入群组：只发给你的朋友。';

  @override
  String get groupFallback => '群组';

  @override
  String get leaveGroupQuestion => '退出群组？';

  @override
  String get leaveGroupBody => '朋友将无法再在这里定位你。';

  @override
  String get leave => '退出';

  @override
  String get removeMember => '移出群组';

  @override
  String removeMemberQuestion(String name) {
    return '移除$name？';
  }

  @override
  String get removeMemberBody => '会从所有人的列表中消失。对方再次打开应用就会回来。';

  @override
  String get removeAction => '移除';

  @override
  String get viewInvite => '查看邀请';

  @override
  String get leaveGroup => '退出群组';

  @override
  String get me => '我';

  @override
  String get addMembers => '添加成员';

  @override
  String get back => '返回';

  @override
  String get members => '成员';

  @override
  String get viewRadar => '雷达视图';

  @override
  String get viewCompass => '指南针视图';

  @override
  String get stopGuidance => '停止导向';

  @override
  String get refresh => '刷新';

  @override
  String get follow5min => '跟踪 5 分钟';

  @override
  String stopWithTime(String time) {
    return '停止 $time';
  }

  @override
  String get aloneInGroup => '这个群组里只有你。';

  @override
  String get inviteFriends => '邀请朋友';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '朋友 · 显示 $count 位',
    );
    return '$_temp0';
  }

  @override
  String get waiting => '等待中…';

  @override
  String get searching => '搜索中…';

  @override
  String get nobodyToFind => '没有可找的人';

  @override
  String get justNow => '刚刚';

  @override
  String secondsAgo(int n) {
    return '$n 秒前';
  }

  @override
  String minutesAgo(int n) {
    return '$n 分钟前';
  }

  @override
  String hoursAgo(int n) {
    return '$n 小时前';
  }

  @override
  String distanceMeters(String n) {
    return '$n 米';
  }

  @override
  String distanceKm(String n) {
    return '$n 公里';
  }

  @override
  String get compassUnavailable => '指南针不可用 — 上方为北';

  @override
  String get compassUnreliable => '指南针不准 — 请校准（画 8 字）';

  @override
  String get compassN => '北';

  @override
  String get compassE => '东';

  @override
  String get compassS => '南';

  @override
  String get compassW => '西';

  @override
  String get relayConnected => '已连接';

  @override
  String get relayConnecting => '连接中…';

  @override
  String get relayOffline => '离线';

  @override
  String get relayNotConfigured => '未设置中继';

  @override
  String get relayAlertNone => '没有中继。请扫描邀请或输入中继地址。';

  @override
  String get relayAlertOffline => '无法连接中继，将自动重试。';

  @override
  String get stayFindable => '保持可定位';

  @override
  String get stayFindableOff => '熄屏时也有效';

  @override
  String get stayFindableOn => '熄屏时朋友也能找到你';

  @override
  String get stayFindableNeedPerms => '请允许定位和通知，才能保持可定位。';

  @override
  String get allReady => '一切就绪';

  @override
  String get gpsOff => 'GPS 已关闭';

  @override
  String get turnOn => '开启';

  @override
  String get locationDenied => '定位权限被拒绝';

  @override
  String get allow => '允许';

  @override
  String get locationAlways => '定位：请选择“始终允许”';

  @override
  String get adjust => '去设置';

  @override
  String get notificationsBlocked => '通知已被屏蔽';

  @override
  String get batteryRestricted => '电池：Android 可能会关闭本应用';

  @override
  String get fix => '修复';

  @override
  String get notifText => '朋友可以找到你';

  @override
  String get notifChannelDesc => '让朋友随时能找到你。';

  @override
  String get settingsProfile => '个人资料';

  @override
  String get myName => '我的名字';

  @override
  String get nameSaved => '名字已保存';

  @override
  String get relaySaved => '中继已保存';

  @override
  String get positionSaved => '位置已保存';

  @override
  String get settingsConnection => '连接';

  @override
  String get relayAddress => '中继地址';

  @override
  String get save => '保存';

  @override
  String get relayHint => '无需设置：需要时邀请会自动更改。';

  @override
  String get bluetoothTitle => '手机间蓝牙';

  @override
  String get bluetoothSubtitle => '实验性功能，无需网络';

  @override
  String get settingsPositionDesktop => '我的位置（电脑）';

  @override
  String get latitude => '纬度';

  @override
  String get longitude => '经度';

  @override
  String get settingsHelp => '帮助';

  @override
  String get replayTutorial => '重看教程';

  @override
  String updateAvailable(String version) {
    return '有新版本 $version';
  }

  @override
  String get install => '安装';

  @override
  String get later => '以后再说';

  @override
  String appVersion(String version) {
    return '版本 $version';
  }

  @override
  String get checkUpdate => '检查';

  @override
  String get upToDate => '已是最新版本';

  @override
  String get settingsTheme => '主题';

  @override
  String get themeAuto => '自动';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String autoStopAt(String time) {
    return '$time 停止';
  }

  @override
  String get noTimeLimit => '不限时';

  @override
  String get change => '更改';

  @override
  String get stayFindableFor => '保持可定位时长';

  @override
  String hoursShort(int n) {
    return '$n 小时';
  }

  @override
  String get otherDuration => '其他…';

  @override
  String get durationHours => '小时数';

  @override
  String get meetingPoint => '集合点';

  @override
  String get meetingPointExplain => '在你所在的位置放一个标记，朋友的指南针可以指向它。';

  @override
  String get meetingPointName => '名称（可选）';

  @override
  String get meetingPointHint => '帐篷、车…';

  @override
  String get meetingPointSetHere => '设在这里';

  @override
  String get meetingPointRemove => '删除';

  @override
  String meetingPointBy(String name) {
    return '由$name设置';
  }

  @override
  String get positionUnavailable => '无法获取位置';

  @override
  String get rally => '召集大家';

  @override
  String get rallySent => '已发出召集';

  @override
  String get rallyNotSent => '离线：未发出';

  @override
  String rallyNotifTitle(String name) {
    return '$name正在召集大家';
  }

  @override
  String get rallyChannel => '集合召集';

  @override
  String get rallyMine => '你已召集大家';

  @override
  String get rallyYes => '马上到';

  @override
  String get rallyNo => '不去了';

  @override
  String rallyComing(String name) {
    return '$name马上到';
  }

  @override
  String rallyNotComing(String name) {
    return '$name不来了';
  }

  @override
  String get veryClose => '就在附近';

  @override
  String get skip => '跳过';

  @override
  String get next => '下一步';

  @override
  String get letsGo => '开始吧';

  @override
  String get tuto1Title => '跟着箭头走';

  @override
  String get tuto1Body => '点一个群组：指南针会指向离你最近的朋友，并显示距离。点另一个名字即可切换朋友。';

  @override
  String get tuto2Title => '邀请朋友';

  @override
  String get tuto2Body => '创建群组并出示二维码。朋友扫一扫就进群，无需任何设置。';

  @override
  String get tuto3Title => '保持可定位';

  @override
  String get tuto3Body =>
      '开启“保持可定位”：熄屏时朋友也能找到你，时长由你选择。如果手机的某项设置有妨碍，应用会告诉你是哪一项。';

  @override
  String get tuto4Title => '只在你们之间';

  @override
  String get tuto4Body => '你的位置已加密：只有群组成员能读取。只有朋友请求时才会发送。';

  @override
  String get tuto5Title => '约个集合点';

  @override
  String get tuto5Body => '点一下旗子，在你所在的位置设一个集合点。点铃铛召集大家：朋友们会收到通知，并回复来不来。';
}
