// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTagline => 'Find your friends in the crowd.';

  @override
  String get privacyLine =>
      'Encrypted positions: only your friends can see them.';

  @override
  String get yourName => 'Your first name';

  @override
  String get start => 'Get started';

  @override
  String get myGroups => 'My groups';

  @override
  String get settings => 'Settings';

  @override
  String get noGroupYet => 'No groups yet';

  @override
  String get noGroupHint => 'Create one or join a friend\'s.';

  @override
  String get create => 'Create';

  @override
  String get join => 'Join';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'Just you for now';

  @override
  String get newGroup => 'New group';

  @override
  String get groupName => 'Group name';

  @override
  String get inviteAfterHint => 'You\'ll invite your friends right after.';

  @override
  String get joinGroupTitle => 'Join a group';

  @override
  String get scanQr => 'Scan a QR code';

  @override
  String get scanQrUnavailable => 'Scan a QR (no camera here)';

  @override
  String get orPasteLink => 'or paste the link you received';

  @override
  String get invalidInvite => 'Invalid invitation';

  @override
  String get groupJoined => 'Group joined';

  @override
  String get scanTitle => 'Scan the QR';

  @override
  String get cameraDenied => 'Camera access denied';

  @override
  String get cameraUnavailable => 'Camera unavailable';

  @override
  String get retry => 'Retry';

  @override
  String get joinConfirmTitle => 'Join this group?';

  @override
  String invitedBy(String name) {
    return 'Invited by $name';
  }

  @override
  String get otherRelayWarning =>
      'This group uses another relay. Joining it switches your relay: your current groups will no longer be reachable.';

  @override
  String get cancel => 'Cancel';

  @override
  String inviteTitle(String group) {
    return 'Invite to $group';
  }

  @override
  String get inviteScanHint => 'Have your friend scan this QR';

  @override
  String get shareLink => 'Share link';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get inviteWarning =>
      'Anyone with this link can join the group: only give it to your friends.';

  @override
  String get groupFallback => 'Group';

  @override
  String get leaveGroupQuestion => 'Leave the group?';

  @override
  String get leaveGroupBody =>
      'Your friends won\'t be able to locate you here anymore.';

  @override
  String get leave => 'Leave';

  @override
  String get removeMember => 'Remove from group';

  @override
  String removeMemberQuestion(String name) {
    return 'Remove $name?';
  }

  @override
  String get removeMemberBody =>
      'They disappear from everyone\'s list. If they open the app again, they come back.';

  @override
  String get removeAction => 'Remove';

  @override
  String get viewInvite => 'Show invitation';

  @override
  String get leaveGroup => 'Leave group';

  @override
  String get me => 'me';

  @override
  String get addMembers => 'Add members';

  @override
  String get back => 'Back';

  @override
  String get members => 'Members';

  @override
  String get viewRadar => 'Radar view';

  @override
  String get viewCompass => 'Compass view';

  @override
  String get stopGuidance => 'Stop guidance';

  @override
  String get refresh => 'Refresh';

  @override
  String get follow5min => 'Follow 5 min';

  @override
  String stopWithTime(String time) {
    return 'Stop $time';
  }

  @override
  String get aloneInGroup => 'You\'re alone in this group.';

  @override
  String get inviteFriends => 'Invite friends';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Friends · $count shown',
      one: 'Friends · 1 shown',
    );
    return '$_temp0';
  }

  @override
  String get waiting => 'waiting…';

  @override
  String get searching => 'Searching…';

  @override
  String get nobodyToFind => 'Nobody to find';

  @override
  String get justNow => 'just now';

  @override
  String secondsAgo(int n) {
    return '$n s ago';
  }

  @override
  String minutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String hoursAgo(int n) {
    return '$n h ago';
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
  String get compassUnavailable => 'Compass unavailable — north is up';

  @override
  String get compassUnreliable =>
      'Compass unreliable — calibrate it (figure-8 motion)';

  @override
  String get compassN => 'N';

  @override
  String get compassE => 'E';

  @override
  String get compassS => 'S';

  @override
  String get compassW => 'W';

  @override
  String get relayConnected => 'Connected';

  @override
  String get relayConnecting => 'Connecting…';

  @override
  String get relayOffline => 'Offline';

  @override
  String get relayNotConfigured => 'Relay not set up';

  @override
  String get relayAlertNone =>
      'No relay. Scan an invitation or enter its address.';

  @override
  String get relayAlertOffline => 'Relay unreachable. Retrying automatically.';

  @override
  String get stayFindable => 'Stay findable';

  @override
  String get stayFindableOff => 'Even with the screen off';

  @override
  String get stayFindableOn => 'Friends can find you, screen off';

  @override
  String get stayFindableNeedPerms =>
      'Allow location and notifications to stay findable.';

  @override
  String get allReady => 'All set';

  @override
  String get gpsOff => 'GPS is off';

  @override
  String get turnOn => 'Turn on';

  @override
  String get locationDenied => 'Location denied';

  @override
  String get allow => 'Allow';

  @override
  String get locationAlways => 'Location: choose “Always”';

  @override
  String get adjust => 'Fix';

  @override
  String get notificationsBlocked => 'Notifications blocked';

  @override
  String get batteryRestricted => 'Battery: Android may stop the app';

  @override
  String get fix => 'Fix';

  @override
  String get notifText => 'Your friends can find you';

  @override
  String get notifChannelDesc => 'Keeps you findable by your friends.';

  @override
  String get settingsProfile => 'Profile';

  @override
  String get myName => 'My first name';

  @override
  String get nameSaved => 'Name saved';

  @override
  String get relaySaved => 'Relay saved';

  @override
  String get positionSaved => 'Position saved';

  @override
  String get settingsConnection => 'Connection';

  @override
  String get relayAddress => 'Relay address';

  @override
  String get save => 'Save';

  @override
  String get relayHint =>
      'Nothing to set up: an invitation changes it if needed.';

  @override
  String get bluetoothTitle => 'Bluetooth between phones';

  @override
  String get bluetoothSubtitle => 'Experimental, no network needed';

  @override
  String get settingsPositionDesktop => 'My position (computer)';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get settingsHelp => 'Help';

  @override
  String get replayTutorial => 'Replay the tutorial';

  @override
  String updateAvailable(String version) {
    return 'Version $version available';
  }

  @override
  String get install => 'Install';

  @override
  String get later => 'Later';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get checkUpdate => 'Check';

  @override
  String get upToDate => 'You have the latest version';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String autoStopAt(String time) {
    return 'Stops at $time';
  }

  @override
  String get noTimeLimit => 'No limit';

  @override
  String get change => 'Change';

  @override
  String get stayFindableFor => 'Stay findable for';

  @override
  String hoursShort(int n) {
    return '$n h';
  }

  @override
  String get otherDuration => 'Other…';

  @override
  String get durationHours => 'Number of hours';

  @override
  String get meetingPoint => 'Meeting point';

  @override
  String get meetingPointExplain =>
      'Drop a marker where you are. Your friends\' compass can point to it.';

  @override
  String get meetingPointName => 'Name (optional)';

  @override
  String get meetingPointHint => 'Tent, car…';

  @override
  String get meetingPointSetHere => 'Set here';

  @override
  String get meetingPointRemove => 'Delete';

  @override
  String meetingPointBy(String name) {
    return 'set by $name';
  }

  @override
  String get positionUnavailable => 'Position unavailable';

  @override
  String get rally => 'Rally everyone';

  @override
  String get rallySent => 'Rally call sent';

  @override
  String get rallyNotSent => 'Offline: not sent';

  @override
  String rallyNotifTitle(String name) {
    return '$name is calling everyone';
  }

  @override
  String get rallyChannel => 'Rally call';

  @override
  String get rallyMine => 'You called everyone';

  @override
  String get rallyYes => 'On my way';

  @override
  String get rallyNo => 'Not coming';

  @override
  String rallyComing(String name) {
    return '$name is on the way';
  }

  @override
  String rallyNotComing(String name) {
    return '$name isn\'t coming';
  }

  @override
  String get veryClose => 'very close';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get letsGo => 'Let\'s go';

  @override
  String get tuto1Title => 'Follow the arrow';

  @override
  String get tuto1Body =>
      'Tap a group: the compass points to your nearest friend, with the distance. Tap another name to switch friends.';

  @override
  String get tuto2Title => 'Invite your friends';

  @override
  String get tuto2Body =>
      'Create a group and show its QR code. Your friends scan it and they\'re in, with nothing to set up.';

  @override
  String get tuto3Title => 'Stay findable';

  @override
  String get tuto3Body =>
      'Turn on “Stay findable”: friends can find you even with the screen off, for as long as you choose. If a phone setting gets in the way, the app tells you which.';

  @override
  String get tuto4Title => 'Just between you';

  @override
  String get tuto4Body =>
      'Your position is encrypted: only group members can read it. It\'s only sent when a friend asks for it.';

  @override
  String get tuto5Title => 'Pick a meeting point';

  @override
  String get tuto5Body =>
      'Tap the flag to set a meeting point where you are. The bell calls everyone there: your friends get notified and say if they\'re coming.';
}
