// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Offband MeshCore';

  @override
  String get nav_contacts => 'Contactos';

  @override
  String get nav_channels => 'Canais';

  @override
  String get nav_map => 'Mapa';

  @override
  String get common_cancel => 'Cancelar';

  @override
  String get common_ok => 'Tudo bem';

  @override
  String get common_connect => 'Conectar';

  @override
  String get common_unknownDevice => 'Dispositivo Desconhecido';

  @override
  String get common_save => 'Salvar';

  @override
  String get common_delete => 'Excluir';

  @override
  String get common_deleteAll => 'Excluir Tudo';

  @override
  String get common_close => 'Fechar';

  @override
  String get common_done => 'Done';

  @override
  String get common_edit => 'Editar';

  @override
  String get common_add => 'Adicionar';

  @override
  String get common_settings => 'Configurações';

  @override
  String get common_disconnect => 'Desconectar';

  @override
  String get common_connected => 'Conectado';

  @override
  String get common_disconnected => 'Desconectado';

  @override
  String get common_create => 'Criar';

  @override
  String get common_continue => 'Continuar';

  @override
  String get common_share => 'Compartilhar';

  @override
  String get common_copy => 'Copiar';

  @override
  String get common_retry => 'Tentar novamente';

  @override
  String get common_stop => 'Stop';

  @override
  String get common_hide => 'Esconder';

  @override
  String get common_remove => 'Remover';

  @override
  String get common_enable => 'Ativar';

  @override
  String get common_disable => 'Desativar';

  @override
  String get common_reboot => 'Reiniciar';

  @override
  String get common_loading => 'Carregando...';

  @override
  String get common_notAvailable => '—';

  @override
  String common_voltageValue(String volts) {
    return '$volts V';
  }

  @override
  String common_percentValue(int percent) {
    return '$percent%';
  }

  @override
  String get common_autoRefresh => 'Atualização automática';

  @override
  String get common_interval => 'Intervalo';

  @override
  String get scanner_title => 'MeshCore: Versão aberta';

  @override
  String get connectionChoiceUsbLabel => 'USB';

  @override
  String get connectionChoiceBluetoothLabel => 'Bluetooth';

  @override
  String get connectionChoiceTcpLabel => 'TCP';

  @override
  String get tcpScreenTitle => 'Estabelecer conexão via TCP';

  @override
  String get tcpHostLabel => 'Endereço IP';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Porta';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Insira o endereço final e conecte-se.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Conectando a $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'É necessário fornecer um endereço IP.';

  @override
  String get tcpErrorPortInvalid =>
      'O valor do porto deve estar entre 1 e 65535.';

  @override
  String get tcpErrorUnsupported =>
      'O protocolo TCP não é suportado nesta plataforma.';

  @override
  String get tcpErrorTimedOut => 'A conexão TCP expirou.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Falha na conexão TCP: $error';
  }

  @override
  String get usbScreenTitle => 'Conecte via USB';

  @override
  String get usbScreenSubtitle =>
      'Selecione um dispositivo serial detectado e conecte-o diretamente ao seu nó MeshCore.';

  @override
  String get usbScreenStatus => 'Selecione um dispositivo USB';

  @override
  String get usbScreenNote =>
      'A comunicação serial via USB está ativa em dispositivos Android e plataformas de desktop compatíveis.';

  @override
  String get usbScreenEmptyState =>
      'Nenhum dispositivo USB encontrado. Conecte um e atualize.';

  @override
  String get usbErrorPermissionDenied =>
      'A permissão para acesso via USB foi negada.';

  @override
  String get usbErrorDeviceMissing =>
      'O dispositivo USB selecionado não está mais disponível.';

  @override
  String get usbErrorInvalidPort => 'Selecione um dispositivo USB válido.';

  @override
  String get usbErrorBusy =>
      'Já existe uma solicitação de conexão USB em andamento.';

  @override
  String get usbErrorNotConnected => 'Não há nenhum dispositivo USB conectado.';

  @override
  String get usbErrorOpenFailed =>
      'Não foi possível abrir o dispositivo USB selecionado.';

  @override
  String get usbErrorConnectFailed =>
      'Não foi possível conectar ao dispositivo USB selecionado.';

  @override
  String get usbErrorUnsupported =>
      'A comunicação serial via USB não é suportada nesta plataforma.';

  @override
  String get usbErrorAlreadyActive => 'A conexão USB já está ativa.';

  @override
  String get usbErrorNoDeviceSelected =>
      'Nenhum dispositivo USB foi selecionado.';

  @override
  String get usbErrorPortClosed => 'A conexão USB não está ativa.';

  @override
  String get usbErrorConnectTimedOut =>
      'A conexão expirou. Verifique se o dispositivo possui o firmware USB Companion.';

  @override
  String get usbFallbackDeviceName => 'Dispositivo de Serial para a Web';

  @override
  String get usbStatus_notConnected => 'Selecione um dispositivo USB';

  @override
  String get usbStatus_connecting => 'Conectando ao dispositivo USB...';

  @override
  String get usbStatus_searching => 'Procurando por dispositivos USB...';

  @override
  String usbConnectionFailed(String error) {
    return 'Falha na conexão USB: $error';
  }

  @override
  String get scanner_scanning => 'Procurando por dispositivos...';

  @override
  String get scanner_connecting => 'Conectando...';

  @override
  String get scanner_disconnecting => 'Desconectando...';

  @override
  String get scanner_notConnected => 'Não está conectado';

  @override
  String scanner_reconnecting(String deviceName, int attempt, int maxAttempts) {
    return 'Reconnecting to $deviceName (attempt $attempt of $maxAttempts)';
  }

  @override
  String scanner_reconnectGaveUp(String deviceName) {
    return 'Couldn\'t reach $deviceName';
  }

  @override
  String usbPort_lastSeen(String name) {
    return 'Last seen: $name';
  }

  @override
  String usbPort_rename(String port) {
    return 'Name $port';
  }

  @override
  String get usbPort_nameHint => 'For example, RAK4630 on my desk';

  @override
  String get tcpHistory_title => 'Recent addresses';

  @override
  String tcpHistory_remove(String address) {
    return 'Remove $address';
  }

  @override
  String get lastRadio_title => 'Last connected radio';

  @override
  String get lastRadio_reconnect => 'Reconnect';

  @override
  String get lastRadio_forget => 'Forget';

  @override
  String get lastRadio_autoReconnect =>
      'Reconnect automatically when the app opens';

  @override
  String lastRadio_portMissing(String port) {
    return '$port isn\'t plugged in';
  }

  @override
  String lastRadio_portMissingOnOpen(String port) {
    return '$port isn\'t plugged in. Choose a port.';
  }

  @override
  String get connectBusy =>
      'Busy with another connection. Try again in a moment.';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Conectado a $deviceName';
  }

  @override
  String get scanner_searchingDevices => 'Procurando dispositivos MeshCore...';

  @override
  String get scanner_tapToScan =>
      'Toque em \"Escanear\" para encontrar dispositivos MeshCore';

  @override
  String get scanner_connectedBadge => 'Connected';

  @override
  String scanner_connectedToPhone(int count) {
    return 'Connected to this phone ($count)';
  }

  @override
  String get scanner_connectedToPhoneHint =>
      'Devices already connected to this phone. Tap one only if it is a MeshCore radio.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Falha na conexão: $error';
  }

  @override
  String get scanner_stop => 'Pare';

  @override
  String get scanner_scan => 'Digitalizar';

  @override
  String get scanner_bluetoothOff => 'Bluetooth está desativado';

  @override
  String get scanner_bluetoothOffMessage =>
      'Por favor, ative o Bluetooth para escanear por dispositivos.';

  @override
  String get scanner_scanFailedLocationOff =>
      'Location is off, so Android won\'t let the app scan for Bluetooth radios. Turn on Location in your phone\'s quick settings, then tap Scan again.';

  @override
  String get scanner_scanFailedGeneric =>
      'Could not start the Bluetooth scan. Tap Scan to try again. If it keeps failing, turn Bluetooth off and on.';

  @override
  String get scanner_connectFailedTransient =>
      'The radio refused the connection (a common transient Bluetooth error). It was already retried; wait a few seconds and try again.';

  @override
  String get scanner_connectFailedTimeout =>
      'The connection timed out. Check that the radio is powered, in range, and not already connected to another device.';

  @override
  String get scanner_connectFailedGeneric =>
      'Could not connect to the radio. Details are in the App Debug Log.';

  @override
  String get scanner_bleReleaseWarning =>
      'Radio may still be held by this device';

  @override
  String get scanner_bleReleaseWarningMessage =>
      'The disconnect was not confirmed. If the radio does not reappear, toggle Bluetooth off and on, or force-stop the app.';

  @override
  String get scanner_chromeRequired => 'Navegador Chrome necessário';

  @override
  String get scanner_chromeRequiredMessage =>
      'Esta aplicação web requer o Google Chrome ou um navegador baseado no Chromium para suporte de Bluetooth.';

  @override
  String get scanner_enableBluetooth => 'Ative o Bluetooth';

  @override
  String get device_quickSwitch => 'Mudar rapidamente';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get deviceCli_title => 'Device CLI';

  @override
  String get deviceCli_remoteTitle => 'Remote CLI';

  @override
  String get deviceCli_entrySubtitle => 'Run commands on the connected radio';

  @override
  String deviceCli_nameRejected(String chars) {
    return 'Not sent - name can\'t contain: $chars';
  }

  @override
  String get deviceCli_commandHint => 'command...';

  @override
  String get deviceCli_emptyHint => 'Commands run on the connected device';

  @override
  String deviceCli_noReply(String command, String seconds) {
    return '$command: no reply in $seconds s';
  }

  @override
  String deviceCli_remoteNoReply(String command, String seconds) {
    return '$command: no reply in $seconds s. This radio may not allow remote CLI from you, or is unreachable. Not retried.';
  }

  @override
  String deviceCli_remoteUnsupported(String command) {
    return '$command: not sent. Your radio\'s firmware doesn\'t support remote CLI.';
  }

  @override
  String deviceCli_localUnsupported(String command) {
    return '$command: not sent. Your radio\'s firmware doesn\'t support the device CLI.';
  }

  @override
  String deviceCli_sendFailed(String error) {
    return 'Send failed: $error';
  }

  @override
  String get deviceCli_truncatedByDevice => 'reply truncated by the device';

  @override
  String get deviceCli_secretLongPressToCopy => 'secret, long-press to copy';

  @override
  String get deviceCli_secretCopied => 'Secret copied to clipboard';

  @override
  String deviceCli_latencyMs(int ms) {
    return '$ms ms';
  }

  @override
  String get settings_title => 'Configurações';

  @override
  String get settings_deviceInfo => 'Informações do Dispositivo';

  @override
  String get settings_appSettings => 'Configurações do App';

  @override
  String get settings_appSettingsSubtitle =>
      'Aparência, tradução e preferências de mapa';

  @override
  String get settings_messageSettings => 'Message Settings';

  @override
  String get settings_messageSettingsSubtitle =>
      'Notifications and message handling';

  @override
  String get settings_nodeSettings => 'Configurações do Nó';

  @override
  String get settings_nodeName => 'Nome do Nó';

  @override
  String get settings_nodeNameNotSet => 'Não definido';

  @override
  String get settings_nodeNameHint => 'Insira o nome do nó';

  @override
  String get settings_nodeNameUpdated => 'Nome atualizado';

  @override
  String settings_nodeNameInvalidChars(String chars) {
    return 'Name can\'t contain: $chars';
  }

  @override
  String get settings_syncQueuedMessages => 'Sync queued messages now';

  @override
  String get settings_syncQueuedMessagesSubtitle =>
      'Force-pull messages the radio is holding, diagnostic for #51 (radio reports a count but the app shows none). Logs the flow for diagnostics.';

  @override
  String get settings_syncQueuedMessagesRequested =>
      'Requested queued-message drain (force)';

  @override
  String get settings_radioSettings => 'Configurações de Rádio';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frequência, potência, fator de espalhamento';

  @override
  String get settings_radioSettingsUpdated =>
      'Configurações de rádio atualizadas';

  @override
  String get settings_location => 'Localização';

  @override
  String get settings_locationSubtitle => 'Coordenadas GPS';

  @override
  String get settings_locationUpdated => 'Localização atualizada';

  @override
  String get settings_locationBothRequired =>
      'Insira a latitude e a longitude.';

  @override
  String get settings_locationInvalid => 'Latitude ou longitude inválidos.';

  @override
  String get settings_locationGPSEnable => 'Ativar GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Habilita a atualização automática da localização via GPS.';

  @override
  String get settings_locationIntervalSec => 'Intervalo para GPS (Segundos)';

  @override
  String get settings_gpsStatusTitle => 'GPS status';

  @override
  String get settings_gpsStatusRefresh => 'Query GPS';

  @override
  String get settings_gpsStatusLiveFix => 'Live GPS fix';

  @override
  String get settings_gpsStatusNoFix => 'No fix: using stored/last position';

  @override
  String get settings_gpsStatusCoords => 'Coordinates';

  @override
  String get settings_gpsStatusSats => 'Satellites';

  @override
  String get settings_gpsStatusAltitude => 'Altitude';

  @override
  String get settings_gpsStatusTime => 'Fix time';

  @override
  String get settings_gpsStatusTapRefresh =>
      'Tap Query GPS to read the current GPS state';

  @override
  String get settings_gpsStatusNoResponse =>
      'No response: device may need the GPS-query firmware build';

  @override
  String get settings_locationIntervalInvalid =>
      'O intervalo deve ser de pelo menos 60 segundos e inferior a 86400 segundos.';

  @override
  String get settings_latitude => 'Latitude';

  @override
  String get settings_longitude => 'Longitude';

  @override
  String get settings_locationCategorySubtitle =>
      'GPS, coordinates, and reporting';

  @override
  String get settings_locationCoordinates => 'Coordinates';

  @override
  String get settings_locationNotSet => 'Not set';

  @override
  String get settings_locationReportInterval => 'Position reporting interval';

  @override
  String settings_locationEveryMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Every $minutes minutes',
      one: 'Every minute',
    );
    return '$_temp0';
  }

  @override
  String settings_locationEverySeconds(int seconds) {
    return 'Every $seconds seconds';
  }

  @override
  String get settings_gpsModeLabel => 'GPS';

  @override
  String get settings_gpsModeOff => 'Off';

  @override
  String get settings_gpsModeOn => 'On';

  @override
  String get settings_gpsModePowerSave => 'Power save';

  @override
  String get settings_gpsActivityOff => 'GPS is off';

  @override
  String get settings_gpsActivityOn => 'GPS is on';

  @override
  String get settings_gpsActivitySearching => 'Searching for a fix';

  @override
  String get settings_gpsActivitySleeping => 'Sleeping between fixes';

  @override
  String get settings_gpsActivityBackedOff => 'Backed off';

  @override
  String get settings_gpsOffDetail => 'Showing the last stored position';

  @override
  String settings_gpsNextTryMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Next try in $minutes min',
      one: 'Next try in 1 min',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsNextTrySeconds(int seconds) {
    return 'Next try in $seconds s';
  }

  @override
  String settings_gpsLastFixMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Last fix $minutes min ago',
      one: 'Last fix 1 min ago',
      zero: 'Last fix just now',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSatellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satellites',
      one: '1 satellite',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsQuery => 'Query';

  @override
  String get settings_gpsReading => 'Reading GPS settings…';

  @override
  String get settings_gpsSleepTitle => 'Sleep between fix attempts';

  @override
  String get settings_gpsSleepDefault => 'Firmware default, minimum 5 minutes';

  @override
  String get settings_gpsSleepFieldLabel => 'Seconds between attempts';

  @override
  String get settings_gpsSleepFieldHint =>
      '0 for the firmware default. The radio raises anything under 300 to 300.';

  @override
  String get settings_gpsSleepInvalid =>
      'Enter a whole number of seconds, 0 or more.';

  @override
  String get settings_buttonActions => 'Button actions';

  @override
  String get settings_buttonActionsSubtitle => 'Assign what the button does';

  @override
  String get settings_badgeScreen => 'Screen';

  @override
  String get settings_badgeScreenSubtitle => 'Text size, screen off, time zone';

  @override
  String get settings_indicators => 'Display and LED';

  @override
  String get settings_indicatorsSubtitle =>
      'Display mode, rotation, status LED';

  @override
  String get settings_badgeBattery => 'Battery';

  @override
  String settings_badgeBatterySubtitle(int mv) {
    return '100% at $mv mV';
  }

  @override
  String get settings_badgeBatteryReading => 'Reading from the radio';

  @override
  String get settings_buzzerTones => 'Buzzer and tones';

  @override
  String get settings_buzzerTonesSubtitle => 'When this radio beeps';

  @override
  String get settings_contactSettings => 'Configurações de Contato';

  @override
  String get settings_contactSettingsSubtitle =>
      'Configurações para como os contatos são adicionados';

  @override
  String get settings_privacyMode => 'Modo de Privacidade';

  @override
  String get settings_privacyModeSubtitle =>
      'Esconder nome/localização em anúncios';

  @override
  String get settings_privacyModeToggle =>
      'Ative o modo de privacidade para ocultar seu nome e localização em anúncios.';

  @override
  String get settings_privacyModeEnabled => 'Modo de privacidade ativado';

  @override
  String get settings_privacyModeDisabled => 'Modo de privacidade desativado';

  @override
  String get settings_privacy => 'Configurações de Privacidade';

  @override
  String get settings_privacySubtitle => 'Controle o que é compartilhado.';

  @override
  String get settings_privacySettingsDescription =>
      'Escolha quais informações o seu dispositivo compartilha com os outros.';

  @override
  String get settings_denyAll => 'Negar todos';

  @override
  String get settings_allowByContact => 'Permitir por bandeiras de contato';

  @override
  String get settings_allowAll => 'Permitir todos';

  @override
  String get settings_telemetryBaseMode => 'Modo Base de Telemetria';

  @override
  String get settings_telemetryLocationMode =>
      'Modo de Localização de Telemetria';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Modo de Ambiente de Telemetria';

  @override
  String get settings_advertLocation => 'Localização do Anúncio';

  @override
  String get settings_advertLocationSubtitle =>
      'Incluir localização no anúncio';

  @override
  String get settings_multiAck => 'Multi-ACKs';

  @override
  String get settings_telemetryModeUpdated => 'Modo de telemetria atualizado';

  @override
  String get settings_actions => 'Ações';

  @override
  String get settings_deleteAllPaths => 'Delete All Paths';

  @override
  String get settings_deleteAllPathsSubtitle =>
      'Clear all path data from contacts.';

  @override
  String get settings_sendAdvertisement => 'Enviar Publicidade';

  @override
  String get settings_sendAdvertisementSubtitle =>
      'Presença de transmissão agora';

  @override
  String get settings_advertisementSent => 'Anúncio enviado';

  @override
  String get settings_syncTime => 'Tempo de Sincronização';

  @override
  String get settings_syncTimeSubtitle =>
      'Definir o relógio do dispositivo para o horário do telefone';

  @override
  String get settings_timeSynchronized => 'Sincronizado com o tempo';

  @override
  String get settings_refreshContacts => 'Atualizar Contatos';

  @override
  String get settings_refreshContactsSubtitle =>
      'Recarregar a lista de contatos do dispositivo';

  @override
  String get settings_rebootDevice => 'Reiniciar Dispositivo';

  @override
  String get settings_rebootDeviceSubtitle =>
      'Reiniciar o dispositivo MeshCore';

  @override
  String get settings_rebootDeviceConfirm =>
      'Tem certeza de que deseja reiniciar o dispositivo? Você será desconectado.';

  @override
  String get settings_factoryReset => 'Factory Reset';

  @override
  String get settings_factoryResetSubtitle =>
      'Erase the radio and give it a new identity';

  @override
  String get settings_factoryResetConfirm =>
      'This erases everything on the radio: its identity, contacts, channels and settings. It can\'t be undone.';

  @override
  String get settings_factoryResetDeleteAppData =>
      'Also delete this radio\'s data stored in the app';

  @override
  String get settings_factoryResetNotConnected =>
      'Factory reset not sent: no radio is connected.';

  @override
  String get settings_deleteMessageHistory => 'Delete message history';

  @override
  String get settings_deleteMessageHistorySubtitle =>
      'Start fresh: remove this radio\'s channel and direct messages from the app';

  @override
  String get settings_deleteMessageHistoryConfirm =>
      'This deletes every channel message and direct message this app has stored for this radio. Contacts, channels and settings stay. It can\'t be undone.';

  @override
  String get settings_deleteMessageHistoryDone =>
      'Message history deleted for this radio.';

  @override
  String get settings_deleteMessageHistoryNotConnected =>
      'Message history not deleted: no radio is connected.';

  @override
  String get settings_deleteMessageHistoryFailed =>
      'Some or all of this radio\'s message history could not be deleted. The app log has the details.';

  @override
  String get chat_clearHistoryTitle => 'Clear message history?';

  @override
  String chat_clearChannelHistoryConfirm(String channel) {
    return 'Delete every message stored in $channel for this radio? It can\'t be undone.';
  }

  @override
  String chat_clearContactHistoryConfirm(String name) {
    return 'Delete every message stored with $name for this radio? It can\'t be undone.';
  }

  @override
  String get factoryResetSentTitle => 'Factory reset sent';

  @override
  String get factoryResetSentBody =>
      'The radio is erasing itself and will restart with a new identity.';

  @override
  String get factoryResetSentBleBody =>
      'The radio is erasing itself and will restart with a new identity. Its Bluetooth pairing is erased too: remove the old pairing for this radio in your phone or computer\'s Bluetooth settings, then reconnect.';

  @override
  String get factoryResetDeleteFailedTitle =>
      'Factory reset sent, app cleanup failed';

  @override
  String get factoryResetDeleteFailedBody =>
      'The reset was sent, but deleting this radio\'s data from the app failed.';

  @override
  String get settings_blePin => 'BLE pairing PIN';

  @override
  String get settings_blePinDefault => 'Firmware default';

  @override
  String get settings_blePinHelp =>
      '6 digits (100000-999999). New phones and PCs must enter it when pairing. Reset to default to return to the firmware\'s built-in behavior.';

  @override
  String get settings_blePinInvalid =>
      'Enter a 6-digit PIN between 100000 and 999999';

  @override
  String settings_blePinSaved(String pin) {
    return 'PIN set to $pin. Already-paired devices may need to forget the radio and pair again.';
  }

  @override
  String get settings_blePinResetDone =>
      'PIN reset to the firmware default. Already-paired devices may need to forget the radio and pair again.';

  @override
  String settings_blePinSendFailed(String error) {
    return 'The PIN was not changed: sending to the radio failed ($error)';
  }

  @override
  String get settings_blePinResetAction => 'Reset to default';

  @override
  String get settings_debug => 'Depurar';

  @override
  String get settings_experimental => 'Experimental';

  @override
  String get settings_experimentalSubtitle =>
      'Advanced and in-development features';

  @override
  String get settings_experimentalDescription =>
      'These features are experimental and may change or be removed at any time. They default to off.';

  @override
  String get settings_coreScopeObserverCount => 'CoreScope observer counts';

  @override
  String get settings_coreScopeObserverCountSubtitle =>
      'On outgoing channel messages, show how many CoreScope observers heard the packet, alongside radio-heard repeats. Needs internet.';

  @override
  String get settings_coreScopeObserverCountUnsupported =>
      'Requires a firmware build with packet-hash support (v22+).';

  @override
  String get settings_qccTitle => 'Queen City Con';

  @override
  String get settings_qccSubtitle =>
      'Adds the conference channels this radio doesn\'t have. Turning it off keeps them.';

  @override
  String settings_qccJoinedChannels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Joined $count channels',
      one: 'Joined 1 channel',
    );
    return '$_temp0';
  }

  @override
  String settings_qccJoined(int count) {
    return 'Joined $count';
  }

  @override
  String settings_qccAlreadyHere(int count) {
    return '$count already here';
  }

  @override
  String settings_qccDidntFit(int count) {
    return '$count didn\'t fit';
  }

  @override
  String get settings_qccAlreadyJoined => 'Already joined';

  @override
  String get settings_qccChannelsKept =>
      'Channels kept · leave them from Channels';

  @override
  String get settings_experimentalDisable => 'Disable experimental features';

  @override
  String get settings_experimentalDisableSubtitle =>
      'Turns off all experimental features and hides this section. Unlock again with 7 taps on the Build row.';

  @override
  String get settings_experimentalDisableSubtitleIos =>
      'Turns off all experimental features and hides this section. Show it again in App Settings.';

  @override
  String get appSettings_showExperimental => 'Show Experimental settings';

  @override
  String get appSettings_showExperimentalSubtitle =>
      'Features still being tested';

  @override
  String get settings_experimentalUnlocked => 'Experimental features unlocked';

  @override
  String get settings_experimentalAlreadyUnlocked =>
      'Experimental features are already unlocked';

  @override
  String settings_experimentalCountdown(int count) {
    return '$count more taps to unlock experimental features';
  }

  @override
  String get settings_companionDebugLog => 'Registro de depuração auxiliar';

  @override
  String get settings_companionDebugLogSubtitle =>
      'Comandos, respostas e dados brutos para protocolos BLE/TCP/USB';

  @override
  String get settings_appDebugLog => 'Log de Depuração do Aplicativo';

  @override
  String get settings_appDebugLogSubtitle =>
      'Mensagens de depuração do aplicativo';

  @override
  String get settings_about => 'Sobre';

  @override
  String settings_aboutVersion(String version) {
    return 'Offband MeshCore v$version';
  }

  @override
  String get settings_aboutLegalese => 'Projeto MeshCore de Código Aberto 2024';

  @override
  String get settings_aboutDescription =>
      'Um cliente Flutter de código aberto para dispositivos de rede mesh LoRa Core da MeshCore.';

  @override
  String get settings_aboutLicenses => 'View licenses';

  @override
  String get settings_aboutWebsite => 'Offband website';

  @override
  String get settings_aboutPlayStore => 'Google Play';

  @override
  String get settings_aboutDonate => 'Donate or sponsor';

  @override
  String get sponsorPrompt_title => 'Support Offband';

  @override
  String get sponsorPrompt_body =>
      'Offband MeshCore is free, open source, and built by an independent developer. If it\'s useful to you, sponsoring helps keep it maintained and improving. Thank you for using it.';

  @override
  String get sponsorPrompt_sponsor => 'Sponsor';

  @override
  String get sponsorPrompt_anytime =>
      'You can support Offband anytime from About in Settings, or at offband.org/donate.';

  @override
  String get sponsorPrompt_notNow => 'Not now';

  @override
  String get sponsorPrompt_never => 'Never Show Again';

  @override
  String get iosOnMac_title => 'iPad app on a Mac';

  @override
  String get iosOnMac_body =>
      'This is the iPhone and iPad version of Offband MeshCore. It\'s made for touch screens, so on a Mac some things may look or work differently.';

  @override
  String get settings_aboutLinkFailed => 'Could not open the link';

  @override
  String get settings_aboutOpenMeteoAttribution =>
      'Dados de elevação LOS: Open-Meteo (CC BY 4.0)';

  @override
  String get settings_aboutPresetsAttribution =>
      'Regional radio presets: MeshCore\'s suggested settings, maintained by Liam Cottle (api.meshcore.nz), with Offband additions.';

  @override
  String get settings_infoName => 'Nome';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Estado';

  @override
  String get settings_infoFirmware => 'Firmware';

  @override
  String get settings_infoModel => 'Model';

  @override
  String get settings_infoOffbandCaps => 'Offband capabilities';

  @override
  String get settings_infoBattery => 'Bateria';

  @override
  String get settings_infoPublicKey => 'Chave Pública';

  @override
  String get settings_infoBuild => 'Build';

  @override
  String get settings_infoDataScope => 'Data scope';

  @override
  String get settings_infoDataScopeSubtitle =>
      'Messages, contacts, and channels are stored per radio under this key';

  @override
  String get settings_publicKeyCopied => 'Public key copied';

  @override
  String get settings_infoContactsCount => 'Número de Contatos';

  @override
  String get settings_infoChannelCount => 'Número do Canal';

  @override
  String get settings_presets => 'Configurações pré-definidas';

  @override
  String get settings_presetSourceMeshCore => 'MeshCore';

  @override
  String get settings_presetSourceOffband => 'Offband';

  @override
  String get settings_presetsRefresh => 'Update presets';

  @override
  String get settings_presetsUpdating => 'Updating presets...';

  @override
  String get settings_presetsUpdateFailed =>
      'Couldn\'t update presets. Showing the saved list.';

  @override
  String settings_presetsUpdatedAt(String date) {
    return 'Presets updated $date';
  }

  @override
  String get settings_presetsBundled =>
      'Presets included with this version of the app';

  @override
  String get settings_frequency => 'Frequência (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 - 2500,0';

  @override
  String get settings_frequencyInvalid => 'Frequência inválida (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Largura de banda';

  @override
  String get settings_spreadingFactor => 'Fator de Dispersão';

  @override
  String get settings_codingRate => 'Taxa de Codificação';

  @override
  String get settings_txPower => 'TX Potência (dBm)';

  @override
  String get settings_txPowerHelper => '0 - 22';

  @override
  String get settings_txPowerInvalid => 'Potência de TX inválida (0-22 dBm)';

  @override
  String get settings_clientRepeat => 'Repetição sem rede';

  @override
  String get settings_clientRepeatSubtitle =>
      'Permita que este dispositivo repita pacotes de rede para outros dispositivos.';

  @override
  String get settings_femLna => 'Receive amplifier (FEM LNA)';

  @override
  String get settings_femLnaSubtitle =>
      'Boosts receive sensitivity. Leave on unless you are troubleshooting a strong nearby signal.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'A repetição fora da rede requer frequências de 433, 869 ou 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Erro: $message';
  }

  @override
  String get appSettings_title => 'Configurações do App';

  @override
  String get appSettings_appearance => 'Aparência';

  @override
  String get appSettings_theme => 'Tema';

  @override
  String get appSettings_themeSystem => 'Padrão do sistema';

  @override
  String get appSettings_themeLight => 'Luz';

  @override
  String get appSettings_themeDark => 'Escuro';

  @override
  String get appSettings_clock => 'Clock';

  @override
  String get appSettings_clockSystem => 'System default';

  @override
  String get appSettings_clock12h => '12-hour';

  @override
  String get appSettings_clock24h => '24-hour';

  @override
  String get appSettings_language => 'Idioma';

  @override
  String get appSettings_languageSystem => 'Padrão do sistema';

  @override
  String get appSettings_languageEn => 'Inglês';

  @override
  String get appSettings_languageFr => 'Francês';

  @override
  String get appSettings_languageEs => 'Espanhol';

  @override
  String get appSettings_languageDe => 'Alemão';

  @override
  String get appSettings_languagePl => 'Polonês';

  @override
  String get appSettings_languageSl => 'Esloveno';

  @override
  String get appSettings_languagePt => 'Português';

  @override
  String get appSettings_languageIt => 'Italiano';

  @override
  String get appSettings_languageZh => 'Chinês';

  @override
  String get appSettings_languageSv => 'Sueco';

  @override
  String get appSettings_languageNl => 'Holandês';

  @override
  String get appSettings_languageSk => 'Esloveno';

  @override
  String get appSettings_languageBg => 'Búlgaro';

  @override
  String get appSettings_languageRu => 'Russo';

  @override
  String get appSettings_languageUk => 'Ucraniano';

  @override
  String get appSettings_enableMessageTracing =>
      'Ativar rastreamento de mensagens';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Mostrar metadados detalhados de roteamento e tempo para as mensagens';

  @override
  String get appSettings_notifications => 'Notificações';

  @override
  String get appSettings_enableNotifications => 'Ativar Notificações';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Receber notificações para mensagens e anúncios';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Permissão de notificação negada';

  @override
  String get appSettings_notificationsEnabled => 'Notificações ativadas';

  @override
  String get appSettings_notificationsDisabled => 'Notificações desativadas';

  @override
  String get appSettings_messageNotifications => 'Notificações de Mensagem';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Mostrar notificação ao receber novas mensagens';

  @override
  String get appSettings_channelMessageNotifications =>
      'Notificações de Mensagens do Canal';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Mostrar notificação ao receber mensagens do canal';

  @override
  String get appSettings_advertisementNotifications => 'Novo nó descoberto';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Notificar quando novos repetidores ou contatos forem detectados';

  @override
  String get appSettings_messaging => 'Mensagens';

  @override
  String get appSettings_clearPathOnMaxRetry =>
      'Limpar Caminho em Tentativas Máximas';

  @override
  String get appSettings_clearPathOnMaxRetrySubtitle =>
      'Redefinir o caminho de contato após 5 tentativas de envio falhas';

  @override
  String get appSettings_pathsWillBeCleared =>
      'Os caminhos serão limpos após 5 tentativas falhas.';

  @override
  String get appSettings_pathsWillNotBeCleared =>
      'Os caminhos não serão limpos automaticamente.';

  @override
  String get appSettings_autoRouteRotation => 'Rotação de Rota Automática';

  @override
  String get appSettings_autoRouteRotationSubtitle =>
      'Alternar entre os melhores caminhos e o modo inundação';

  @override
  String get appSettings_autoRouteRotationEnabled =>
      'Rotação de roteamento automático habilitada';

  @override
  String get appSettings_autoRouteRotationDisabled =>
      'Rotação de roteamento automático desativada';

  @override
  String get appSettings_maxRouteWeight => 'Peso Máximo da Rota';

  @override
  String get appSettings_maxRouteWeightSubtitle =>
      'Peso máximo que um determinado percurso pode acumular com entregas bem-sucedidas.';

  @override
  String get appSettings_initialRouteWeight => 'Peso Inicial da Rota';

  @override
  String get appSettings_initialRouteWeightSubtitle =>
      'Peso inicial para novos caminhos descobertos';

  @override
  String get appSettings_routeWeightSuccessIncrement =>
      'Aumento do peso para indicar sucesso';

  @override
  String get appSettings_routeWeightSuccessIncrementSubtitle =>
      'Peso adicionado a um caminho após a entrega bem-sucedida.';

  @override
  String get appSettings_routeWeightFailureDecrement =>
      'Redução do peso da falha';

  @override
  String get appSettings_routeWeightFailureDecrementSubtitle =>
      'Peso removido de um caminho após uma tentativa de entrega malsucedida.';

  @override
  String get appSettings_maxMessageRetries =>
      'Número máximo de tentativas de envio de mensagens';

  @override
  String get appSettings_maxMessageRetriesSubtitle =>
      'Número de tentativas de reenvio antes de classificar uma mensagem como falha.';

  @override
  String path_routeWeight(String weight, String max) {
    return '$weight/$max';
  }

  @override
  String get appSettings_battery => 'Bateria';

  @override
  String get appSettings_batteryChemistry => 'Química da Bateria';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Definir por dispositivo ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Conecte-se a um dispositivo para escolher';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0-4,2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6-3,65V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0-4,2V)';

  @override
  String get appSettings_keepScreenAwake => 'Manter a tela ligada';

  @override
  String get appSettings_keepScreenAwakeSubtitle =>
      'Impede que a tela desligue enquanto o app está aberto. Consome mais bateria.';

  @override
  String get appSettings_mapDisplay => 'Exibição do Mapa';

  @override
  String get appSettings_showRepeaters => 'Mostrar Repetidores';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Exibir nós de repetidor no mapa';

  @override
  String get appSettings_showChatNodes => 'Mostrar Nós de Chat';

  @override
  String get appSettings_showChatNodesSubtitle => 'Exibir nós de chat no mapa';

  @override
  String get appSettings_showOtherNodes => 'Mostrar Outros Nós';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Exibir outros tipos de nó no mapa';

  @override
  String get appSettings_timeFilter => 'Filtro de Tempo';

  @override
  String get appSettings_timeFilterShowAll => 'Mostrar todos os nós';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Mostrar nós das últimas $hours horas';
  }

  @override
  String get appSettings_mapTimeFilter => 'Filtro de Tempo do Mapa';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Mostrar nós descobertos dentro de:';

  @override
  String get appSettings_allTime => 'Todos os tempos';

  @override
  String get appSettings_lastHour => 'Última hora';

  @override
  String get appSettings_last6Hours => 'Últimos 6 horas';

  @override
  String get appSettings_last24Hours => 'Últimas 24 horas';

  @override
  String get appSettings_lastWeek => 'Da última semana';

  @override
  String get appSettings_offlineMapCache => 'Cache de Mapa Offline';

  @override
  String get appSettings_unitsTitle => 'Unidades';

  @override
  String get appSettings_unitsMetric => 'Métrico (m/km)';

  @override
  String get appSettings_unitsImperial => 'Imperial (ft/mi)';

  @override
  String get appSettings_noAreaSelected => 'Nenhuma área selecionada';

  @override
  String appSettings_areaSelectedZoom(int minZoom, int maxZoom) {
    return 'Área selecionada (zoom $minZoom-$maxZoom)';
  }

  @override
  String get appSettings_debugCard => 'Depurar';

  @override
  String get appSettings_appDebugLogging =>
      'Rastreamento de Depuração do Aplicativo';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Registrar mensagens de depuração do aplicativo Log para solucionar problemas';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Log de depuração do aplicativo habilitado';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'O registro de depuração do aplicativo está desativado.';

  @override
  String get contacts_title => 'Contactos';

  @override
  String get contacts_noContacts => 'Ainda não existem contatos.';

  @override
  String get contacts_contactsWillAppear =>
      'Os contatos serão exibidos quando os dispositivos anunciarem.';

  @override
  String get contacts_unread => 'Não lido';

  @override
  String get contacts_searchContactsNoNumber => 'Pesquisar Contatos...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Pesquisar $number$str contatos...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Pesquisar $number$str Favoritos...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Pesquisar $number$str Usuários...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Pesquisar $number$str Repetidores...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Pesquisar $number$str servidores de sala...';
  }

  @override
  String contacts_searchSensors(int number, String str) {
    return 'Search $number$str Sensors...';
  }

  @override
  String get contacts_noUnreadContacts => 'Sem contatos não lidos.';

  @override
  String get contacts_noContactsFound =>
      'Não foram encontrados contatos ou grupos.';

  @override
  String get contacts_deleteContact => 'Excluir Contato';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Remover $contactName dos contatos?';
  }

  @override
  String get contacts_manageRepeater => 'Gerenciar Repetidor';

  @override
  String get contacts_manageSensor => 'Manage Sensor';

  @override
  String get contacts_manageRoom => 'Gerenciar Servidor de Sala';

  @override
  String get contacts_roomLogin => 'Login no Quarto';

  @override
  String get contacts_openChat => 'Abrir Chat';

  @override
  String get contacts_editGroup => 'Editar Grupo';

  @override
  String get contacts_deleteGroup => 'Excluir Grupo';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Remover $groupName?';
  }

  @override
  String get contacts_newGroup => 'Novo Grupo';

  @override
  String get contacts_groupName => 'Nome do grupo';

  @override
  String get contacts_groupNameRequired => 'O nome do grupo é obrigatório.';

  @override
  String get contacts_groupNameReserved => 'Este nome de grupo está reservado';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'O grupo \"$name\" já existe';
  }

  @override
  String get contacts_filterContacts => 'Filtrar contatos...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Não existem contatos que correspondam ao seu filtro';

  @override
  String get contacts_noMembers => 'Nenhum membro';

  @override
  String get contacts_lastSeenNow => 'Última vez que foi visto agora';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return 'Última vez que foi visto $minutes minutos atrás';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Última vez que foi visto há 1 hora.';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return 'Última vez visto $hours horas atrás';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Última vez que foi visto 1 dia atrás';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return 'Última vez visto $days dias atrás';
  }

  @override
  String get contact_info => 'Informações de Contato';

  @override
  String get contact_rename => 'Rename';

  @override
  String get contact_renameTitle => 'Custom name';

  @override
  String get contact_renameHint => 'Your name for this node';

  @override
  String get contact_renameExplain =>
      'Only you see this. The node keeps its own name, and adverts keep that up to date.';

  @override
  String get contact_renameClear => 'Clear';

  @override
  String contact_renameTooLong(int max) {
    return 'Keep it under $max characters';
  }

  @override
  String contact_nodeCallsItself(String name) {
    return 'Node name: $name';
  }

  @override
  String get contact_settings => 'Configurações de Contato';

  @override
  String get contact_telemetry => 'Telemetria';

  @override
  String get contact_lastSeen => 'Visto pela última vez';

  @override
  String get contact_clearChat => 'Limpar Chat';

  @override
  String get contact_teleBase => 'Base de Telemetria';

  @override
  String get contact_teleBaseSubtitle =>
      'Permitir compartilhamento do nível da bateria e telemetria básica';

  @override
  String get contact_teleLoc => 'Localização de Telemetria';

  @override
  String get contact_teleLocSubtitle =>
      'Permitir compartilhamento de dados de localização';

  @override
  String get contact_teleEnv => 'Ambiente de Telemetria';

  @override
  String get contact_teleEnvSubtitle =>
      'Permitir compartilhamento de dados do sensor de ambiente';

  @override
  String get contact_remoteCli => 'Remote CLI';

  @override
  String get contact_remoteCliSubtitle =>
      'Let this contact run CLI commands on your radio';

  @override
  String get contact_cliConsole => 'CLI console';

  @override
  String get channels_title => 'Canais';

  @override
  String get channels_noChannelsConfigured => 'Nenhuma canalização configurada';

  @override
  String get channels_addPublicChannel => 'Adicionar Canal Público';

  @override
  String get channels_searchChannels => 'Pesquisar canais...';

  @override
  String channels_unconfirmedSlots(String slots) {
    return 'The radio did not confirm channel slot(s) $slots. Those channels are unknown until a sync succeeds.';
  }

  @override
  String get channels_retrySync => 'Retry sync';

  @override
  String get channels_resync => 'Resync channels';

  @override
  String channels_erasedSlots(String slots) {
    return 'The radio has lost the channels in slot(s) $slots; it reported them as erased. Your channel list here has been kept and was not overwritten.';
  }

  @override
  String get channels_restoreToRadio => 'Restore to radio';

  @override
  String channels_restoreToRadioConfirm(int count, String names) {
    return 'Write $count channel(s) back to the radio: $names. Channels the radio still has are left as they are.';
  }

  @override
  String channels_restoreToRadioDone(int count) {
    return 'The radio confirmed all $count channel(s).';
  }

  @override
  String channels_restoreToRadioPartial(
    int confirmed,
    int total,
    String names,
  ) {
    return 'The radio confirmed $confirmed of $total channel(s). Not restored: $names.';
  }

  @override
  String get channels_restoreToRadioFailed =>
      'Could not restore the channel list: nothing cached to restore, or the radio is not connected.';

  @override
  String channels_slotIdentityChanged(String changes) {
    return 'Channel layout changed on the radio: $changes';
  }

  @override
  String get common_dismiss => 'Dismiss';

  @override
  String get channels_noChannelsFound => 'Nenhum canal encontrado';

  @override
  String channels_channelIndex(int index) {
    return 'Canal $index';
  }

  @override
  String get channels_public => 'Público';

  @override
  String channels_via(String path) {
    return 'via $path';
  }

  @override
  String get channels_private => 'Privado';

  @override
  String get channels_editChannel => 'Editar canal';

  @override
  String get channels_muteChannel => 'Silenciar canal';

  @override
  String get channels_unmuteChannel => 'Ativar canal';

  @override
  String get channels_notifications => 'Phone notifications';

  @override
  String get channels_notifyAll => 'All messages';

  @override
  String get channels_notifyMentionsOnly => 'Mentions only';

  @override
  String get channels_notifyOff => 'Off';

  @override
  String get channels_radioSound => 'Radio sound';

  @override
  String get channels_radioSoundUnset => 'Not set';

  @override
  String channels_radioSoundFollows(String scope) {
    return 'Follows the radio: $scope';
  }

  @override
  String get channels_radioSoundMutedByRadio =>
      'Silent: the radio is set to None';

  @override
  String get channels_radioSoundReading => 'Reading from the radio';

  @override
  String get channels_deleteChannel => 'Excluir canal';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Excluir \"$name\"? Não pode ser desfeito.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Falha ao excluir o canal \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Canal \"$name\" excluído';
  }

  @override
  String get channels_addChannel => 'Adicionar Canal';

  @override
  String get channels_channelIndexLabel => 'Índice do Canal';

  @override
  String get channels_channelName => 'Nome do Canal';

  @override
  String get channels_usePublicChannel => 'Usar Canal Público';

  @override
  String get channels_standardPublicPsk => 'PSK público padrão';

  @override
  String get channels_pskHex => 'PSK (Hex)';

  @override
  String get channels_generateRandomPsk => 'Gerar PSK aleatório';

  @override
  String get channels_enterChannelName => 'Por favor, insira um nome de canal';

  @override
  String get channels_pskMustBe32Hex =>
      'O PSK deve ter 32 caracteres hexadecimais.';

  @override
  String channels_channelAdded(String name) {
    return 'Canal \"$name\" adicionado';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Editar Canal $index';
  }

  @override
  String get channels_cyr2latCompression => 'Compressão Cyr2Lat';

  @override
  String get channels_cyr2latCompressionDscr =>
      'Substitui alguns caracteres cirílicos por caracteres latinos ao enviar.';

  @override
  String get channels_cyr2latSettingsHeading => 'Configuração do Cyr2Lat';

  @override
  String get channels_cyr2latSettingsSubheading => 'Lista de substituições';

  @override
  String get channels_cyr2latSettingsDscr =>
      'Editar a configuração JSON de substituição de caracteres';

  @override
  String get channels_cyr2latSettingsDialogHint => 'Mapa de substituições JSON';

  @override
  String channels_cyr2latSettingsDialogWrongJSON(Object error) {
    return 'JSON incorreto: $error';
  }

  @override
  String channels_channelUpdated(String name) {
    return 'Canal \"$name\" atualizado';
  }

  @override
  String get settings_cyr2latProfileAdd => 'Adicionar perfil Cyr2Lat';

  @override
  String get settings_cyr2latProfileName => 'Nome do perfil';

  @override
  String get settings_cyr2latProfileNameEmpty =>
      'O nome do perfil não pode estar vazio';

  @override
  String get settings_cyr2latProfileAdded => 'Perfil adicionado com sucesso';

  @override
  String get settings_cyr2latProfileUpdated => 'Perfil atualizado com sucesso';

  @override
  String get settings_cyr2latProfileEdit => 'Editar perfil Cyr2Lat';

  @override
  String get settings_cyr2latProfileDelete => 'Eliminar perfil Cyr2Lat';

  @override
  String get settings_cyr2latProfileDeleted => 'Perfil eliminado com sucesso';

  @override
  String settings_cyr2latProfileDeleteDscr(String name) {
    return 'Tem a certeza de que deseja eliminar o perfil \"$name\"?';
  }

  @override
  String get channels_publicChannelAdded => 'Canal público adicionado';

  @override
  String get channels_slotBusySyncing =>
      'The radio is still updating its channel list. Try again in a moment.';

  @override
  String channels_slotsAllFull(int count) {
    return 'All $count channel slots are in use. Delete a channel first.';
  }

  @override
  String get channels_publicAlreadyAdded =>
      'The Public channel is already on this radio.';

  @override
  String get channels_publicCannotBeRemoved =>
      'Public can\'t be removed from the radio. It always stays in slot 0.';

  @override
  String get channels_writeOccupied =>
      'The radio refused: another channel already uses that slot, and it was left unchanged. Try again now that the list has been re-read.';

  @override
  String get channels_writeRejected =>
      'The radio refused the change, so the channel is as it was.';

  @override
  String get channels_writeNoReply =>
      'The radio did not confirm the change, and re-reading its channels did not show it either. Resync, then check the list before trying again.';

  @override
  String get channels_writeClearedNotAdded =>
      'The old channel was removed, but the radio did not confirm the new one, so that slot is now empty. Add the channel again.';

  @override
  String get channels_writeHistoryNotMoved =>
      'The channel was changed, but its message history could not be moved to it. The app log has the details.';

  @override
  String get channels_keyChangeHistoryTitle => 'Keep message history?';

  @override
  String channels_keyChangeHistoryBody(String name) {
    return 'This gives \"$name\" a new key. Keep its message history under the new key, or delete it? Deleted history cannot be recovered.';
  }

  @override
  String get channels_keyChangeKeepHistory => 'Keep message history';

  @override
  String get channels_keyChangeDeleteHistory => 'Delete message history';

  @override
  String get channels_sortBy => 'Ordenar por';

  @override
  String get channels_sortManual => 'Manual';

  @override
  String get channels_sortAZ => 'De A a Z';

  @override
  String get channels_sortLatestMessages => 'Últimas mensagens';

  @override
  String get channels_sortUnread => 'Não lido';

  @override
  String get channels_createPrivateChannel => 'Criar um Canal Privado';

  @override
  String get channels_createPrivateChannelDesc =>
      'Protegido com uma chave secreta.';

  @override
  String get channels_joinPrivateChannel => 'Junte-se a um Canal Privado';

  @override
  String get channels_joinPrivateChannelDesc =>
      'Inserir uma chave secreta manualmente.';

  @override
  String get channels_joinPublicChannel => 'Junte-se ao Canal Público';

  @override
  String get channels_joinPublicChannelDesc =>
      'Qualquer pessoa pode entrar neste canal.';

  @override
  String get channels_joinHashtagChannel => 'Junte-se a um Canal com Hashtag';

  @override
  String get channels_joinHashtagChannelDesc =>
      'Qualquer pessoa pode participar de canais com hashtag.';

  @override
  String get channels_scanQrCode => 'Digitalizar um Código QR';

  @override
  String get channels_scanQrCodeComingSoon => 'Em breve';

  @override
  String get channels_enterHashtag => 'Insira hashtag';

  @override
  String get channels_hashtagHint => 'ex. #equipe';

  @override
  String get chat_noMessages => 'Ainda não existem mensagens.';

  @override
  String get chat_sendMessage => 'Enviar mensagem';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Enviar uma mensagem para $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Enviar uma mensagem para começar';

  @override
  String get chat_originalMessageNotFound => 'Mensagem original não encontrada';

  @override
  String chat_replyingTo(String name) {
    return 'Responder a $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Responder a $name';
  }

  @override
  String get chat_location => 'Localização';

  @override
  String get chat_typeMessage => 'Digite uma mensagem...';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Mensagem muito longa (máximo $maxBytes bytes).';
  }

  @override
  String get composerBudgetBlockedTitle =>
      'Can\'t send messages on this connection';

  @override
  String composerBudgetLimitedTitle(int maxBytes) {
    return 'Only $maxBytes characters will fit';
  }

  @override
  String get composerBudgetBluetoothCause =>
      'The Bluetooth link negotiated a very small packet size, which leaves no room for message text. Try reconnecting, or connect by USB or Wi-Fi instead.';

  @override
  String get composerBudgetGenericCause =>
      'The connection to the radio left no room for message text. Try reconnecting.';

  @override
  String get chat_messageCopied => 'Mensagem copiada';

  @override
  String get chat_messageDeleted => 'Mensagem excluída';

  @override
  String get chat_retryingMessage => 'Tentando novamente';

  @override
  String get chat_sendingAgain => 'Sending again';

  @override
  String get message_sendAgain => 'Send Again';

  @override
  String chat_retryCount(int current, int max) {
    return 'Tentar $current/$max';
  }

  @override
  String get chat_sendGif => 'Enviar GIF';

  @override
  String get chat_reply => 'Responder';

  @override
  String get chat_replyWithRoute => 'Reply with route';

  @override
  String get chat_replyWithLocation => 'Reply with location';

  @override
  String get chat_replyWithRouteAndLocation => 'Reply with route and location';

  @override
  String get chat_homeLocationNeeded =>
      'Set your home location to send this reply. You can change it later in App Settings.';

  @override
  String get chat_saveAndSend => 'Save and send';

  @override
  String get chat_replyTooLong =>
      'This reply is too long to send on this radio.';

  @override
  String get appSettings_locationReplies => 'Location replies';

  @override
  String get appSettings_homeLocation => 'Home location';

  @override
  String get appSettings_homeLocationNotSet => 'Not set';

  @override
  String get appSettings_homeLocationHint => 'A town, grid square or landmark';

  @override
  String get appSettings_homeLocationSubtitle =>
      'Sent by Reply with location in channels';

  @override
  String get chat_addReaction => 'Adicionar Reação';

  @override
  String get chat_me => 'Eu';

  @override
  String get emojiCategorySmileys => 'Emojis';

  @override
  String get emojiCategoryGestures => 'Gestos';

  @override
  String get emojiCategoryHearts => 'Corações';

  @override
  String get emojiCategoryObjects => 'Objetos';

  @override
  String get gifPicker_title => 'Escolher um GIF';

  @override
  String get gifPicker_searchHint => 'Pesquisar GIFs...';

  @override
  String get gifPicker_poweredBy => 'Desenvolvido por GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Nenhum GIF encontrado';

  @override
  String get gifPicker_failedLoad => 'Não foi possível carregar os GIFs';

  @override
  String get gifPicker_failedSearch => 'Falha na pesquisa de GIFs';

  @override
  String get gifPicker_noInternet => 'Sem conexão com a internet';

  @override
  String get debugLog_appTitle => 'Log de Depuração do Aplicativo';

  @override
  String get debugLog_bleTitle => 'Log de Depuração BLE';

  @override
  String get debugLog_copyLog => 'Copiar log';

  @override
  String get debugLog_clearLog => 'Limpar log';

  @override
  String get debugLog_shareLog => 'Share logs';

  @override
  String get debugLog_saveLog => 'Save logs';

  @override
  String get debugLog_downloadLog => 'Download logs';

  @override
  String get debugLog_shareSubject => 'Offband MeshCore logs';

  @override
  String get debugLog_logSaved => 'Log saved';

  @override
  String get debugLog_logUnavailable => 'No log available to export';

  @override
  String get debugLog_exportFailed =>
      'Couldn\'t share the log. Please try again.';

  @override
  String get debugLog_copied => 'Log de depuração copiado';

  @override
  String get debugLog_bleCopied => 'Log BLE copiado';

  @override
  String get debugLog_noEntries => 'Ainda não existem logs de depuração.';

  @override
  String get debugLog_enableInSettings =>
      'Ativar o log de depuração do aplicativo nas configurações';

  @override
  String get debugLog_frames => 'Estruturas';

  @override
  String get debugLog_rawLogRx => 'Log Raw-RX';

  @override
  String get debugLog_noBleActivity => 'Ainda não há atividade BLE.';

  @override
  String get sendLogs_title => 'Send logs to Offband';

  @override
  String get sendLogs_consent =>
      'This sends the app\'s logs to Offband so we can look into a problem. They include your messages and the radio traffic, with passwords and PINs removed. They are encrypted on this device, only Offband can read them, and they are deleted 30 days after we review them.';

  @override
  String get sendLogs_noteLabel => 'What happened? (optional)';

  @override
  String get sendLogs_nameLabel => 'Name or screen name (optional)';

  @override
  String get sendLogs_emailLabel => 'Email (optional)';

  @override
  String get sendLogs_emailInvalid =>
      'That doesn\'t look like an email address. Fix it or leave it empty.';

  @override
  String get sendLogs_contactNote =>
      'If you leave these empty, we can\'t reach you to give you an update. Anything you enter is encrypted with the logs and used only to follow up on this report.';

  @override
  String get sendLogs_preparing => 'Gathering the logs';

  @override
  String sendLogs_size(String size) {
    return '$size to send';
  }

  @override
  String get sendLogs_send => 'Send';

  @override
  String get sendLogs_sending => 'Sending';

  @override
  String get sendLogs_sentBody =>
      'Sent. If you report the problem, mention this code so we can find your logs.';

  @override
  String get sendLogs_copyCode => 'Copy code';

  @override
  String get sendLogs_codeCopied => 'Code copied';

  @override
  String get sendLogs_retry => 'Retry';

  @override
  String get sendLogs_failedNetwork =>
      'Couldn\'t reach Offband. Check the connection and try again.';

  @override
  String get sendLogs_failedTooLarge =>
      'The logs are too large to send. Clear the logs, make the problem happen again, then send.';

  @override
  String get sendLogs_failedRateLimited =>
      'Too many sends from this network. Wait a minute and try again.';

  @override
  String get sendLogs_failedRefused =>
      'Offband refused the upload. Update the app and try again.';

  @override
  String get sendLogs_failedServer =>
      'Offband couldn\'t store the logs right now. Try again later.';

  @override
  String get sendLogs_failedPrepare => 'Couldn\'t gather the logs.';

  @override
  String get sendLogs_noLogs => 'There are no logs to send yet.';

  @override
  String get failureOffer_crashed => 'Offband crashed last time.';

  @override
  String get failureOffer_anr => 'Offband stopped responding last time.';

  @override
  String get failureOffer_exited => 'Offband closed unexpectedly last time.';

  @override
  String get failureOffer_body =>
      'Send the logs to Offband so we can find out why?';

  @override
  String get failureOffer_notNow => 'Not now';

  @override
  String get failureOffer_dontAsk => 'Don\'t ask again';

  @override
  String failureOffer_autoSent(String code) {
    return 'Crash logs sent to Offband as $code';
  }

  @override
  String get failureOffer_settingSaveFailed =>
      'Couldn\'t save the setting. Please try again.';

  @override
  String get failureOffer_askSetting => 'Offer to send logs after a crash';

  @override
  String get failureOffer_autoSetting => 'Send crash logs automatically';

  @override
  String get failureOffer_autoSettingSubtitle =>
      'Off unless you turn it on. Logs are encrypted so only Offband can read them.';

  @override
  String debugFrame_length(int count) {
    return 'Comprimento do Quadro: $count bytes';
  }

  @override
  String debugFrame_command(String value) {
    return 'Comando: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Mensagem de Texto:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Destino PubKey: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Carimbo: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Bandeiras: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Tipo de Texto: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'Interface de Linha de Comando';

  @override
  String get debugFrame_textTypePlain => 'Simples';

  @override
  String debugFrame_text(String text) {
    return '- Texto: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Espaço Hexadecimal:';

  @override
  String get chat_pathManagement => 'Gerenciamento de Caminhos';

  @override
  String get chat_ShowAllPaths => 'Mostrar todos os caminhos';

  @override
  String get chat_routingMode => 'Modo de roteamento';

  @override
  String get chat_autoUseSavedPath => 'Auto (usar caminho salvo)';

  @override
  String get chat_forceFloodMode => 'Modo de Inundação Forçado';

  @override
  String get chat_recentAckPaths => 'Rotas de ACK Recentes (toque para usar):';

  @override
  String get chat_pathHistoryFull =>
      'O histórico está cheio. Remova entradas para adicionar novas.';

  @override
  String get chat_hopSingular => 'pule';

  @override
  String get chat_hopPlural => 'salta';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'saltos',
      one: 'salto',
    );
    return '$count $_temp0';
  }

  @override
  String channel_heardTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeats',
      one: '1 repeat',
    );
    return 'Heard $_temp0';
  }

  @override
  String channel_coreScopeTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count CoreScope observers',
      one: '1 CoreScope observer',
    );
    return 'Seen by $_temp0';
  }

  @override
  String get channel_coreScopeRefresh => 'Refresh CoreScope observers';

  @override
  String get channel_coreScopeRefreshFailed => 'CoreScope unreachable';

  @override
  String get channel_coreScopeNotFound => 'Not seen by CoreScope yet';

  @override
  String channel_coreScopeCounts(int observers, int observations) {
    String _temp0 = intl.Intl.pluralLogic(
      observers,
      locale: localeName,
      other: '$observers observers',
      one: '1 observer',
    );
    return '$_temp0 · $observations observations';
  }

  @override
  String get channel_senderNameUnknown => 'No node known by that name';

  @override
  String get channel_senderNameUnknownHint =>
      'Adding needs an advert from this node';

  @override
  String get channel_senderAlreadyContact => 'Already in contacts';

  @override
  String channel_senderMultipleMatches(int count) {
    return '$count nodes use this name';
  }

  @override
  String get channel_senderAddNotConnected =>
      'Not connected to a radio, so this sender can\'t be added yet';

  @override
  String get channels_pskDerivedFromName => 'Key derives from the channel name';

  @override
  String get channels_communityDerived =>
      'Derived from the community secret; manage it through the community';

  @override
  String get channels_copyPsk => 'Copy key';

  @override
  String get channels_pskCopied => 'Key copied';

  @override
  String get channels_hashtagMustKeepHash =>
      'A hashtag channel\'s name must start with a single #. Add a new channel to use a different type.';

  @override
  String get channels_channelChangedReopen =>
      'This channel changed on the radio while the dialog was open. Nothing was saved; reopen it and try again.';

  @override
  String get channel_slotUnconfirmedSendBlocked =>
      'Message not sent: the radio hasn\'t confirmed this channel slot yet. Retry the channel sync, then send again.';

  @override
  String channel_senderAddFailed(String error) {
    return 'Couldn\'t add this sender: $error';
  }

  @override
  String channel_senderCandidate(String keyPrefix, String type) {
    return '$keyPrefix · $type';
  }

  @override
  String get chat_successes => 'Sucessos';

  @override
  String get chat_score => 'Score';

  @override
  String get chat_removePath => 'Remover caminho';

  @override
  String get chat_noPathHistoryYet =>
      'Ainda não há histórico de caminhos.\nEnvie uma mensagem para descobrir caminhos.';

  @override
  String get chat_pathActions => 'Ações do Caminho:';

  @override
  String get chat_setCustomPath => 'Definir Caminho Personalizado';

  @override
  String get chat_setCustomPathSubtitle =>
      'Especifique manualmente o caminho de roteamento';

  @override
  String get chat_clearPath => 'Limpar Caminho';

  @override
  String get chat_clearPathSubtitle =>
      'Forçar a descoberta na próxima transmissão';

  @override
  String get chat_pathCleared =>
      'Caminho limpo. A próxima mensagem redescobrirá a rota.';

  @override
  String get chat_floodModeSubtitle =>
      'Use a chave de roteamento na barra de ferramentas';

  @override
  String get chat_floodModeEnabled =>
      'Modo de inundação ativado. Desative-o novamente através do ícone de roteamento na barra de ferramentas.';

  @override
  String get chat_fullPath => 'Caminho Completo';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Os detalhes do caminho ainda não estão disponíveis. Tente enviar uma mensagem para atualizar.';

  @override
  String chat_pathSetHops(int hopCount, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      hopCount,
      locale: localeName,
      other: 'hops',
      one: 'hop',
    );
    return 'Caminho definido: $hopCount $_temp0 - $status';
  }

  @override
  String get chat_pathSavedLocally =>
      'Salvo localmente. Conectar para sincronizar.';

  @override
  String get chat_pathDeviceConfirmed => 'Dispositivo confirmado.';

  @override
  String get chat_pathDeviceNotConfirmed => 'Dispositivo ainda não confirmado.';

  @override
  String get chat_type => 'Digite';

  @override
  String get chat_path => 'Caminho';

  @override
  String get chat_publicKey => 'Chave Pública';

  @override
  String get chat_floodForced => 'Inundação (forçada)';

  @override
  String get chat_directForced => 'Direto (forçado)';

  @override
  String chat_hopsForced(int count) {
    return '$count saltos (forçado)';
  }

  @override
  String get chat_floodAuto => 'Inundação (automática)';

  @override
  String get chat_direct => 'Salvar';

  @override
  String get chat_poiShared => 'Ponto de Interesse Compartilhado';

  @override
  String chat_unread(int count) {
    return 'Não lido: $count';
  }

  @override
  String get chat_markAsUnread => 'Marcar como não lido';

  @override
  String get chat_newMessages => 'Novas mensagens';

  @override
  String get chat_openLink => 'Abrir link?';

  @override
  String get chat_openLinkConfirmation =>
      'Deseja abrir este link no seu navegador?';

  @override
  String get chat_open => 'Abrir';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Não foi possível abrir o link: $url';
  }

  @override
  String get chat_invalidLink => 'Formato de link inválido';

  @override
  String get map_title => 'Mapa de Nós';

  @override
  String get map_lineOfSight => 'Linha de visão';

  @override
  String get map_losScreenTitle => 'Linha de visão';

  @override
  String get map_noNodesWithLocation =>
      'Não existem nós com dados de localização.';

  @override
  String get map_nodesNeedGps =>
      'Os nós precisam partilhar as suas coordenadas GPS\npara aparecerem no mapa';

  @override
  String map_nodesCount(int count) {
    return 'Nós: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Pinos: $count';
  }

  @override
  String get map_chat => 'Chat';

  @override
  String get map_repeater => 'Repetidor';

  @override
  String get map_room => 'Quarto';

  @override
  String get map_sensor => 'Sensor';

  @override
  String get map_pinDm => 'Gatilho (DM)';

  @override
  String get map_pinPrivate => 'Bloquear (Privado)';

  @override
  String get map_pinPublic => 'Pin (Público)';

  @override
  String get map_lastSeen => 'Última Visão';

  @override
  String get map_disconnectConfirm =>
      'Tem certeza de que deseja desconectar deste dispositivo?';

  @override
  String get map_from => 'De';

  @override
  String get map_source => 'Fonte';

  @override
  String get map_flags => 'Bandeiras';

  @override
  String get map_type => 'Type';

  @override
  String get map_path => 'Path';

  @override
  String get map_location => 'Location';

  @override
  String get map_estLocation => 'Est. Location';

  @override
  String get map_publicKey => 'Public Key';

  @override
  String get map_publicKeyPrefixHint => 'e.g. ab12';

  @override
  String get map_shareMarkerHere => 'Compartilhar marcador aqui';

  @override
  String get map_setAsMyLocation => 'Defina minha localização';

  @override
  String get map_pinLabel => 'Rótulo de marcador';

  @override
  String get map_label => 'Rótulo';

  @override
  String get map_pointOfInterest => 'Ponto de interesse';

  @override
  String get map_sendToContact => 'Enviar para o contato';

  @override
  String get map_sendToChannel => 'Enviar para o canal';

  @override
  String get map_noChannelsAvailable => 'Não existem canais disponíveis.';

  @override
  String get map_publicLocationShare => 'Compartilhar local público';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Você está prestes a compartilhar uma localização em $channelLabel. Este canal é público e qualquer pessoa com a PSK pode visualizá-lo.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Conecte-se a um dispositivo para compartilhar marcadores';

  @override
  String get map_filterNodes => 'Filtrar Nós';

  @override
  String get map_nodeTypes => 'Tipos de Nó';

  @override
  String get map_chatNodes => 'Nós de Chat';

  @override
  String get map_repeaters => 'Repetidores';

  @override
  String get map_otherNodes => 'Outros Nós';

  @override
  String get map_showOverlaps => 'Sobreposições da Chave Repeater';

  @override
  String get map_alwaysShowNames => 'Always show names';

  @override
  String get map_keyPrefix => 'Prefixo Chave';

  @override
  String get map_filterByKeyPrefix => 'Filtrar por prefixo-chave';

  @override
  String get map_publicKeyPrefix => 'Prefixo de chave pública';

  @override
  String get map_markers => 'Marcadores';

  @override
  String get map_showSharedMarkers => 'Mostrar marcadores compartilhados';

  @override
  String get map_showGuessedLocations =>
      'Mostrar as localizações dos nós estimados';

  @override
  String get map_showDiscoveryContacts => 'Mostrar Contatos de Descoberta';

  @override
  String get map_guessedLocation => 'Localização estimada';

  @override
  String get map_lastSeenTime => 'Último Tempo de Visualização';

  @override
  String get map_sharedPin => 'Pin compartilhado';

  @override
  String get map_sharedAt => 'Compartilhado';

  @override
  String get map_joinRoom => 'Junte-se à Sala';

  @override
  String get map_manageRepeater => 'Gerenciar Repetidor';

  @override
  String get map_tapToAdd => 'Toque nos nós para adicioná-los ao caminho.';

  @override
  String get map_runTrace => 'Executar Traçado de Caminho';

  @override
  String get map_runTraceWithReturnPath => 'Retornar ao mesmo caminho.';

  @override
  String get map_removeLast => 'Remover Último';

  @override
  String get map_pathTraceCancelled => 'Rastreamento de caminho cancelado.';

  @override
  String get mapCache_title => 'Cache de Mapa Offline';

  @override
  String get mapCache_selectAreaFirst =>
      'Selecione uma área para armazenar em cache primeiro';

  @override
  String get mapCache_noTilesToDownload =>
      'Não há tiles para baixar para esta área.';

  @override
  String get mapCache_downloadTilesTitle => 'Baixar tiles';

  @override
  String mapCache_downloadTilesPrompt(int count) {
    return 'Baixar $count tiles para uso offline?';
  }

  @override
  String get mapCache_downloadAction => 'Baixar';

  @override
  String mapCache_cachedTiles(int count) {
    return 'Armazenados $count azulejos';
  }

  @override
  String mapCache_cachedTilesWithFailed(int downloaded, int failed) {
    return 'Tiles em cache ($downloaded) ($failed falhou)';
  }

  @override
  String get mapCache_clearOfflineCacheTitle => 'Limpar cache offline';

  @override
  String get mapCache_clearOfflineCachePrompt =>
      'Remover todas as telhas de mapa em cache?';

  @override
  String get mapCache_offlineCacheCleared => 'Cache offline limpa';

  @override
  String get mapCache_noAreaSelected => 'Nenhuma área selecionada';

  @override
  String get mapCache_cacheArea => 'Área de Cache';

  @override
  String get mapCache_useCurrentView => 'Usar a Visualização Atual';

  @override
  String get mapCache_zoomRange => 'Intervalo de Zoom';

  @override
  String mapCache_estimatedTiles(int count) {
    return 'Estimados azulejos: $count';
  }

  @override
  String mapCache_downloadedTiles(int completed, int total) {
    return 'Baixado $completed / $total';
  }

  @override
  String get mapCache_downloadTilesButton => 'Baixar Tiles';

  @override
  String get mapCache_clearCacheButton => 'Limpar Cache';

  @override
  String mapCache_failedDownloads(int count) {
    return 'Downloads falhas: $count';
  }

  @override
  String mapCache_boundsLabel(
    String north,
    String south,
    String east,
    String west,
  ) {
    return 'N $north, S $south, E $east, W $west';
  }

  @override
  String get time_justNow => 'Agora';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes minutos atrás';
  }

  @override
  String time_hoursAgo(int hours) {
    return '${hours}h atrás';
  }

  @override
  String time_daysAgo(int days) {
    return '$days dias atrás';
  }

  @override
  String get time_hour => 'hora';

  @override
  String get time_hours => 'horas';

  @override
  String get time_day => 'dia';

  @override
  String get time_days => 'dias';

  @override
  String get time_week => 'semana';

  @override
  String get time_weeks => 'semanas';

  @override
  String get time_month => 'mês';

  @override
  String get time_months => 'meses';

  @override
  String get time_minutes => 'minutos';

  @override
  String get time_allTime => 'Todos os tempos';

  @override
  String get dialog_disconnect => 'Desconectar';

  @override
  String get dialog_disconnectConfirm =>
      'Tem certeza de que deseja desconectar deste dispositivo?';

  @override
  String get login_repeaterLogin => 'Login ao Repetidor';

  @override
  String get login_roomLogin => 'Login de Sala';

  @override
  String get login_password => 'Senha';

  @override
  String get login_enterPassword => 'Insira a senha';

  @override
  String get login_savePassword => 'Salvar senha';

  @override
  String get login_savePasswordSubtitle =>
      'A senha será armazenada com segurança neste dispositivo.';

  @override
  String get login_repeaterDescription =>
      'Insira a senha do repetidor para acessar as configurações e o status.';

  @override
  String get login_roomDescription =>
      'Insira a senha da sala para acessar as configurações e o status.';

  @override
  String get login_routing => 'Rotas';

  @override
  String get login_routingMode => 'Modo de roteamento';

  @override
  String get login_autoUseSavedPath => 'Auto (usar caminho salvo)';

  @override
  String get login_forceFloodMode => 'Modo de Inundação Forçado';

  @override
  String get login_managePaths => 'Gerenciar Caminhos';

  @override
  String get login_login => 'Entrar';

  @override
  String login_attempt(int current, int max) {
    return 'Tentar $current/$max';
  }

  @override
  String login_failed(String error) {
    return 'Login falhou: $error';
  }

  @override
  String get login_failedMessage =>
      'Falha no login. A senha está incorreta ou o repetidor está inacessível.';

  @override
  String get common_reload => 'Recarregar';

  @override
  String get common_clear => 'Limpar';

  @override
  String path_currentPath(String path) {
    return 'Caminho atual: $path';
  }

  @override
  String path_usingHopsPath(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hops',
      one: 'hop',
    );
    return 'Usando $count $_temp0 caminho';
  }

  @override
  String get path_enterCustomPath => 'Insira Caminho Personalizado';

  @override
  String get path_currentPathLabel => 'Caminho atual';

  @override
  String get path_suggestedRoute => 'Suggested route (shortest heard)';

  @override
  String get path_searchRepeaters => 'Search repeaters';

  @override
  String get path_hexPrefixInstructions =>
      'Insira os prefixos hexadecimais de 2 caracteres para cada salto, separados por vírgulas.';

  @override
  String get path_hexPrefixExample =>
      'A1,F2,3C (cada nó usa o primeiro byte de sua chave pública)';

  @override
  String get path_labelHexPrefixes => 'Prefixo Hexadecimal';

  @override
  String get path_helperMaxHops =>
      'Máximo de 64 saltos. Cada prefixo tem 2 caracteres hexadecimais (1 byte)';

  @override
  String get path_selectFromContacts => 'Ou selecione de contatos:';

  @override
  String get path_noRepeatersFound =>
      'Não foram encontrados repetidores ou servidores de sala.';

  @override
  String get path_customPathsRequire =>
      'Caminhos personalizados exigem saltos intermediários que podem transmitir mensagens.';

  @override
  String path_invalidHexPrefixes(String prefixes) {
    return 'Prefixos hexadecimais inválidos: $prefixes';
  }

  @override
  String get path_tooLong =>
      'Caminho muito longo. Máximo de 64 saltos permitidos.';

  @override
  String get path_setPath => 'Definir Caminho';

  @override
  String get repeater_management => 'Gerenciamento de Repetidor';

  @override
  String get room_management => 'Gerenciamento de Servidor de Sala';

  @override
  String get repeater_guest => 'Informações sobre repetidores';

  @override
  String get room_guest => 'Informações do Servidor';

  @override
  String get repeater_managementTools => 'Ferramentas de Gerenciamento';

  @override
  String get repeater_guestTools => 'Ferramentas para hóspedes';

  @override
  String get repeater_status => 'Estado';

  @override
  String get repeater_statusSubtitle =>
      'Visualizar status do repetidor, estatísticas e vizinhos.';

  @override
  String get repeater_telemetry => 'Telemetria';

  @override
  String get repeater_telemetrySubtitle =>
      'Visualizar telemetria de sensores e estatísticas do sistema';

  @override
  String get repeater_cli => 'Interface de Linha de Comando';

  @override
  String get repeater_cliSubtitle => 'Enviar comandos ao repetidor';

  @override
  String get repeater_neighbors => 'Vizinhos';

  @override
  String get repeater_neighborsSubtitle => 'Visualizar vizinhos de salto zero.';

  @override
  String get repeater_settings => 'Configurações';

  @override
  String get repeater_settingsSubtitle => 'Configurar parâmetros do repetidor';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Sincronização do relógio após o login';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Enviar automaticamente a sincronização do \"relógio\" após um login bem-sucedido.';

  @override
  String get repeater_statusTitle => 'Status do Repetidor';

  @override
  String get repeater_routingMode => 'Modo de roteamento';

  @override
  String get repeater_autoUseSavedPath => 'Auto (usar caminho salvo)';

  @override
  String get repeater_forceFloodMode => 'Modo de Inundação Forçado';

  @override
  String get repeater_pathManagement => 'Gerenciamento de caminhos';

  @override
  String get repeater_refresh => 'Atualizar';

  @override
  String get repeater_statusRequestTimeout => 'Solicitação de status expirou.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Erro ao carregar o status: $error';
  }

  @override
  String get repeater_systemInformation => 'Informações do Sistema';

  @override
  String get repeater_battery => 'Bateria';

  @override
  String get repeater_clockAtLogin => 'Relógio (no login)';

  @override
  String get repeater_uptime => 'Disponibilidade';

  @override
  String get repeater_queueLength => 'Comprimento da Fila';

  @override
  String get repeater_debugFlags => 'Marcar Flags de Depuração';

  @override
  String get repeater_radioStatistics => 'Estatísticas de Rádio';

  @override
  String get repeater_lastRssi => 'Último RSSI';

  @override
  String get repeater_lastSnr => 'Último SNR';

  @override
  String get repeater_noiseFloor => 'Nível de Ruído';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_chanUtil => 'Utilização do canal';

  @override
  String get repeater_packetStatistics => 'Estatísticas de Pacote';

  @override
  String get repeater_sent => 'Enviado';

  @override
  String get repeater_received => 'Recebido';

  @override
  String get repeater_duplicates => 'Duplicatas';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days dias ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Total: $total, Inundação: $flood, Direto: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Total: $total, Inundação: $flood, Direto: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Inundação: $flood, Direto: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Total: $total';
  }

  @override
  String get repeater_settingsTitle => 'Configurações do Repetidor';

  @override
  String get repeater_basicSettings => 'Configurações Básicas';

  @override
  String get repeater_repeaterName => 'Nome do Repetidor';

  @override
  String get repeater_repeaterNameHelper => 'Exibir nome para este repetidor';

  @override
  String get repeater_adminPassword => 'Senha de Administrador';

  @override
  String get repeater_adminPasswordHelper => 'Acesso completo de senha';

  @override
  String get repeater_guestPassword => 'Senha de convidado';

  @override
  String get repeater_guestPasswordHelper =>
      'Acesso com senha de leitura somente';

  @override
  String get repeater_radioSettings => 'Configurações de Rádio';

  @override
  String get repeater_frequencyMhz => 'Frequência (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'Energia da TX';

  @override
  String get repeater_txPowerHelper => '1-30 dBm';

  @override
  String get repeater_bandwidth => 'Largura de banda';

  @override
  String get repeater_spreadingFactor => 'Fator de Dispersão';

  @override
  String get repeater_codingRate => 'Taxa de Codificação';

  @override
  String get repeater_tempRadio => 'Apply temporarily';

  @override
  String get repeater_tempRadioSubtitle =>
      'Uses tempradio: the node switches now and goes back to its saved radio settings after the duration. Nothing is saved on the node.';

  @override
  String get repeater_tempRadioMinutes => 'Duration (minutes)';

  @override
  String get repeater_tempRadioPathHashNote =>
      'This preset\'s path hash size isn\'t applied with a temporary change: the node can\'t revert it on its own. It stays pending for a normal save.';

  @override
  String repeater_tempRadioMinutesInvalid(int max) {
    return '1 to $max minutes';
  }

  @override
  String get repeater_locationSettings => 'Configurações de Localização';

  @override
  String get repeater_latitude => 'Latitude';

  @override
  String get repeater_latitudeHelper => 'Graus decimais (por exemplo, 37,7749)';

  @override
  String get repeater_longitude => 'Longitude';

  @override
  String get repeater_longitudeHelper =>
      'Graus decimais (por exemplo, -122,4194)';

  @override
  String get repeater_features => 'Recursos';

  @override
  String get repeater_packetForwarding => 'Encaminhamento de Pacotes';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Habilitar o repetidor para encaminhar pacotes';

  @override
  String get repeater_guestAccess => 'Acesso de Convidado';

  @override
  String get repeater_guestAccessSubtitle =>
      'Permitir acesso de convidado somente leitura';

  @override
  String get repeater_privacyMode => 'Modo de Privacidade';

  @override
  String get repeater_privacyModeSubtitle =>
      'Esconder nome/localização em anúncios';

  @override
  String get repeater_advertisementSettings => 'Configurações de Anúncios';

  @override
  String get repeater_localAdvertInterval => 'Intervalo de Anúncio Local';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minutos';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Intervalo de Anúncio de Inundação';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours horas';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Intervalo de Anúncio Criptografado';

  @override
  String get repeater_dangerZone => 'Zona de Perigo';

  @override
  String get repeater_rebootRepeater => 'Reiniciar Repetidor';

  @override
  String get repeater_rebootRepeaterSubtitle =>
      'Reiniciar o dispositivo repetidor';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Tem certeza de que deseja reiniciar este repetidor?';

  @override
  String get repeater_regenerateIdentityKey => 'Gerar Chave de Identidade';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Gerar nova chave pública/privada';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Isso gerará uma nova identidade para o repetidor. Continuar?';

  @override
  String get repeater_eraseFileSystem => 'Excluir Sistema de Arquivos';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formatar o sistema de arquivos do repetidor';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'AVISO: Isso apagará todos os dados no repetidor. Isso não pode ser desfeito!';

  @override
  String get repeater_eraseSerialOnly =>
      'Apagar está disponível apenas via console serial.';

  @override
  String repeater_commandSent(String command) {
    return 'Comando enviado: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Erro ao enviar comando: $error';
  }

  @override
  String get repeater_confirm => 'Confirmar';

  @override
  String get repeater_settingsSaved => 'Configurações salvas com sucesso';

  @override
  String get repeater_rxGain => 'Aumento do ganho do RX';

  @override
  String get repeater_rxGainHelper =>
      'Maior sensibilidade, maior consumo de corrente (apenas para SX1262/SX1268)';

  @override
  String get repeater_refreshRxGain => 'Reforçar o ganho do RX';

  @override
  String get repeater_multiAcks => 'Múltiplas respostas de confirmação';

  @override
  String get repeater_multiAcksSubtitle =>
      'Reconheça mensagens através de múltiplos caminhos para uma melhor entrega.';

  @override
  String get repeater_refreshMultiAcks => 'Reiniciar múltiplas confirmações';

  @override
  String get repeater_networkHealth => 'Saúde da rede';

  @override
  String get repeater_loopDetect => 'Detecção de loops';

  @override
  String get repeater_loopDetectHelper =>
      'Envie pacotes que pareçam ser loops de roteamento.';

  @override
  String get repeater_loopDetectOff => 'Desligado';

  @override
  String get repeater_loopDetectMinimal => 'Mínimo';

  @override
  String get repeater_loopDetectModerate => 'Moderado';

  @override
  String get repeater_loopDetectStrict => 'Rígido';

  @override
  String get repeater_dutyCycle => 'Ciclo de operação';

  @override
  String get repeater_dutyCycleHelper =>
      'Porcentagem máxima de tempo de transmissão';

  @override
  String repeater_dutyCyclePercent(int percent) {
    return '$percent%';
  }

  @override
  String get repeater_ownerInfo => 'Informações sobre o operador';

  @override
  String get repeater_ownerInfoHelper =>
      'Metadados públicos para este repetidor';

  @override
  String get repeater_refreshOwnerInfo => 'Atualizar informações do operador';

  @override
  String get repeater_floodMax =>
      'Número máximo de saltos em caso de inundação';

  @override
  String get repeater_floodMaxHelper =>
      'Número máximo de saltos que um pacote de inundação pode percorrer (0-64)';

  @override
  String get repeater_advancedSettings => 'Avançado';

  @override
  String get repeater_advancedSettingsSubtitle =>
      'Controles de ajuste para operadores experientes';

  @override
  String get repeater_pathHashMode => 'Modo de hash de caminho';

  @override
  String get repeater_pathHashModeHelper =>
      'Bytes utilizados para codificar o ID deste repetidor nas tags de caminho/detecção de loop. 0=1 byte (256 IDs, até 64 saltos), 1=2 bytes (65.000 IDs, até 32 saltos), 2=3 bytes (16 milhões de IDs, até 21 saltos). As versões 1.13 e anteriores do firmware não suportam caminhos multi-byte — apenas funcionam uma vez após a ativação da rede (a partir da versão 1.14+).';

  @override
  String get repeater_txDelay => 'Atraso na entrega em Flood, TX';

  @override
  String get repeater_txDelayHelper =>
      'Ajuste de espaçamento para tráfego de inundações, como um multiplicador do tempo de transmissão (0-2, padrão 0,5). Quanto maior, menos colisões, mas uma entrega mais lenta.';

  @override
  String get repeater_directTxDelay => 'Atraso direto no sinal TX';

  @override
  String get repeater_directTxDelayHelper =>
      'Intervalo de retransmissão para tráfego direto (não em enxame), como um multiplicador do tempo de transmissão do pacote (0-2, padrão 0,3).';

  @override
  String get repeater_intThresh => 'Limite de interferência';

  @override
  String get repeater_intThreshHelper =>
      'O limite é definido para o nível de ruído do rádio, de modo que ele rejeite interferências acima desse nível. 0 desativa – aumente apenas se você observar erros de RX em uma faixa de frequência com ruído.';

  @override
  String get repeater_agcResetInterval => 'Intervalo de reinicialização do AGC';

  @override
  String get repeater_agcResetIntervalHelper =>
      'Com que frequência redefinir o controle automático de ganho do rádio para recuperar de um estado em que o ganho está travado. Segundos, reduzidos a um múltiplo de 4. 0 desativa as redefinições periódicas.';

  @override
  String get repeater_actionsTitle => 'Ações';

  @override
  String get repeater_sendAdvert => 'Envie anúncio sobre inundações';

  @override
  String get repeater_sendAdvertSubtitle =>
      'Transmita um anúncio sobre inundações pela rede.';

  @override
  String get repeater_sendAdvertZeroHop => 'Enviar anúncio sem intermediários';

  @override
  String get repeater_sendAdvertZeroHopSubtitle =>
      'Transmita um anúncio de um único salto (sem repetição).';

  @override
  String get repeater_clockSync => 'Sincronize o relógio agora';

  @override
  String get repeater_clockSyncSubtitle =>
      'Envie a hora do seu telefone para o repetidor.';

  @override
  String repeater_actionSucceeded(String action) {
    return '$action succeeded';
  }

  @override
  String repeater_actionFailed(String action, String error) {
    return '$action failed: $error';
  }

  @override
  String get repeater_settingsSavedRebootNeeded =>
      'Configurações salvas — reinicie o repetidor para aplicar as alterações.';

  @override
  String repeater_settingsPartialFailure(String failures) {
    return 'Algumas configurações falharam: $failures';
  }

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Erro ao salvar as configurações: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Atualizar Configurações Básicas';

  @override
  String get repeater_refreshRadioSettings =>
      'Atualizar Configurações de Rádio';

  @override
  String get repeater_refreshTxPower => 'Atualizar TX de energia';

  @override
  String get repeater_refreshPacketForwarding =>
      'Atualizar Roteamento de Pacotes';

  @override
  String get repeater_refreshGuestAccess => 'Atualizar Acesso de Convidados';

  @override
  String get repeater_refreshPrivacyMode => 'Atualizar Modo Privacidade';

  @override
  String repeater_refreshed(String label) {
    return '$label atualizado';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Erro ao atualizar $label';
  }

  @override
  String get repeater_cliTitle => 'Repetidor CLI';

  @override
  String get repeater_debugNextCommand => 'Depurar Próximo Comando';

  @override
  String get repeater_commandHelp => 'Ajuda';

  @override
  String get repeater_clearHistory => 'Limpar Histórico';

  @override
  String get repeater_noCommandsSent => 'Ainda não foram enviadas comandos.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Digite um comando abaixo ou use comandos rápidos';

  @override
  String get repeater_enterCommandHint => 'Insira o comando...';

  @override
  String get repeater_previousCommand => 'Comando anterior';

  @override
  String get repeater_nextCommand => 'Próxima ação';

  @override
  String get repeater_enterCommandFirst => 'Insira um comando primeiro';

  @override
  String get repeater_cliCommandFrameTitle => 'Frame de Comando CLI';

  @override
  String repeater_cliCommandError(String error) {
    return 'Erro: $error';
  }

  @override
  String repeater_cliCommandTimeout(String seconds) {
    return 'Command timed out after $seconds seconds';
  }

  @override
  String get repeater_cliQuickGetName => 'Obter Nome';

  @override
  String get repeater_cliQuickGetRadio => 'Obter Rádio';

  @override
  String get repeater_cliQuickGetTx => 'Obter TX';

  @override
  String get repeater_cliQuickNeighbors => 'Vizinhos';

  @override
  String get repeater_cliQuickVersion => 'Versão';

  @override
  String get repeater_cliQuickAdvertise => 'Anunciar';

  @override
  String get repeater_cliQuickClock => 'Relógio';

  @override
  String get repeater_cliQuickClockSync => 'Sincronização do Relógio';

  @override
  String get repeater_cliQuickDiscovery => 'Descobrir Vizinhos';

  @override
  String get repeater_cliHelpAdvert => 'Envia um pacote de anúncios';

  @override
  String get repeater_cliHelpReboot =>
      'Reinicia o dispositivo. (note, você pode obter \'Timeout\' que é normal)';

  @override
  String get repeater_cliHelpClock =>
      'Exibe a hora atual de cada dispositivo, de acordo com o relógio do dispositivo.';

  @override
  String get repeater_cliHelpPassword =>
      'Define uma nova senha de administrador para o dispositivo.';

  @override
  String get repeater_cliHelpVersion =>
      'Mostra a versão do dispositivo e a data de construção do firmware.';

  @override
  String get repeater_cliHelpClearStats =>
      'Reseta vários contadores de estatísticas para zero.';

  @override
  String get repeater_cliHelpSetAf => 'Define o fator de tempo de ar.';

  @override
  String get repeater_cliHelpSetTx =>
      'Define a potência de transmissão LoRa em dBm (redefinir para aplicar).';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Habilita ou desabilita o papel do repetidor para este nó.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Servidor de sala) Se \'ligado\', então o login com senha em branco será permitido, mas não poderá Postar na sala. (apenas ler).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Define o número máximo de saltos de pacotes de inundação de entrada (se for >= máximo, o pacote não é encaminhado)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Define o Limite de Interferência (em dB). O valor padrão é 14. Defina como 0 para desativar a detecção de interferência de canal.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Define o intervalo para resetar o Controlador de Ganho Automático. Defina como 0 para desativar.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Habilita ou desabilita a funcionalidade de \"double ACKs\".';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Define o intervalo do timer em minutos para enviar um pacote de anúncio local (sem salto). Defina como 0 para desativar.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Define o intervalo do timer em horas para enviar um pacote de anúncio em massa. Defina como 0 para desativar.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Define/atualiza a senha do convidado. (para repetidores, os logins de convidados podem enviar a solicitação \"Obter Estatísticas\")';

  @override
  String get repeater_cliHelpSetName => 'Define o nome do anúncio.';

  @override
  String get repeater_cliHelpSetLat =>
      'Define a latitude do mapa de anúncios. (graus decimais)';

  @override
  String get repeater_cliHelpSetLon =>
      'Define a longitude do mapa de anúncios. (graus decimais)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Define completamente novos parâmetros de rádio e salva nas preferências. Requer um comando \"reboot\" para aplicar.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Configurações (experimental) base (deve ser > 1 para efeito) para aplicar um pequeno atraso aos pacotes recebidos, com base na força do sinal/pontuação. Defina como 0 para desativar.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Define um fator multiplicado com o tempo-em-ar para um pacote de modo de inundação e com um sistema de slot aleatório, para atrasar seu encaminhamento. (para diminuir a probabilidade de colisões)';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Igual a txdelay, mas para aplicar um atraso aleatório à encaminhamento de pacotes em modo direto.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Ativar/Desativar ponte.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Definir atraso antes de retransmitir pacotes.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Escolha se a ponte retransmitirá pacotes recebidos ou pacotes transmitidos.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Definir a taxa de baud para as pontes rs232.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Definir segredo de ponte para pontes espnow.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Define um fator personalizado para ajustar a voltagem de bateria relatada (apenas suportado em placas selecionadas).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Define parâmetros de rádio temporários para o número especificado de minutos, revertendo para os parâmetros de rádio originais posteriormente. (não salva nas preferências).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Modifica o ACL. Remove a entrada correspondente (pelo prefixo de pubkey) se \"permissions\" for zero. Adiciona uma nova entrada se o pubkey-hex for de comprimento total e não estiver atualmente no ACL. Atualiza a entrada por correspondência de prefixo de pubkey. Os bits de permissão variam conforme o papel do firmware, mas os 2 bits inferiores são: 0 (Guest), 1 (Read only), 2 (Read write), 3 (Admin)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Obtém tipo de ponte nenhum, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Inicia o registro de pacotes no sistema de arquivos.';

  @override
  String get repeater_cliHelpLogStop =>
      'Para interromper o registro de pacotes no sistema de arquivos.';

  @override
  String get repeater_cliHelpLogErase =>
      'Apaga os logs do pacote do sistema de arquivos.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Mostra uma lista de outros nós de repetição ouvidos através de anúncios zero-hop. Cada linha é id-prefixo-hexadecimal:timestamp:snr-vezes-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Remove a primeira entrada correspondente (por prefixo de chave pública (hexadecimal)) da lista de vizinhos.';

  @override
  String get repeater_cliHelpRegion =>
      '(série apenas) Lista todas as regiões definidas e as permissões de inundação atuais.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'NOTA: isto é uma invocação multi-comando especial. Cada comando subsequente é um nome de região (indentado com espaços para indicar a hierarquia pai, com um espaço mínimo). Terminado enviando uma linha em branco/comando.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Procura região com o prefixo de nome dado (ou \"\\\" para o âmbito global). Responde com \"-> nome-região (nome-pai) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Adiciona ou atualiza uma definição de região com o nome fornecido.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Remove uma definição de região com o nome fornecido. (deve corresponder exatamente e não ter regiões filhas)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Define a permissão de \'F\'luido para a região especificada. (\'\' para o escopo global/legado)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Remove a permissão de \"F\"luido para a região especificada. (NOTA: neste momento NÃO é aconselhável usar isso no escopo global/legado!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Responde com a região \'home\' atual. (Observação aplicada em nenhum lugar ainda, reservado para o futuro)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Define a região \'casa\'.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Persiste a lista/mapa de regiões para o armazenamento.';

  @override
  String get repeater_cliHelpGps =>
      'Mostra o status do GPS. Quando o GPS estiver desligado, responde apenas com \"off\", se estiver ligado, responde com \"on\", status, fix, contagem de satélites.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Alterna o estado de energia do GPS.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Sincroniza o tempo do nó com o relógio GPS.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Define a posição do nó para coordenadas GPS e salvar preferências.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Define a configuração de anúncio da localização do nó:\n- nenhum: não incluir a localização nos anúncios\n- compartilhar: compartilhar a localização GPS (do SensorManager)\n- preferências: anunciar a localização armazenada nas preferências';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Define a configuração do anúncio de localização.';

  @override
  String get repeater_commandsListTitle => 'Lista de Comandos';

  @override
  String get repeater_commandsListNote =>
      'NOTA: para os diversos comandos \"set...\", também existe um comando \"get...\".';

  @override
  String get repeater_general => 'Geral';

  @override
  String get repeater_settingsCategory => 'Configurações';

  @override
  String get repeater_bridge => 'Ponte';

  @override
  String get repeater_logging => 'Registrar';

  @override
  String get repeater_neighborsRepeaterOnly => 'Vizinhos (apenas repetidor)';

  @override
  String get repeater_regionManagementRepeaterOnly =>
      'Gerenciamento de Região (Apenas Repetidor)';

  @override
  String get repeater_regionNote =>
      'Os comandos de região foram introduzidos para gerenciar definições e permissões de região.';

  @override
  String get repeater_gpsManagement => 'Gerenciamento GPS';

  @override
  String get repeater_gpsNote =>
      'O comando GPS foi introduzido para gerenciar tópicos relacionados à localização.';

  @override
  String get repeater_getCategory => 'Obter valores';

  @override
  String get repeater_powerMgmt => 'Gerenciamento de energia';

  @override
  String get repeater_sensors => 'Sensores';

  @override
  String get repeater_cliHelpPowerOff =>
      'Desliga o dispositivo. (não se espera resposta)';

  @override
  String get repeater_cliHelpClkReboot =>
      'Redefine o relógio para uma data conhecida e reinicia o dispositivo.';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Envia um anúncio sem \"salto\" (apenas para vizinhos próximos).';

  @override
  String get repeater_cliHelpStartOta =>
      'Inicia uma atualização de firmware via rádio em placas compatíveis.';

  @override
  String get repeater_cliHelpTime =>
      'Define o relógio do dispositivo para os segundos da época Unix especificados. O relógio não pode retroceder.';

  @override
  String get repeater_cliHelpBoard =>
      'Indica o fabricante da placa / identificador de hardware.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Envia uma solicitação de descoberta de nós para os vizinhos próximos. (Apenas para repetidores)';

  @override
  String get repeater_cliHelpPowersaving =>
      'Indica se o modo de economia de energia está ativado ou desativado.';

  @override
  String get repeater_cliHelpPowersavingOnOff =>
      'Habilita ou desabilita o modo de economia de energia (quando disponível).';

  @override
  String get repeater_cliHelpErase =>
      '(Apenas para dispositivos) Formata o sistema de arquivos do dispositivo. Apaga todas as configurações e contatos.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Define o ciclo de transmissão máximo permitido como uma porcentagem (1-100). Ajusta internamente o fator de tempo de transmissão.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      '(Apenas para uso em série) Substitui a chave privada de identificação do dispositivo. É necessário reiniciar o dispositivo para aplicar a alteração. Gera uma nova chave pública.';

  @override
  String get repeater_cliHelpSetRadioRxGain =>
      '(Apenas para SX126x) Alterna o ganho amplificado do receptor (RX) para melhorar a sensibilidade em condições de corrente mais elevada.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Define a string com as informações de contato do proprietário, que será incluída nos anúncios. Utilize \'|\' para indicar novas linhas.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Define o modo de hash de caminho. 0 = modo legado, 1 = modo padrão, 2 = modo rigoroso. Afeta a forma como os caminhos de roteamento são correspondidos.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Define o nível de sensibilidade para a detecção de loops de roteamento: desligado, mínimo, moderado ou estrito.';

  @override
  String get repeater_cliHelpSetFreq =>
      '(Apenas para rádio) Define rapidamente a frequência. É necessário reiniciar o dispositivo. Recomenda-se usar a opção \"configurar rádio\" para definir todos os parâmetros do rádio.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      '(Apenas para a ponte ESPNow) Define o canal Wi-Fi (1-14) utilizado pela ponte.';

  @override
  String get repeater_cliHelpGetName => 'Mostra o nome do nó configurado.';

  @override
  String get repeater_cliHelpGetRole =>
      'Mostra o papel do firmware (Repetidor, Servidor de Sala, etc.).';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Exibe a chave pública do dispositivo.';

  @override
  String get repeater_cliHelpGetPrvKey =>
      '(Apenas para uso em série) Exibe a chave privada do dispositivo. Trate-a como uma informação confidencial.';

  @override
  String get repeater_cliHelpGetRepeat =>
      'Indica se a função de encaminhamento de pacotes (função de repetidor) está ativada ou desativada.';

  @override
  String get repeater_cliHelpGetTx => 'Mostra a potência atual em dBm.';

  @override
  String get repeater_cliHelpGetFreq =>
      'Mostra a frequência de rádio configurada em MHz.';

  @override
  String get repeater_cliHelpGetRadio =>
      'Exibe todos os parâmetros de rádio: frequência, largura de banda, fator de espalhamento, taxa de codificação.';

  @override
  String get repeater_cliHelpGetRadioRxGain =>
      '(Apenas para SX126x) Mostra o estado do ganho amplificado do RX.';

  @override
  String get repeater_cliHelpGetAf =>
      'Mostra o fator de tempo de transmissão atual.';

  @override
  String get repeater_cliHelpGetDutyCycle =>
      'Mostra o ciclo de trabalho atual permitido em porcentagem.';

  @override
  String get repeater_cliHelpGetIntThresh =>
      'Mostra o limite de interferência do canal em dB.';

  @override
  String get repeater_cliHelpGetAgcResetInterval =>
      'Mostra o intervalo de reinicialização do AGC em segundos.';

  @override
  String get repeater_cliHelpGetMultiAcks =>
      'Indica se o modo de confirmação dupla está ativado (1) ou desativado (0).';

  @override
  String get repeater_cliHelpGetAllowReadOnly =>
      'Indica se o acesso somente de leitura para os convidados está habilitado.';

  @override
  String get repeater_cliHelpGetAdvertInterval =>
      'Indica o intervalo de publicidade local em minutos.';

  @override
  String get repeater_cliHelpGetFloodAdvertInterval =>
      'Mostra o intervalo de tempo da publicidade relacionada às inundações, em horas.';

  @override
  String get repeater_cliHelpGetGuestPassword =>
      'Mostra a senha de convidado configurada.';

  @override
  String get repeater_cliHelpGetLat => 'Mostra a latitude configurada.';

  @override
  String get repeater_cliHelpGetLon => 'Mostra a longitude configurada.';

  @override
  String get repeater_cliHelpGetRxDelay =>
      'Mostra o valor base do atraso de resposta.';

  @override
  String get repeater_cliHelpGetTxDelay =>
      'Mostra o fator de atraso em modo de inundação.';

  @override
  String get repeater_cliHelpGetDirectTxDelay =>
      'Mostra o fator de atraso direto.';

  @override
  String get repeater_cliHelpGetFloodMax =>
      'Mostra o número máximo de saltos devido às inundações.';

  @override
  String get repeater_cliHelpGetOwnerInfo =>
      'Exibe a string de informações de contato do proprietário.';

  @override
  String get repeater_cliHelpGetPathHashMode =>
      'Mostra o modo de hash de caminho (0/1/2).';

  @override
  String get repeater_cliHelpGetLoopDetect =>
      'Demonstra a sensibilidade na detecção de loops.';

  @override
  String get repeater_cliHelpGetAcl =>
      '(Apenas para séries) Lista as entradas de controle de acesso em um repetidor.';

  @override
  String get repeater_cliHelpGetBridgeEnabled =>
      'Indica se a ponte está habilitada.';

  @override
  String get repeater_cliHelpGetBridgeDelay =>
      'Mostra o atraso da ponte em milissegundos.';

  @override
  String get repeater_cliHelpGetBridgeSource =>
      'Indica se a ponte está enviando ou recebendo pacotes RX ou TX.';

  @override
  String get repeater_cliHelpGetBridgeBaud =>
      '(Apenas para ponte RS232) Exibe a taxa de baud da ponte.';

  @override
  String get repeater_cliHelpGetBridgeChannel =>
      '(Apenas para a ponte ESPNow) Exibe o canal WiFi da ponte.';

  @override
  String get repeater_cliHelpGetBridgeSecret =>
      '(Apenas para a ponte ESPNow) Exibe o segredo compartilhado pela ponte.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      '(Apenas para NRF52) Exibe a versão do bootloader.';

  @override
  String get repeater_cliHelpGetAdcMultiplier =>
      'Mostra o multiplicador do ADC (escalonamento da tensão da bateria).';

  @override
  String get repeater_cliHelpGetPwrMgtSupport =>
      'Indica se o sistema possui suporte para gerenciamento de energia.';

  @override
  String get repeater_cliHelpGetPwrMgtSource =>
      'Indica a fonte de energia atual: externa ou bateria.';

  @override
  String get repeater_cliHelpGetPwrMgtBootReason =>
      'Mostra as razões mais recentes para a reinicialização e desligamento.';

  @override
  String get repeater_cliHelpGetPwrMgtBootMv =>
      'Mostra a tensão da bateria no momento da inicialização, em milivolts (mV).';

  @override
  String get repeater_cliHelpSensorGet =>
      'Lê uma configuração de sensor personalizada através de uma chave.';

  @override
  String get repeater_cliHelpSensorSet =>
      'Cria uma configuração personalizada para um sensor.';

  @override
  String get repeater_cliHelpSensorList =>
      'Lista todas as configurações de sensores personalizadas, organizadas em páginas a partir de um índice de início opcional.';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Mostra o escopo de região padrão atual.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Define o escopo regional padrão. Use \"<null>\" para limpar.';

  @override
  String get repeater_cliHelpRegionListAllowed =>
      'Lista as regiões que permitem o tráfego em áreas de risco de inundações.';

  @override
  String get repeater_cliHelpRegionListDenied =>
      'Lista as regiões que restringem o tráfego em áreas de risco de inundações.';

  @override
  String get repeater_cliHelpStatsPackets =>
      '(Apenas para séries) Apresenta estatísticas em nível de pacotes.';

  @override
  String get repeater_cliHelpStatsRadio =>
      '(Apenas para transmissões em série) Exibe estatísticas de rádio.';

  @override
  String get repeater_cliHelpStatsCore =>
      '(Apenas para dispositivos em série) Exibe estatísticas básicas do firmware.';

  @override
  String get telemetry_receivedData => 'Dados de Telemetria Recebidos';

  @override
  String get telemetry_requestTimeout =>
      'Solicitação de telemetria expirou o tempo.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Erro ao carregar a telemetria: $error';
  }

  @override
  String get telemetry_noData => 'Não estão disponíveis dados de telemetria.';

  @override
  String telemetry_channelTitle(int channel) {
    return 'Canal $channel';
  }

  @override
  String get telemetry_batteryLabel => 'Bateria';

  @override
  String get telemetry_voltageLabel => 'Tensão';

  @override
  String get telemetry_mcuTemperatureLabel => 'Temperatura do MCU';

  @override
  String get telemetry_temperatureLabel => 'Temperatura';

  @override
  String get telemetry_currentLabel => 'Atual';

  @override
  String telemetry_batteryValue(int percent, String volts) {
    return '$percent% / ${volts}V';
  }

  @override
  String telemetry_voltageValue(String volts) {
    return '${volts}V';
  }

  @override
  String telemetry_currentValue(String amps) {
    return '${amps}A';
  }

  @override
  String telemetry_temperatureValue(String celsius, String fahrenheit) {
    return '$celsius°C / $fahrenheit°F';
  }

  @override
  String get telemetry_digitalInputLabel => 'Entrada digital';

  @override
  String get telemetry_digitalOutputLabel => 'Saída digital';

  @override
  String get telemetry_analogInputLabel => 'Entrada analógica';

  @override
  String get telemetry_analogOutputLabel => 'Saída analógica';

  @override
  String get telemetry_genericLabel => 'Sensor genérico';

  @override
  String get telemetry_luminosityLabel => 'Luminosidade';

  @override
  String get telemetry_presenceLabel => 'Presença';

  @override
  String get telemetry_humidityLabel => 'Humidade';

  @override
  String get telemetry_accelerometerLabel => 'Acelerómetro';

  @override
  String get telemetry_pressureLabel => 'Pressão';

  @override
  String get telemetry_altitudeLabel => 'Altitude';

  @override
  String get telemetry_frequencyLabel => 'Frequência';

  @override
  String get telemetry_percentageLabel => 'Percentagem';

  @override
  String get telemetry_concentrationLabel => 'Concentração';

  @override
  String get telemetry_powerLabel => 'Potência';

  @override
  String get telemetry_distanceLabel => 'Distância';

  @override
  String get telemetry_energyLabel => 'Energia';

  @override
  String get telemetry_directionLabel => 'Direção';

  @override
  String get telemetry_timeLabel => 'Hora';

  @override
  String get telemetry_gyrometerLabel => 'Girómetro';

  @override
  String get telemetry_colourLabel => 'Cor';

  @override
  String get telemetry_gpsLabel => 'GPS';

  @override
  String get telemetry_switchLabel => 'Interruptor';

  @override
  String get telemetry_polylineLabel => 'Polilinha';

  @override
  String telemetry_altitudeValue(String meters) {
    return '$meters m';
  }

  @override
  String telemetry_frequencyValue(String hertz) {
    return '$hertz Hz';
  }

  @override
  String telemetry_pressureValue(String hpa) {
    return '$hpa hPa';
  }

  @override
  String telemetry_luminosityValue(String lux) {
    return '$lux lx';
  }

  @override
  String telemetry_powerValue(String watts) {
    return '$watts W';
  }

  @override
  String telemetry_distanceValue(String meters) {
    return '$meters m';
  }

  @override
  String telemetry_energyValue(String kilowattHours) {
    return '$kilowattHours kWh';
  }

  @override
  String telemetry_directionValue(String degrees) {
    return '$degrees°';
  }

  @override
  String telemetry_concentrationValue(String ppm) {
    return '$ppm ppm';
  }

  @override
  String telemetry_percentageValue(String percent) {
    return '$percent%';
  }

  @override
  String telemetry_analogValue(String value) {
    return '$value';
  }

  @override
  String get telemetry_autoFetchQuantity => 'Número de solicitações';

  @override
  String get telemetry_error => 'Não foi possível obter os dados';

  @override
  String get neighbors_receivedData => 'Dados dos Vizinhos Recebidos';

  @override
  String get neighbors_requestTimedOut =>
      'Vizinhos solicitam tempo limite esgotado.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Erro ao carregar vizinhos: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Repetidores Vizinhos';

  @override
  String get neighbors_noData => 'Não estão disponíveis dados de vizinhos.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return '$pubkey Desconhecido';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Ouvido: $time atrás';
  }

  @override
  String get channelPath_title => 'Rótulo de Caminho de Pacote';

  @override
  String get channelPath_viewMap => 'Ver mapa';

  @override
  String get channelPath_otherObservedPaths => 'Outros Caminhos Observados';

  @override
  String get channelPath_repeaterHops => 'Saltos do Repetidor';

  @override
  String get channelPath_noHopDetails =>
      'Os detalhes do pacote não estão disponíveis.';

  @override
  String get channelPath_messageDetails => 'Detalhes da Mensagem';

  @override
  String get channelPath_senderLabel => 'Remetente';

  @override
  String get channelPath_timeLabel => 'Tempo';

  @override
  String get channelPath_repeatsLabel => 'Repete';

  @override
  String channelPath_pathLabel(int index) {
    return 'Caminho $index';
  }

  @override
  String get channelPath_observedLabel => 'Observado';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Rastreamento observado $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Não há dados de localização.';

  @override
  String channelPath_locationWithAge(String location, String age) {
    return '$location • $age';
  }

  @override
  String channelPath_timeWithDate(int day, int month, String time) {
    return '$day/$month $time';
  }

  @override
  String channelPath_timeOnly(String time) {
    return '$time';
  }

  @override
  String get channelPath_unknownPath => 'Desconhecido';

  @override
  String get channelPath_floodPath => 'Inundação';

  @override
  String get channelPath_directPath => 'Salvar';

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 de $total saltos';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed de $total saltos';
  }

  @override
  String get channelPath_mapTitle => 'Mapa de Caminhos';

  @override
  String get channelPath_noRepeaterLocations =>
      'Não estão disponíveis localizações de repetidores para este caminho.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Caminho $index (Primário)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Caminho';

  @override
  String get channelPath_routeDirect => 'direct (routed)';

  @override
  String channelPath_routeFlood(int hops) {
    return 'flood, $hops hops';
  }

  @override
  String get channelPath_snrLabel => 'SNR';

  @override
  String channelPath_snrValue(String db) {
    return '$db dB';
  }

  @override
  String get channelPath_rssiLabel => 'RSSI';

  @override
  String channelPath_rssiValue(int dbm) {
    return '$dbm dBm';
  }

  @override
  String get channelPath_observedPathHeader => 'Rastreamento Observado';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Não estão disponíveis detalhes de voo para este pacote.';

  @override
  String get channelPath_unknownRepeater => 'Repetidor Desconhecido';

  @override
  String get community_title => 'Comunidade';

  @override
  String get community_create => 'Criar Comunidade';

  @override
  String get community_createDesc =>
      'Crie uma nova comunidade e compartilhe via código QR.';

  @override
  String get community_join => 'Junte-se';

  @override
  String get community_joinTitle => 'Junte-se à Comunidade';

  @override
  String community_joinConfirmation(String name) {
    return 'Você gostaria de se juntar à comunidade \"$name\"?';
  }

  @override
  String get community_scanQr => 'Digitalizar a QR Code da Comunidade';

  @override
  String get community_scanInstructions =>
      'Aponte a câmera para um código QR da comunidade';

  @override
  String get community_showQr => 'Mostrar Código QR';

  @override
  String get community_publicChannel => 'Comunidade Pública';

  @override
  String get community_hashtagChannel => 'Hashtag da Comunidade';

  @override
  String get community_name => 'Nome da Comunidade';

  @override
  String get community_enterName => 'Insira o nome da comunidade';

  @override
  String community_created(String name) {
    return 'Comunidade \"$name\" criada';
  }

  @override
  String community_joined(String name) {
    return 'Juntou-se à comunidade \"$name\"';
  }

  @override
  String get community_qrTitle => 'Partilhar Comunidade';

  @override
  String community_qrInstructions(String name) {
    return 'Escanear este código QR para juntar-se a $name';
  }

  @override
  String get channels_shareQr => 'Share QR Code';

  @override
  String get channels_shareQrTitle => 'Share Channel';

  @override
  String channels_shareQrInstructions(String name) {
    return 'Scan to add \"$name\".';
  }

  @override
  String get channels_scanQr => 'Scan QR Code';

  @override
  String get channels_scanQrDesc => 'Add a community or channel from a QR code';

  @override
  String get channels_scanQrInstructions => 'Point at a MeshCore QR code';

  @override
  String get channels_invalidQr => 'Invalid QR code';

  @override
  String channels_qrAddConfirm(String name) {
    return 'Add channel \"$name\"?';
  }

  @override
  String channels_qrAdded(String name) {
    return 'Added \"$name\".';
  }

  @override
  String channels_qrExists(String name) {
    return '\"$name\" is already added.';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Os canais de hashtag da comunidade só podem ser acessados por membros da comunidade';

  @override
  String get community_invalidQrCode => 'Código QR da comunidade inválido';

  @override
  String get community_alreadyMember => 'Já é Membro';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Você já é membro de \"$name\".';
  }

  @override
  String get community_addPublicChannel =>
      'Adicionar Canal Público da Comunidade';

  @override
  String get community_addPublicChannelHint =>
      'Adicionar automaticamente o canal público para esta comunidade';

  @override
  String get community_noCommunities =>
      'Ainda não foram adicionadas comunidades.';

  @override
  String get community_scanOrCreate =>
      'Escaneie um código QR ou crie uma comunidade para começar.';

  @override
  String get community_manageCommunities => 'Gerenciar Comunidades';

  @override
  String get community_delete => 'Deixar Comunidade';

  @override
  String community_deleteConfirm(String name) {
    return 'Sair de \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Isso também excluirá $count canal/canais e suas mensagens.';
  }

  @override
  String community_deleted(String name) {
    return 'Saiu da comunidade \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Regenerar Senha Segura';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Regenerar a chave secreta para \"$name\"? Todos os membros precisarão escanear o novo código QR para continuar a comunicação.';
  }

  @override
  String get community_regenerate => 'Regenerar';

  @override
  String community_secretRegenerated(String name) {
    return 'Senha secreta regenerada para \"$name\"';
  }

  @override
  String get community_updateSecret => 'Atualizar Segredo';

  @override
  String community_secretUpdated(String name) {
    return 'Segredo atualizado para \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Scanar o novo código QR para atualizar o segredo para \"$name\"\n\n\n+++++';
  }

  @override
  String get community_addHashtagChannel => 'Adicionar Hashtag da Comunidade';

  @override
  String get community_addHashtagChannelDesc =>
      'Adicionar um canal de hashtag para esta comunidade';

  @override
  String get community_selectCommunity => 'Selecione Comunidade';

  @override
  String get community_regularHashtag => 'Hashtag Regular';

  @override
  String get community_regularHashtagDesc =>
      'Hashtag público (qualquer pessoa pode participar)';

  @override
  String get community_communityHashtag => 'Hashtag da Comunidade';

  @override
  String get community_communityHashtagDesc =>
      'Apenas para membros da comunidade';

  @override
  String community_forCommunity(String name) {
    return 'Para $name';
  }

  @override
  String get listFilter_tooltip => 'Filtrar e ordenar';

  @override
  String get listFilter_sortBy => 'Ordenar por';

  @override
  String get listFilter_latestMessages => 'Últimas mensagens';

  @override
  String get listFilter_heardRecently => 'Ouvido recentemente';

  @override
  String get listFilter_az => 'De A a Z';

  @override
  String get listFilter_filters => 'Filtros';

  @override
  String get listFilter_all => 'Tudo';

  @override
  String get listFilter_favorites => 'Favoritos';

  @override
  String get listFilter_addToFavorites => 'Adicionar aos favoritos';

  @override
  String get listFilter_removeFromFavorites => 'Remover da lista de favoritos';

  @override
  String get listFilter_users => 'Usuários';

  @override
  String get listFilter_repeaters => 'Repetidores';

  @override
  String get listFilter_roomServers => 'Servidores de sala';

  @override
  String get listFilter_sensors => 'Sensors';

  @override
  String get listFilter_unreadOnly => 'Apenas não lido';

  @override
  String get listFilter_newGroup => 'Novo grupo';

  @override
  String get pathTrace_you => 'Você';

  @override
  String get pathTrace_failed => 'Falha no rastreamento de caminho.';

  @override
  String get pathTrace_notAvailable => 'Traçado de caminho não disponível.';

  @override
  String get pathTrace_refreshTooltip => 'Atualizar Path Trace.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Um ou mais dos lúpulos estão sem localização!';

  @override
  String get pathTrace_clearTooltip => 'Limpar caminho';

  @override
  String get losSelectStartEnd => 'Selecione nós iniciais e finais para LOS.';

  @override
  String losRunFailed(String error) {
    return 'Falha na verificação da linha de visão: $error';
  }

  @override
  String get losClearAllPoints => 'Limpe todos os pontos';

  @override
  String get losRunToViewElevationProfile =>
      'Execute o LOS para visualizar o perfil de elevação';

  @override
  String get losMenuTitle => 'Menu LOS';

  @override
  String get losMenuSubtitle =>
      'Toque nos nós ou mantenha pressionado o mapa para obter pontos personalizados';

  @override
  String get losShowDisplayNodes => 'Mostrar nós de exibição';

  @override
  String get losCustomPoints => 'Pontos personalizados';

  @override
  String losCustomPointLabel(int index) {
    return '$index personalizado';
  }

  @override
  String get losPointA => 'Ponto A';

  @override
  String get losPointB => 'Ponto B';

  @override
  String losAntennaA(String value, String unit) {
    return 'Antena A: $value $unit';
  }

  @override
  String losAntennaB(String value, String unit) {
    return 'Antena B: $value $unit';
  }

  @override
  String get losRun => 'Executar LOS';

  @override
  String get losNoElevationData => 'Sem dados de elevação';

  @override
  String losProfileClear(
    String distance,
    String distanceUnit,
    String clearance,
    String heightUnit,
  ) {
    return '$distance $distanceUnit, limpar LOS, liberação mínima $clearance $heightUnit';
  }

  @override
  String losProfileBlocked(
    String distance,
    String distanceUnit,
    String obstruction,
    String heightUnit,
  ) {
    return '$distance $distanceUnit, bloqueado por $obstruction $heightUnit';
  }

  @override
  String get losStatusChecking => 'LOS: verificando...';

  @override
  String get losStatusNoData => 'LOS: sem dados';

  @override
  String losStatusSummary(int clear, int total, int blocked, int unknown) {
    return 'LOS: $clear/$total limpo, $blocked bloqueado, $unknown desconhecido';
  }

  @override
  String get losErrorElevationUnavailable =>
      'Dados de elevação indisponíveis para uma ou mais amostras.';

  @override
  String get losErrorInvalidInput =>
      'Dados de pontos/elevação inválidos para cálculo de LOS.';

  @override
  String get losRenameCustomPoint => 'Renomear ponto personalizado';

  @override
  String get losPointName => 'Nome do ponto';

  @override
  String get losShowPanelTooltip => 'Mostrar painel LOS';

  @override
  String get losHidePanelTooltip => 'Ocultar painel LOS';

  @override
  String get losElevationAttribution =>
      'Dados de elevação: Open-Meteo (CC BY 4.0)';

  @override
  String get losLegendRadioHorizon => 'Horizonte de rádio';

  @override
  String get losLegendLosBeam => 'Linha de visada';

  @override
  String get losLegendTerrain => 'Terreno';

  @override
  String get losBlockedSpotsTitle => 'Locais ocupados';

  @override
  String get losBlockedSpotsHint =>
      'Toque em um ponto bloqueado para destacá-lo no mapa.';

  @override
  String losBlockedSpotChip(
    String distance,
    String distanceUnit,
    String obstruction,
    String heightUnit,
  ) {
    return '$distance $distanceUnit • $obstruction $heightUnit';
  }

  @override
  String get losSelectedObstructionTitle => 'Obstrução selecionada';

  @override
  String losSelectedObstructionDetails(
    String obstruction,
    String heightUnit,
    String distanceFromA,
    String distanceUnit,
    String distanceFromB,
  ) {
    return 'Blocked by $obstruction $heightUnit, $distanceFromA from A and $distanceFromB from B ($distanceUnit).';
  }

  @override
  String get losFrequencyLabel => 'Frequência';

  @override
  String get losFrequencyInfoTooltip => 'Ver detalhes do cálculo';

  @override
  String get losFrequencyDialogTitle => 'Cálculo do horizonte de rádio';

  @override
  String losFrequencyDialogDescription(
    double baselineK,
    double baselineFreq,
    double frequencyMHz,
    double kFactor,
  ) {
    return 'Começando em k=$baselineK em $baselineFreq MHz, o cálculo ajusta o fator k para a banda atual de $frequencyMHz MHz, que define o limite do horizonte de rádio curvo.';
  }

  @override
  String get contacts_pathTrace => 'Traçado de Caminho';

  @override
  String get contacts_ping => 'Pingar';

  @override
  String get contacts_repeaterPathTrace => 'Traçar caminho para repetidor';

  @override
  String get contacts_repeaterPing => 'Pingar repetidor';

  @override
  String contacts_repeaterPathTraceVia(String prefix) {
    return 'Path trace via $prefix';
  }

  @override
  String get contacts_roomPathTrace => 'Traçar caminho para o servidor da sala';

  @override
  String get contacts_roomPing => 'Pingar servidor da sala';

  @override
  String get contacts_chatTraceRoute => 'Rastrear rota do caminho';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Rastrear rota para $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Área de Transferência Está Vazia.';

  @override
  String get contacts_invalidAdvertFormat => 'Dados de Contato Inválidos';

  @override
  String get contacts_contactImported => 'Contato foi importado.';

  @override
  String get contacts_contactImportFailed => 'Contato falhou ao ser importado.';

  @override
  String get contacts_zeroHopAdvert => 'Anúncio Zero Hop';

  @override
  String get contacts_floodAdvert => 'Anúncio de Inundação';

  @override
  String get contacts_copyAdvertToClipboard =>
      'Copiar Anúncio para Área de Transferência';

  @override
  String get contacts_addContactFromClipboard =>
      'Adicionar Contato da Área de Transferência';

  @override
  String get contacts_addByKey => 'Add by public key';

  @override
  String get contacts_addByKeyDescription =>
      'Add someone using the public key they gave you. Works even if you have never heard their advert.';

  @override
  String get contacts_publicKeyLabel => 'Public key';

  @override
  String get contacts_publicKeyHelper =>
      '64 hex characters, or paste a meshcore:// contact link';

  @override
  String get contacts_publicKeyInvalid =>
      'Enter 64 hex characters, or a meshcore:// contact link';

  @override
  String get contacts_nameLabel => 'Name';

  @override
  String get contacts_typeLabel => 'Type';

  @override
  String get contacts_addByKeyUnverifiedNote =>
      'Not confirmed on air yet. The name is whatever you type here until this node sends an advert.';

  @override
  String contacts_addByKeyAdded(String name) {
    return 'Added $name';
  }

  @override
  String get contacts_addByKeyFailed =>
      'Could not add the contact. Check the radio connection.';

  @override
  String contacts_addRadioFull(String name) {
    return '$name was not added. The radio\'s contact list is full. Remove a contact in Contacts to make room.';
  }

  @override
  String contacts_addRadioRefused(String name, int code) {
    return '$name was not added. The radio didn\'t accept it (error $code).';
  }

  @override
  String contacts_addNoReply(String name) {
    return '$name was not added. The radio didn\'t respond.';
  }

  @override
  String get contacts_makeRoomTitle => 'The radio\'s contact list is full';

  @override
  String contacts_makeRoomBody(String name) {
    return 'To add $name, one contact has to come off the radio first.';
  }

  @override
  String contacts_makeRoomRemove(String name) {
    return 'Remove $name';
  }

  @override
  String contacts_lastHeardDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last heard $days days ago',
      one: 'Last heard 1 day ago',
      zero: 'Last heard today',
    );
    return '$_temp0';
  }

  @override
  String get contacts_pruneTitle => 'Prune stale contacts';

  @override
  String contacts_pruneDays(int days) {
    return '$days days';
  }

  @override
  String get contacts_pruneNote =>
      'Contacts not heard in this long. Favorites are never listed, and messages are kept.';

  @override
  String get contacts_pruneEmpty => 'No contacts have gone unheard that long.';

  @override
  String contacts_pruneRemove(int count) {
    return 'Remove $count';
  }

  @override
  String contacts_pruneDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed $count contacts from the radio.',
      one: 'Removed 1 contact from the radio.',
    );
    return '$_temp0';
  }

  @override
  String contacts_pruneStopped(int done, int total) {
    return 'Removed $done of $total, then stopped.';
  }

  @override
  String contacts_removeRefused(String name, int code) {
    return '$name was not removed: the radio didn\'t accept it (error $code).';
  }

  @override
  String contacts_removeNoReply(String name) {
    return '$name was not removed: the radio didn\'t respond.';
  }

  @override
  String get contacts_radioFullBanner =>
      'The radio\'s contact list is full. New contacts can\'t be added until you remove one.';

  @override
  String contacts_radioRemovedBanner(String name) {
    return 'The radio removed $name to make room for a new contact. Your messages with $name are kept.';
  }

  @override
  String get chat_sendRefusedNotFound =>
      'Not sent: this contact isn\'t on the radio. Add it again to message it.';

  @override
  String chat_sendRefused(int code) {
    return 'Not sent: the radio didn\'t accept it (error $code).';
  }

  @override
  String get nav_dms => 'DMs';

  @override
  String dms_requestTitle(String name) {
    return '$name wants to message you';
  }

  @override
  String dms_bannerMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people want to message you',
      one: '1 person wants to message you',
    );
    return '$_temp0';
  }

  @override
  String get dms_bannerView => 'View';

  @override
  String dms_requestKey(String prefix) {
    return 'Key $prefix';
  }

  @override
  String dms_requestWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages waiting',
      one: '1 message waiting',
    );
    return '$_temp0';
  }

  @override
  String get dms_accept => 'Accept';

  @override
  String get dms_decline => 'Decline';

  @override
  String dms_youPrefix(String text) {
    return 'You: $text';
  }

  @override
  String get dms_empty =>
      'No direct messages yet. Message someone from Contacts, and anyone asking to message you will appear here.';

  @override
  String get chat_showInDms => 'Show in DMs';

  @override
  String get dms_threadActions => 'Conversation options';

  @override
  String get dms_closeThread => 'Close conversation';

  @override
  String dms_threadClosed(String name) {
    return 'Closed the conversation with $name. The messages are kept.';
  }

  @override
  String get dms_threadClosedUndo => 'Undo';

  @override
  String get chat_awaitingAcceptance =>
      'Waiting for them to accept your message request.';

  @override
  String get chat_notAccepted =>
      'Not accepted. They may not have seen the request.';

  @override
  String get chat_notAcceptedQueueFull =>
      'Their radio could not take the request right now.';

  @override
  String get chat_notAcceptedExpired =>
      'The request expired before anyone answered.';

  @override
  String get chat_notAcceptedDeclined => 'They declined your message request.';

  @override
  String get chat_notAcceptedBlocked => 'You are blocked on their radio.';

  @override
  String get chat_notAcceptedIntroductionsOff =>
      'They do not accept message requests.';

  @override
  String get contacts_myContactQr => 'My contact QR';

  @override
  String get contacts_myContactQrInstructions =>
      'Have them scan this, or send them the link below. It works even if they have never heard your advert.';

  @override
  String get contacts_contactLinkCopied => 'Contact link copied';

  @override
  String get common_copyLink => 'Copy link';

  @override
  String get channels_channelLinkCopied => 'Channel link copied';

  @override
  String get contacts_qrNeedsConnection =>
      'Connect to a radio first, so the app knows your public key.';

  @override
  String get contacts_scanContactQr => 'Scan contact QR';

  @override
  String get contacts_scanContactQrInstructions =>
      'Point the camera at a MeshCore contact QR';

  @override
  String get contacts_invalidContactQr => 'That QR is not a MeshCore contact';

  @override
  String get contacts_verifiedByAdvert =>
      'Confirmed on air. This node sent a signed advert.';

  @override
  String get contacts_verifiedByMessage =>
      'Key confirmed. A message with this contact went through, which only works with the matching key.';

  @override
  String get contacts_verifiedKeyOnly =>
      'Added from a key. Nothing has confirmed it on air yet.';

  @override
  String get contacts_lastSeenNever => 'Not heard yet';

  @override
  String contacts_cardAddContact(String name) {
    return 'Add $name';
  }

  @override
  String contacts_cardAlreadyAdded(String name) {
    return '$name';
  }

  @override
  String get contacts_cardAlreadyAddedTooltip => 'Already in your contacts';

  @override
  String get chat_attachTooltip => 'Add to message';

  @override
  String get chat_attachGif => 'GIF';

  @override
  String get chat_attachMyContact => 'My contact card';

  @override
  String get chat_attachMyContactSubtitle =>
      'Puts your public key in the message so anyone here can add you';

  @override
  String get chat_contactCardNeedsConnection =>
      'Connect to a radio first, so the app knows your public key.';

  @override
  String get contacts_ShareContact =>
      'Copiar contato para Área de Transferência';

  @override
  String get contacts_ShareContactZeroHop => 'Compartilhar contato por anúncio';

  @override
  String get contacts_zeroHopContactAdvertSent => 'Enviou contato por anúncio.';

  @override
  String get contacts_zeroHopContactAdvertFailed => 'Falha ao enviar contato.';

  @override
  String get contacts_contactAdvertCopied =>
      'Anúncio copiado para a Área de Transferência.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Cópia do anúncio para a Área de Transferência falhou.';

  @override
  String get notification_activityTitle => 'Atividade MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mensagens',
      one: 'mensagem',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mensagens de canal',
      one: 'mensagem de canal',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'novos nós',
      one: 'novo nó',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Novo $contactType descoberto';
  }

  @override
  String get notification_receivedNewMessage => 'Nova mensagem recebida';

  @override
  String get settings_gpxExportRepeaters =>
      'Exportar repetidores / servidor de sala para GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exporta repetidores / roomserver com localização para arquivo GPX.';

  @override
  String get settings_gpxExportContacts => 'Exportar companheiros para GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Exporta companheiros com uma localização para um arquivo GPX.';

  @override
  String get settings_gpxExportAll => 'Exportar todos os contatos para GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Exporta todos os contatos com uma localização para um arquivo GPX.';

  @override
  String get settings_gpxExportSuccess => 'Arquivo GPX exportado com sucesso.';

  @override
  String get settings_gpxExportNoContacts => 'Nenhum contato para exportar.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Não suportado no seu dispositivo/SO';

  @override
  String get settings_gpxExportError => 'Ocorreu um erro ao exportar.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Localizações do servidor de repetidor e sala';

  @override
  String get settings_gpxExportChat => 'Localizações de companheiros';

  @override
  String get settings_gpxExportAllContacts => 'Todos os locais de contatos';

  @override
  String get settings_gpxExportShareText =>
      'Dados do mapa exportados do meshcore-open';

  @override
  String get settings_gpxExportShareSubject =>
      'meshcore-open exportação de dados de mapa GPX';

  @override
  String get snrIndicator_nearByRepeaters => 'Repetidores Próximos';

  @override
  String get snrIndicator_noNeighbors =>
      'No neighbors heard currently. Messages still broadcast and route.';

  @override
  String get snrIndicator_lastSeen => 'Visto pela última vez';

  @override
  String get contactsSettings_title => 'Configurações de contatos';

  @override
  String get contactsSettings_autoAddTitle => 'Descoberta Automática';

  @override
  String get contactsSettings_otherTitle =>
      'Outras configurações relacionadas a contatos';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Adicionar usuários automaticamente';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Permitir que o companheiro adicione automaticamente os usuários descobertos.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Adicionar repetidores automaticamente';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Permitir que o companheiro adicione automaticamente os repetidores descobertos.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Adicionar automaticamente servidores de sala';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Permitir que o companheiro adicione automaticamente os servidores de salas descobertos.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Adicionar sensores automaticamente';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Permitir que o companheiro adicione automaticamente sensores descobertos.';

  @override
  String get contactsSettings_overwriteOldestTitle =>
      'Sobrescrever o Mais Antigo';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Quando a lista de contatos estiver cheia, o contato mais antigo não favoritado será substituído.';

  @override
  String get discoveredContacts_Title => 'Contatos Descobertos';

  @override
  String get discoveredContacts_noMatching => 'Nenhum contato correspondente';

  @override
  String get discoveredContacts_searchHint => 'Pesquisar contatos descobertos';

  @override
  String get discoveredContacts_contactAdded => 'Contato adicionado';

  @override
  String get discoveredContacts_addContact => 'Adicionar Contato';

  @override
  String get discoveredContacts_copyContact =>
      'Copiar Contato para a área de transferência';

  @override
  String get discoveredContacts_deleteContact => 'Excluir Contato';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Excluir Todos os Contatos Descobertos';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Tem certeza de que deseja excluir todos os contatos descobertos?';

  @override
  String get chat_sendCooldown =>
      'Por favor, aguarde um momento antes de reenviar.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Vá para a mensagem mais antiga não lida';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Ao abrir uma conversa com mensagens não lidas, role para a primeira mensagem não lida, em vez da mais recente.';

  @override
  String get appSettings_languageHu => 'Húngaro';

  @override
  String get appSettings_languageJa => 'Japonês';

  @override
  String get appSettings_languageKo => 'Coreano';

  @override
  String get radioStats_tooltip => 'Estatísticas de rádio e malha';

  @override
  String get radioStats_screenTitle => 'Estatísticas de rádio';

  @override
  String get radioStats_notConnected =>
      'Conecte-se a um dispositivo para visualizar estatísticas de rádio.';

  @override
  String get radioStats_firmwareTooOld =>
      'As estatísticas de rádio exigem o firmware v8 ou uma versão mais recente.';

  @override
  String get radioStats_waiting => 'Aguardando dados…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Nível de ruído: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Último RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Último SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Tempo de transmissão da TX (total): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Tempo de uso do RX (total): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Nível de ruído (dBm) em amostras recentes.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Nível de ruído: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Obtendo estatísticas de rádio…';

  @override
  String get radioStats_settingsTile => 'Estatísticas de rádio';

  @override
  String get radioStats_settingsSubtitle =>
      'Nível de ruído, RSSI, SNR e tempo de transmissão';

  @override
  String get translation_title => 'Tradução';

  @override
  String get translation_enableTitle => 'Ativar a tradução';

  @override
  String get translation_enableSubtitle =>
      'Traduzir mensagens recebidas e permitir a tradução antes do envio.';

  @override
  String get translation_composerTitle => 'Traduza antes de enviar';

  @override
  String get translation_composerSubtitle =>
      'Controla o estado padrão do ícone de tradução do compositor.';

  @override
  String get translation_autoIncomingTitle =>
      'Traduzir mensagens automaticamente';

  @override
  String get translation_autoIncomingSubtitle =>
      'Traduz automaticamente mensagens para notificações e para chats ou canais.';

  @override
  String get translation_translateMessage => 'Traduzir mensagem';

  @override
  String get translation_targetLanguage => 'Língua-alvo';

  @override
  String get translation_useAppLanguage => 'Utilize o idioma da aplicação';

  @override
  String get translation_downloadedModelLabel => 'Modelo baixado';

  @override
  String get translation_presetModelLabel =>
      'Modelo pré-definido da Hugging Face';

  @override
  String get translation_manualUrlLabel => 'URL do modelo manual';

  @override
  String get translation_downloadModel => 'Baixar modelo';

  @override
  String get translation_downloading => 'Baixando...';

  @override
  String get translation_working => 'Trabalhando...';

  @override
  String get translation_stop => 'Pare';

  @override
  String get translation_mergingChunks =>
      'Combinando os fragmentos baixados em um único arquivo...';

  @override
  String get translation_downloadedModels => 'Modelos baixados';

  @override
  String get translation_deleteModel => 'Excluir modelo';

  @override
  String get translation_modelDownloaded => 'Modelo de tradução baixado.';

  @override
  String get translation_downloadStopped => 'Download interrompido.';

  @override
  String translation_downloadFailed(String error) {
    return 'Falha na descarga: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Insira primeiro a URL do modelo.';

  @override
  String get scanner_linuxPairingShowPin => 'Mostrar PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Ocultar PIN';

  @override
  String get scanner_linuxPairingPinTitle => 'PIN de emparelhamento Bluetooth';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Insira o PIN para $deviceName (deixe em branco se não houver).';
  }

  @override
  String get translation_messageTranslation => 'Tradução da mensagem';

  @override
  String get translation_translateBeforeSending => 'Traduzir antes de enviar';

  @override
  String get translation_composerEnabledHint =>
      'As mensagens serão traduzidas antes de serem enviadas.';

  @override
  String get translation_composerDisabledHint =>
      'Envie mensagens no idioma original, conforme digitado.';

  @override
  String translation_translateTo(String language) {
    return 'Traduzir para $language';
  }

  @override
  String get translation_translationOptions => 'Opções de tradução';

  @override
  String get translation_systemLanguage => 'Idioma do sistema';

  @override
  String get background_serviceTitle => 'MeshCore running';

  @override
  String get background_serviceText => 'Keeping BLE connected';

  @override
  String appSettings_translationModelDeleted(String name) {
    return 'Deleted $name';
  }

  @override
  String appSettings_translationModelDeleteFailed(String error) {
    return 'Failed to delete: $error';
  }

  @override
  String channels_channelUpdateFailed(String error) {
    return 'Failed to update channel: $error';
  }

  @override
  String get contact_typeChat => 'Chat';

  @override
  String get contact_typeRepeater => 'Repeater';

  @override
  String get contact_typeRoom => 'Room';

  @override
  String get contact_typeSensor => 'Sensor';

  @override
  String get contact_typeUnknown => 'Unknown';

  @override
  String get block_block => 'Block';

  @override
  String get block_unblock => 'Unblock';

  @override
  String get block_sender => 'Block sender';

  @override
  String block_blocked(String name) {
    return 'Blocked $name';
  }

  @override
  String block_unblocked(String name) {
    return 'Unblocked $name';
  }

  @override
  String block_blockedNameOnly(String name) {
    return 'Blocked \"$name\" across all channels. Name only until we learn their key';
  }

  @override
  String get block_settingsTitle => 'Blocked';

  @override
  String get block_settingsSubtitle => 'Users you\'ve blocked';

  @override
  String get block_none => 'No blocked users';

  @override
  String get block_noRadio => 'No radio connected';

  @override
  String get block_noRadioHint =>
      'Blocks belong to the radio that holds them. Connect a radio to see and change its blocked list.';

  @override
  String get block_keysSection => 'Blocked contacts';

  @override
  String get block_namesSection => 'Blocked names';

  @override
  String get block_namesHint =>
      'Name-only blocks (channel senders). Each upgrades to a full block once we learn their key.';

  @override
  String get block_offloadActive =>
      'Firmware offload active: blocks sync to this radio';

  @override
  String get block_offloadStoreFull =>
      'Radio block list full (32): extra blocks stay app-only';

  @override
  String get block_composerNotice => 'You\'ve blocked this contact';

  @override
  String get storageUnavailableTitle => 'Message storage unavailable';

  @override
  String get storageUnavailableBody =>
      'Your history is not lost, but the app can\'t open its database, so new messages are NOT being saved. Restart the app after fixing the problem. See the app log for details.';

  @override
  String get batteryOptimizationTitle => 'Battery optimization is on';

  @override
  String get batteryOptimizationBody =>
      'Android may sleep the app when the screen is off and drop the radio connection. Set this app\'s battery usage to Unrestricted for a reliable background connection.';

  @override
  String get batteryOptimizationOpenSettings => 'Open battery settings';

  @override
  String get batteryOptimizationDismiss => 'Dismiss';

  @override
  String get batteryOptimizationOpenFailed => 'Couldn\'t open battery settings';

  @override
  String get stockConfig_selectAll => 'Select All';

  @override
  String get stockConfig_deselectAll => 'Deselect All';

  @override
  String get stockConfig_sectionName => 'Name';

  @override
  String get stockConfig_sectionIdentity => 'Private Identity Key';

  @override
  String get stockConfig_sectionRadio => 'Radio Settings';

  @override
  String get stockConfig_sectionPosition => 'Position Settings';

  @override
  String get stockConfig_sectionOther => 'Other Settings';

  @override
  String get stockConfig_sectionAutoAdd => 'Auto Add Settings';

  @override
  String stockConfig_sectionChannels(int count) {
    return 'Channels ($count)';
  }

  @override
  String stockConfig_sectionContacts(int count) {
    return 'Contacts ($count)';
  }

  @override
  String get stockConfig_identityWarning =>
      'Your private key must be kept secret. It should only be exported as a backup.';

  @override
  String stockConfig_publicKeyLabel(String key) {
    return 'Public Key: $key';
  }

  @override
  String get stockConfig_privateKeyHidden => 'Private Key: hidden';

  @override
  String get exportConfig_title => 'Export Config';

  @override
  String get exportConfig_instruction => 'Please select data to export.';

  @override
  String get exportConfig_allChannels => 'All channels will be exported.';

  @override
  String get exportConfig_allContacts => 'All contacts will be exported.';

  @override
  String get exportConfig_nothingSelected =>
      'Select at least one section to export.';

  @override
  String get exportConfig_lossyNotice =>
      'This is the MeshCore stock format, so it cannot carry Offband-only data such as path overrides. Importing this file back into Offband will not restore that data.';

  @override
  String get exportConfig_omittedTitle => 'Some sections could not be exported';

  @override
  String exportConfig_omittedUnsupported(String section) {
    return '$section: this radio\'s firmware was built without it.';
  }

  @override
  String exportConfig_omittedNoReply(String section) {
    return '$section: the device did not respond.';
  }

  @override
  String exportConfig_omittedRejected(String section) {
    return '$section: the device refused the request.';
  }

  @override
  String exportConfig_omittedUnavailable(String section) {
    return '$section: the device has not reported this yet.';
  }

  @override
  String get exportConfig_exportAnyway => 'Export anyway';

  @override
  String get exportConfig_cancel => 'Cancel';

  @override
  String get exportConfig_shareSubject => 'MeshCore config';

  @override
  String exportConfig_failed(String message) {
    return 'Export failed: $message';
  }

  @override
  String get exportConfig_notConnected =>
      'Connect to a device before exporting.';

  @override
  String get importConfig_title => 'Import Config';

  @override
  String get importConfig_instruction => 'Please select data to import.';

  @override
  String get importConfig_chooseFile => 'Choose a config file';

  @override
  String get importConfig_identityWarning =>
      'Importing this private key will overwrite your current identity.';

  @override
  String get importConfig_channelsNote =>
      'New channels will be added. Existing channels will not change.';

  @override
  String get importConfig_contactsNote =>
      'New contacts will be added. Existing contacts will be updated.';

  @override
  String get importConfig_nothingSelected =>
      'Select at least one section to import.';

  @override
  String get importConfig_notConnected =>
      'Connect to a device before importing.';

  @override
  String importConfig_parseFailed(String message) {
    return 'That file is not a MeshCore config. $message';
  }

  @override
  String get importConfig_confirmIdentityTitle =>
      'Overwrite this node\'s identity?';

  @override
  String get importConfig_confirmIdentityBody =>
      'The node\'s current identity will be replaced with the one in this file, and every contact\'s record of this node becomes stale. This cannot be undone except by importing the previous key.';

  @override
  String get importConfig_confirmIdentityAccept => 'Overwrite identity';

  @override
  String get importConfig_cancel => 'Cancel';

  @override
  String get importConfig_resultTitle => 'Import finished';

  @override
  String importConfig_resultCounts(int contacts, int channels) {
    return 'Sent $contacts contacts and $channels channels to the device.';
  }

  @override
  String get importConfig_resultSkippedHeading => 'Channels not imported';

  @override
  String get importConfig_resultFailedHeading => 'Sections not applied';

  @override
  String get importConfig_reasonAlreadyPresent =>
      'already on this device, so it was left unchanged';

  @override
  String get importConfig_reasonNoFreeSlot =>
      'no free channel slot on the device';

  @override
  String get importConfig_reasonChannelsSyncing =>
      'channels were still being read from the radio; import again in a moment';

  @override
  String get importConfig_reasonAbsentFromFile => 'not present in this file';

  @override
  String get importConfig_reasonNoReply => 'the device did not respond';

  @override
  String get importConfig_reasonUnsupported =>
      'this radio\'s firmware was built without it';

  @override
  String get importConfig_reasonRejected => 'the device refused it';

  @override
  String get importConfig_reasonNotWritable =>
      'this app cannot write every value in it';

  @override
  String importConfig_entryLine(String item, String reason) {
    return '$item: $reason';
  }

  @override
  String get importConfig_close => 'Close';

  @override
  String get settings_exportConfig => 'Export Config';

  @override
  String get settings_importConfig => 'Import Config';

  @override
  String get settings_configBackupSubtitle =>
      'Back up or restore contacts, channels, radio settings and identity, in the MeshCore stock format.';

  @override
  String get contactSyncShortfallTitle => 'Contact sync incomplete';

  @override
  String contactSyncShortfallBody(int declared, int received) {
    return 'The radio reported $declared contacts; after checking again the app has $received. Your saved contacts were kept.';
  }

  @override
  String contactSyncShortfallBodyNoTotal(int received) {
    return 'The radio did not report how many contacts it holds; after checking again the app has $received. Your saved contacts were kept.';
  }

  @override
  String get contactSyncDecisionTitle => 'Contact sync still incomplete';

  @override
  String contactSyncDecisionBody(int received, int removed) {
    return 'After checking again the app still has only $received of the radio\'s contacts. Keep your saved contacts, or use the radio\'s list? Using the radio\'s list removes $removed contacts from this app.';
  }

  @override
  String get contactSyncKeep => 'Keep my contacts';

  @override
  String get contactSyncUseRadio => 'Use the radio\'s list';

  @override
  String contactSyncConfirmedGone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved contacts are no longer on the radio.',
      one: '1 saved contact is no longer on the radio.',
    );
    return '$_temp0';
  }

  @override
  String get discoverRegions_title => 'Discover Regions';

  @override
  String get discoverRegions_subtitle =>
      'Find the flood regions this repeater carries.';

  @override
  String discoverRegions_loading(String name) {
    return 'Discovering regions from $name...';
  }

  @override
  String discoverRegions_source(String name) {
    return 'Regions carried by $name';
  }

  @override
  String discoverRegions_empty(String name) {
    return '$name advertises no flood regions.';
  }

  @override
  String discoverRegions_timeout(String name) {
    return 'No response from $name. The repeater may be out of range.';
  }

  @override
  String get discoverRegions_error => 'Could not discover regions.';

  @override
  String get discoverRegions_retry => 'Retry';

  @override
  String get setRegionScope_menu => 'Set Region Scope';

  @override
  String setRegionScope_title(String channel) {
    return 'Region scope for $channel';
  }

  @override
  String get setRegionScope_discover => 'Discover from repeater';

  @override
  String get setRegionScope_none => 'None (unscoped)';

  @override
  String get setRegionScope_save => 'Save';

  @override
  String get setRegionScope_searchRepeaters => 'Search repeaters';

  @override
  String get setRegionScope_pathNote =>
      'You can only discover regions from a repeater you have a stored path to.';

  @override
  String get setRegionScope_noPath => 'No stored path';

  @override
  String setRegionScope_banner(String name) {
    return 'Messages ride region $name';
  }

  @override
  String get setRegionScope_bannerDismiss => 'Dismiss';

  @override
  String get storage_title => 'Storage';

  @override
  String storage_databaseSize(String size) {
    return 'Message database: $size';
  }

  @override
  String get storage_staleHint =>
      'When your history moves to the new format, the old copy is kept for 30 days and then cleared on its own. You can clear it now instead.';

  @override
  String get storage_clearStaleNow => 'Clear Stale History Now';

  @override
  String get storage_working => 'Clearing...';

  @override
  String get storage_resultNothing => 'Nothing to clear.';

  @override
  String storage_resultCleared(int count, String size) {
    return 'Cleared $count old copies, $size returned.';
  }

  @override
  String storage_resultRefused(int count) {
    return 'Kept $count that could not be verified. Your messages are intact; nothing was deleted for those.';
  }

  @override
  String get storage_confirmTitle => 'Clear stale history?';

  @override
  String storage_confirmBody(int count, String size) {
    return 'This removes $count old copies of history that has already moved to the new format, freeing about $size.';
  }

  @override
  String storage_confirmSafe(int count) {
    return 'Your messages are not affected. All $count stay.';
  }

  @override
  String get storage_confirmIrreversible => 'This cannot be undone.';

  @override
  String storage_confirmKeptBack(int count) {
    return '$count will be kept back because its messages could not be verified. This cannot be undone.';
  }

  @override
  String storage_confirmAction(int count) {
    return 'Clear $count copies';
  }

  @override
  String get storage_resultFailed =>
      'Could not finish, and some old copies may already have been cleared. Nothing was deleted that was not verified first, so your messages are intact.';

  @override
  String get link_invalid =>
      'This link isn\'t a channel or contact that Offband can add.';

  @override
  String link_waitingForRadio(String name) {
    return 'Connect a radio to add $name. You\'ll be asked to confirm once it\'s connected.';
  }

  @override
  String get link_waitingForRadioContact =>
      'Connect a radio to add this contact. You\'ll be asked to confirm once it\'s connected.';

  @override
  String get link_addContactTitle => 'Add Contact';

  @override
  String get link_importAdvertConfirm =>
      'Add the contact in this link to your radio?';
}
