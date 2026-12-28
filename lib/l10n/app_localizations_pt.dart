// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTagline => 'Encontre seus amigos na multidão.';

  @override
  String get privacyLine => 'Posições criptografadas: só seus amigos as veem.';

  @override
  String get yourName => 'Seu nome';

  @override
  String get start => 'Começar';

  @override
  String get myGroups => 'Meus grupos';

  @override
  String get settings => 'Ajustes';

  @override
  String get noGroupYet => 'Ainda sem grupos';

  @override
  String get noGroupHint => 'Crie o seu ou entre no de um amigo.';

  @override
  String get create => 'Criar';

  @override
  String get join => 'Entrar';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membros',
      one: '$count membro',
    );
    return '$_temp0';
  }

  @override
  String get onlyYou => 'Só você por enquanto';

  @override
  String get newGroup => 'Novo grupo';

  @override
  String get groupName => 'Nome do grupo';

  @override
  String get inviteAfterHint => 'Você convida seus amigos logo em seguida.';

  @override
  String get joinGroupTitle => 'Entrar num grupo';

  @override
  String get scanQr => 'Ler um código QR';

  @override
  String get scanQrUnavailable => 'Ler um QR (sem câmera aqui)';

  @override
  String get orPasteLink => 'ou cole o link recebido';

  @override
  String get invalidInvite => 'Convite inválido';

  @override
  String get groupJoined => 'Você entrou';

  @override
  String get scanTitle => 'Ler o QR';

  @override
  String get cameraDenied => 'Câmera negada';

  @override
  String get cameraUnavailable => 'Câmera indisponível';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get joinConfirmTitle => 'Entrar no grupo?';

  @override
  String invitedBy(String name) {
    return 'Convite de $name';
  }

  @override
  String get otherRelayWarning =>
      'Este grupo usa outro relé. Entrar nele troca o seu: seus grupos atuais ficarão inacessíveis.';

  @override
  String get cancel => 'Cancelar';

  @override
  String inviteTitle(String group) {
    return 'Convidar para $group';
  }

  @override
  String get inviteScanHint => 'Peça ao seu amigo para ler este QR';

  @override
  String get shareLink => 'Enviar link';

  @override
  String get copyLink => 'Copiar link';

  @override
  String get linkCopied => 'Link copiado';

  @override
  String get inviteWarning =>
      'Quem tiver este link entra no grupo: passe só para seus amigos.';

  @override
  String get groupFallback => 'Grupo';

  @override
  String get leaveGroupQuestion => 'Sair do grupo?';

  @override
  String get leaveGroupBody =>
      'Seus amigos não poderão mais localizar você aqui.';

  @override
  String get leave => 'Sair';

  @override
  String get removeMember => 'Remover do grupo';

  @override
  String removeMemberQuestion(String name) {
    return 'Remover $name?';
  }

  @override
  String get removeMemberBody =>
      'Some da lista de todos. Se abrir o app de novo, volta.';

  @override
  String get removeAction => 'Remover';

  @override
  String get viewInvite => 'Ver o convite';

  @override
  String get leaveGroup => 'Sair do grupo';

  @override
  String get me => 'eu';

  @override
  String get addMembers => 'Adicionar membros';

  @override
  String get back => 'Voltar';

  @override
  String get members => 'Membros';

  @override
  String get viewRadar => 'Ver radar';

  @override
  String get viewCompass => 'Ver bússola';

  @override
  String get stopGuidance => 'Parar orientação';

  @override
  String get refresh => 'Atualizar';

  @override
  String get follow5min => 'Seguir 5 min';

  @override
  String stopWithTime(String time) {
    return 'Parar $time';
  }

  @override
  String get aloneInGroup => 'Só você neste grupo.';

  @override
  String get inviteFriends => 'Convidar amigos';

  @override
  String friendsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amigos · $count visíveis',
      one: 'Amigos · $count visível',
    );
    return '$_temp0';
  }

  @override
  String get waiting => 'em espera…';

  @override
  String get searching => 'Procurando…';

  @override
  String get nobodyToFind => 'Ninguém a encontrar';

  @override
  String get justNow => 'agora';

  @override
  String secondsAgo(int n) {
    return 'há $n s';
  }

  @override
  String minutesAgo(int n) {
    return 'há $n min';
  }

  @override
  String hoursAgo(int n) {
    return 'há $n h';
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
  String get compassUnavailable => 'Bússola indisponível — norte para cima';

  @override
  String get compassUnreliable =>
      'Bússola imprecisa — calibre-a (movimento em 8)';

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
  String get relayOffline => 'Offline';

  @override
  String get relayNotConfigured => 'Relé não configurado';

  @override
  String get relayAlertNone =>
      'Nenhum relé. Leia um convite ou digite o endereço.';

  @override
  String get relayAlertOffline =>
      'Relé inacessível. Nova tentativa automática.';

  @override
  String get stayFindable => 'Ficar localizável';

  @override
  String get stayFindableOff => 'Mesmo com a tela desligada';

  @override
  String get stayFindableOn => 'Seus amigos acham você, tela desligada';

  @override
  String get stayFindableNeedPerms =>
      'Permita a localização e as notificações para ficar localizável.';

  @override
  String get allReady => 'Tudo pronto';

  @override
  String get gpsOff => 'GPS desligado';

  @override
  String get turnOn => 'Ligar';

  @override
  String get locationDenied => 'Localização negada';

  @override
  String get allow => 'Permitir';

  @override
  String get locationAlways => 'Localização: permita sempre';

  @override
  String get adjust => 'Ajustar';

  @override
  String get notificationsBlocked => 'Notificações bloqueadas';

  @override
  String get batteryRestricted => 'Bateria: o Android pode fechar o app';

  @override
  String get fix => 'Corrigir';

  @override
  String get notifText => 'Seus amigos podem encontrar você';

  @override
  String get notifChannelDesc => 'Mantém você localizável para seus amigos.';

  @override
  String get settingsProfile => 'Perfil';

  @override
  String get myName => 'Meu nome';

  @override
  String get nameSaved => 'Nome salvo';

  @override
  String get relaySaved => 'Relé salvo';

  @override
  String get positionSaved => 'Posição salva';

  @override
  String get settingsConnection => 'Conexão';

  @override
  String get relayAddress => 'Endereço do relé';

  @override
  String get save => 'Salvar';

  @override
  String get relayHint => 'Nada a ajustar: um convite muda isso se necessário.';

  @override
  String get bluetoothTitle => 'Bluetooth entre telefones';

  @override
  String get bluetoothSubtitle => 'Experimental, sem rede';

  @override
  String get settingsPositionDesktop => 'Minha posição (computador)';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get settingsHelp => 'Ajuda';

  @override
  String get replayTutorial => 'Rever o tutorial';

  @override
  String updateAvailable(String version) {
    return 'Versão $version disponível';
  }

  @override
  String get install => 'Instalar';

  @override
  String get later => 'Mais tarde';

  @override
  String appVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get checkUpdate => 'Verificar';

  @override
  String get upToDate => 'Você tem a versão mais recente';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String autoStopAt(String time) {
    return 'Desliga às $time';
  }

  @override
  String get noTimeLimit => 'Sem limite';

  @override
  String get change => 'Alterar';

  @override
  String get stayFindableFor => 'Ficar localizável por';

  @override
  String hoursShort(int n) {
    return '$n h';
  }

  @override
  String get otherDuration => 'Outra…';

  @override
  String get durationHours => 'Número de horas';

  @override
  String get meetingPoint => 'Ponto de encontro';

  @override
  String get meetingPointExplain =>
      'Marque o lugar onde você está. A bússola dos seus amigos pode apontar para ele.';

  @override
  String get meetingPointName => 'Nome (opcional)';

  @override
  String get meetingPointHint => 'Barraca, carro…';

  @override
  String get meetingPointSetHere => 'Marcar aqui';

  @override
  String get meetingPointRemove => 'Excluir';

  @override
  String meetingPointBy(String name) {
    return 'marcado por $name';
  }

  @override
  String get positionUnavailable => 'Posição indisponível';

  @override
  String get rally => 'Chamar todo mundo';

  @override
  String get rallySent => 'Chamado enviado';

  @override
  String get rallyNotSent => 'Offline: não enviado';

  @override
  String rallyNotifTitle(String name) {
    return '$name está chamando todos';
  }

  @override
  String get rallyChannel => 'Chamado do grupo';

  @override
  String get rallyMine => 'Você chamou todo mundo';

  @override
  String get rallyYes => 'Estou indo';

  @override
  String get rallyNo => 'Não vou';

  @override
  String rallyComing(String name) {
    return '$name está indo';
  }

  @override
  String rallyNotComing(String name) {
    return '$name não vai';
  }

  @override
  String get veryClose => 'bem perto';

  @override
  String get skip => 'Pular';

  @override
  String get next => 'Avançar';

  @override
  String get letsGo => 'Vamos lá';

  @override
  String get tuto1Title => 'Siga a seta';

  @override
  String get tuto1Body =>
      'Toque num grupo: a bússola aponta para o amigo mais próximo, com a distância. Toque em outro nome para mudar de amigo.';

  @override
  String get tuto2Title => 'Convide seus amigos';

  @override
  String get tuto2Body =>
      'Crie um grupo e mostre o código QR. Seus amigos o leem e já estão no grupo, sem configurar nada.';

  @override
  String get tuto3Title => 'Fique localizável';

  @override
  String get tuto3Body =>
      'Ative “Ficar localizável”: seus amigos encontram você mesmo com a tela desligada, pelo tempo que escolher. Se um ajuste do telefone atrapalhar, o app diz qual.';

  @override
  String get tuto4Title => 'Só entre vocês';

  @override
  String get tuto4Body =>
      'Sua posição é criptografada: só os membros do grupo conseguem ler. Ela só é enviada quando um amigo pede.';

  @override
  String get tuto5Title => 'Combine um ponto de encontro';

  @override
  String get tuto5Body =>
      'Toque na bandeira para marcar um ponto de encontro onde você está. O sino chama todo mundo: seus amigos são avisados e dizem se vão.';
}
