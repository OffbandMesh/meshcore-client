// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get appTitle => 'Offband MeshCore';

  @override
  String get nav_contacts => 'Контакти';

  @override
  String get nav_channels => 'Канали';

  @override
  String get nav_map => 'Карта';

  @override
  String get common_cancel => 'Отказ';

  @override
  String get common_ok => 'Добре';

  @override
  String get common_connect => 'Свържи се';

  @override
  String get common_unknownDevice => 'Неизвестно устройство';

  @override
  String get common_save => 'Запази';

  @override
  String get common_delete => 'Изтрий';

  @override
  String get common_deleteAll => 'Изтрий всичко';

  @override
  String get common_close => 'Затвори';

  @override
  String get common_done => 'Done';

  @override
  String get common_edit => 'Редактирай';

  @override
  String get common_add => 'Добави';

  @override
  String get common_settings => 'Настройки';

  @override
  String get common_disconnect => 'Прекъсни';

  @override
  String get common_connected => 'Свързано';

  @override
  String get common_disconnected => 'Откъснато';

  @override
  String get common_create => 'Създай';

  @override
  String get common_continue => 'Продължи';

  @override
  String get common_share => 'Сподели';

  @override
  String get common_copy => 'Копирай';

  @override
  String get common_retry => 'Опитай отново';

  @override
  String get common_stop => 'Stop';

  @override
  String get common_hide => 'Скриване';

  @override
  String get common_remove => 'Изтрий';

  @override
  String get common_enable => 'Активирай';

  @override
  String get common_disable => 'Деактивирай';

  @override
  String get common_reboot => 'Рестартирай';

  @override
  String get common_loading => 'Зареждане...';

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
  String get common_autoRefresh => 'Автоматично обновяване';

  @override
  String get common_interval => 'Интервал';

  @override
  String get scanner_title => 'MeshCore – Отворена версия';

  @override
  String get connectionChoiceUsbLabel => 'USB';

  @override
  String get connectionChoiceBluetoothLabel => 'Bluetooth';

  @override
  String get connectionChoiceTcpLabel => 'TCP';

  @override
  String get tcpScreenTitle => 'Свържете се чрез TCP';

  @override
  String get tcpHostLabel => 'IP адрес';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Пристанище';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Въведете крайната точка и свържете се.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Свързване към $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Необходим е IP адрес.';

  @override
  String get tcpErrorPortInvalid => 'Портът трябва да бъде между 1 и 65535.';

  @override
  String get tcpErrorUnsupported =>
      'Транспортът чрез TCP не се поддържа на тази платформа.';

  @override
  String get tcpErrorTimedOut => 'Връзката TCP изтекла.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Неуспешно е установено TCP връзката: $error';
  }

  @override
  String get usbScreenTitle => 'Свържете се чрез USB';

  @override
  String get usbScreenSubtitle =>
      'Изберете открития сериен уред и свържете директно към вашия MeshCore възел.';

  @override
  String get usbScreenStatus => 'Изберете USB устройство';

  @override
  String get usbScreenNote =>
      'USB серийната връзка е активна на поддържаните Android устройства и настолни платформи.';

  @override
  String get usbScreenEmptyState =>
      'Няма открити USB устройства. Включете едно и опитайте отново.';

  @override
  String get usbErrorPermissionDenied => 'Не беше разрешено достъпът през USB.';

  @override
  String get usbErrorDeviceMissing =>
      'Избраното USB устройство вече не е налично.';

  @override
  String get usbErrorInvalidPort => 'Изберете валитно USB устройство.';

  @override
  String get usbErrorBusy =>
      'Друг мол за свързване през USB вече е в процес на изпълнение.';

  @override
  String get usbErrorNotConnected => 'Няма свързано USB устройство.';

  @override
  String get usbErrorOpenFailed =>
      'Не успях да отворя избраното USB устройство.';

  @override
  String get usbErrorConnectFailed =>
      'Не успях да се свържа с избраното USB устройство.';

  @override
  String get usbErrorUnsupported =>
      'USB серийната комуникация не се поддържа на тази платформа.';

  @override
  String get usbErrorAlreadyActive => 'USB връзката вече е активирана.';

  @override
  String get usbErrorNoDeviceSelected => 'Няма избран USB устройство.';

  @override
  String get usbErrorPortClosed => 'USB връзката не е активна.';

  @override
  String get usbErrorConnectTimedOut =>
      'Връзката прекъсна. Уверете се, че устройството има софтуер за USB връзка.';

  @override
  String get usbFallbackDeviceName =>
      'Устройство за четене на уеб серийни данни';

  @override
  String get usbStatus_notConnected => 'Изберете USB устройство';

  @override
  String get usbStatus_connecting => 'Свързване към USB устройство...';

  @override
  String get usbStatus_searching => 'Търсене на USB устройства...';

  @override
  String usbConnectionFailed(String error) {
    return 'Неуспешно свързване през USB: $error';
  }

  @override
  String get scanner_scanning => 'Сканиране за устройства...';

  @override
  String get scanner_connecting => 'Свързвам се...';

  @override
  String get scanner_disconnecting => 'Изключване...';

  @override
  String get scanner_notConnected => 'Не е свързан';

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
    return 'Свързано с $deviceName';
  }

  @override
  String get scanner_searchingDevices => 'Търсене на устройства MeshCore...';

  @override
  String get scanner_tapToScan =>
      'Натиснете Сканиране, за да намерите устройства MeshCore.';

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
    return 'Връзката не успя: $error';
  }

  @override
  String get scanner_stop => 'Спрете';

  @override
  String get scanner_scan => 'Сканирай';

  @override
  String get scanner_bluetoothOff => 'Bluetooth е изключен.';

  @override
  String get scanner_bluetoothOffMessage =>
      'Моля, активирайте Bluetooth, за да сканирате за устройства.';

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
  String get scanner_chromeRequired => 'Изисква се браузър Chrome';

  @override
  String get scanner_chromeRequiredMessage =>
      'Това уеб приложение изисква Google Chrome или браузър, базиран на Chromium, за поддръжка на Bluetooth.';

  @override
  String get scanner_enableBluetooth => 'Активирайте Bluetooth';

  @override
  String get device_quickSwitch => 'Бързо превключване';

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
  String get settings_title => 'Настройки';

  @override
  String get settings_deviceInfo => 'Информация за устройството';

  @override
  String get settings_appSettings => 'Настройки на приложението';

  @override
  String get settings_appSettingsSubtitle =>
      'Външен вид, превод и настройки на картата';

  @override
  String get settings_messageSettings => 'Message Settings';

  @override
  String get settings_messageSettingsSubtitle =>
      'Notifications and message handling';

  @override
  String get settings_nodeSettings => 'Настройки на възела';

  @override
  String get settings_nodeName => 'Име на възела';

  @override
  String get settings_nodeNameNotSet => 'Не е зададено';

  @override
  String get settings_nodeNameHint => 'Въведете име на възел';

  @override
  String get settings_nodeNameUpdated => 'Името е актуализирано';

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
  String get settings_radioSettings => 'Настройки на радиопредавателя';

  @override
  String get settings_radioSettingsSubtitle =>
      'Честота, мощност, разпространяващ фактор';

  @override
  String get settings_radioSettingsUpdated =>
      'Радио настройките са актуализирани';

  @override
  String get settings_location => 'Местоположение';

  @override
  String get settings_locationSubtitle => 'Координати на GPS';

  @override
  String get settings_locationUpdated => 'Местоположението е актуализирано';

  @override
  String get settings_locationBothRequired =>
      'Въведете както географска ширина, така и географска дължина.';

  @override
  String get settings_locationInvalid => 'Невалидна ширина или дължина.';

  @override
  String get settings_locationGPSEnable => 'Активиране на GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Активирайте автоматичното актуализиране на местоположението чрез GPS.';

  @override
  String get settings_locationIntervalSec => 'Интервал за GPS (Секунди)';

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
      'Интервалът трябва да бъде поне 60 секунди и по-малко от 86400 секунди.';

  @override
  String get settings_latitude => 'Широчина';

  @override
  String get settings_longitude => 'Дължина';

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
  String get settings_contactSettings => 'Настройки за контакти';

  @override
  String get settings_contactSettingsSubtitle =>
      'Настройки за добавяне на контакти.';

  @override
  String get settings_privacyMode => 'Режим на поверителност';

  @override
  String get settings_privacyModeSubtitle =>
      'Скриване на име/местоположение в рекламите';

  @override
  String get settings_privacyModeToggle =>
      'Активирайте режим на поверителност, за да скриете името и местоположението си в рекламите.';

  @override
  String get settings_privacyModeEnabled =>
      'Режим на поверителност е активиран';

  @override
  String get settings_privacyModeDisabled =>
      'Режим на поверителност е деактивиран';

  @override
  String get settings_privacy => 'Настройки на поверителността';

  @override
  String get settings_privacySubtitle =>
      'Контролирайте каква информация се споделя.';

  @override
  String get settings_privacySettingsDescription =>
      'Изберете каква информация устройството ви споделя с другите.';

  @override
  String get settings_denyAll => 'Откажи всичко';

  @override
  String get settings_allowByContact => 'Позволи по флагове за контакт';

  @override
  String get settings_allowAll => 'Позволи всичко';

  @override
  String get settings_telemetryBaseMode => 'Базов режим на телеметрия';

  @override
  String get settings_telemetryLocationMode =>
      'Режим на местоположение на телеметрията';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Режим на средата на телеметрията';

  @override
  String get settings_advertLocation => 'Място на обявата';

  @override
  String get settings_advertLocationSubtitle =>
      'Включи местоположение в обявата';

  @override
  String get settings_multiAck => 'Множество потвърждения';

  @override
  String get settings_telemetryModeUpdated => 'Режим на телеметрията е обновен';

  @override
  String get settings_actions => 'Действия';

  @override
  String get settings_deleteAllPaths => 'Delete All Paths';

  @override
  String get settings_deleteAllPathsSubtitle =>
      'Clear all path data from contacts.';

  @override
  String get settings_sendAdvertisement => 'Изпрати Реклама';

  @override
  String get settings_sendAdvertisementSubtitle => 'Сега присъствие в ефир';

  @override
  String get settings_advertisementSent => 'Реклама изпратена';

  @override
  String get settings_syncTime => 'Време за синхронизация';

  @override
  String get settings_syncTimeSubtitle =>
      'Задайте часовника на устройството да отговаря на времето на телефона.';

  @override
  String get settings_timeSynchronized => 'Синхронизирано във времето';

  @override
  String get settings_refreshContacts => 'Презареди контакти';

  @override
  String get settings_refreshContactsSubtitle =>
      'Презареди списъка с контакти от устройството';

  @override
  String get settings_rebootDevice => 'Рестартирайте устройството';

  @override
  String get settings_rebootDeviceSubtitle =>
      'Рестартирайте устройството MeshCore';

  @override
  String get settings_rebootDeviceConfirm =>
      'Сигурни ли сте, че искате да рестартирате устройството? Ще бъдете откъснати.';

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
  String get settings_debug => 'Отстрани';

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
  String get settings_companionDebugLog =>
      'Лог за отстраняване на грешки (за съпътстваща програма)';

  @override
  String get settings_companionDebugLogSubtitle =>
      'Команди, отговори и сурови данни за протоколите BLE/TCP/USB';

  @override
  String get settings_appDebugLog =>
      'Лог на отстраняване на грешки на приложението';

  @override
  String get settings_appDebugLogSubtitle =>
      'Съобщения за отстраняване на грешки на приложението';

  @override
  String get settings_about => 'За нас';

  @override
  String settings_aboutVersion(String version) {
    return 'Offband MeshCore, версия $version';
  }

  @override
  String get settings_aboutLegalese => 'Проект MeshCore с отворен код 2024 г.';

  @override
  String get settings_aboutDescription =>
      'Отворен софтуер за Flutter клиент за MeshCore LoRa мрежови устройства.';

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
      'Данни за надморска височина на LOS: Open-Meteo (CC BY 4.0)';

  @override
  String get settings_aboutPresetsAttribution =>
      'Regional radio presets: MeshCore\'s suggested settings, maintained by Liam Cottle (api.meshcore.nz), with Offband additions.';

  @override
  String get settings_infoName => 'Име';

  @override
  String get settings_infoId => 'ИД';

  @override
  String get settings_infoStatus => 'Статус';

  @override
  String get settings_infoFirmware => 'Firmware';

  @override
  String get settings_infoModel => 'Model';

  @override
  String get settings_infoOffbandCaps => 'Offband capabilities';

  @override
  String get settings_infoBattery => 'Батерия';

  @override
  String get settings_infoPublicKey => 'Общ публичен ключ';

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
  String get settings_infoContactsCount => 'Брой контакти';

  @override
  String get settings_infoChannelCount => 'Брой канали';

  @override
  String get settings_presets => 'Предварителни настройки';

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
  String get settings_frequency => 'Честота (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 – 2500,0';

  @override
  String get settings_frequencyInvalid => 'Невалидна честота (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Ширина на честотния спектър';

  @override
  String get settings_spreadingFactor => 'Фактор на разпространение';

  @override
  String get settings_codingRate => 'Такса за кодиране';

  @override
  String get settings_txPower => 'TX Мощност (dBm)';

  @override
  String get settings_txPowerHelper => '0 - 22';

  @override
  String get settings_txPowerInvalid => 'Невалидна мощност на TX (0-22 dBm)';

  @override
  String get settings_clientRepeat => 'Без електричество – повторение';

  @override
  String get settings_clientRepeatSubtitle =>
      'Позволете на това устройство да предава пакети към мрежата за други устройства.';

  @override
  String get settings_femLna => 'Receive amplifier (FEM LNA)';

  @override
  String get settings_femLnaSubtitle =>
      'Boosts receive sensitivity. Leave on unless you are troubleshooting a strong nearby signal.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'За повторение извън мрежата са необходими честоти от 433, 869 или 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Грешка: $message';
  }

  @override
  String get appSettings_title => 'Настройки на приложението';

  @override
  String get appSettings_appearance => 'Външен вид';

  @override
  String get appSettings_theme => 'Тема';

  @override
  String get appSettings_themeSystem => 'Система по подразбиране';

  @override
  String get appSettings_themeLight => 'Ярка';

  @override
  String get appSettings_themeDark => 'Тъмно';

  @override
  String get appSettings_clock => 'Clock';

  @override
  String get appSettings_clockSystem => 'System default';

  @override
  String get appSettings_clock12h => '12-hour';

  @override
  String get appSettings_clock24h => '24-hour';

  @override
  String get appSettings_language => 'Език';

  @override
  String get appSettings_languageSystem => 'Система по подразбиране';

  @override
  String get appSettings_languageEn => 'Английски';

  @override
  String get appSettings_languageFr => 'Френски';

  @override
  String get appSettings_languageEs => 'Испански';

  @override
  String get appSettings_languageDe => 'Немски';

  @override
  String get appSettings_languagePl => 'Полски';

  @override
  String get appSettings_languageSl => 'Словенски език';

  @override
  String get appSettings_languagePt => 'Португалски';

  @override
  String get appSettings_languageIt => 'Италиански';

  @override
  String get appSettings_languageZh => 'Китайски';

  @override
  String get appSettings_languageSv => 'Шведски';

  @override
  String get appSettings_languageNl => 'Хололандски';

  @override
  String get appSettings_languageSk => 'Словенски';

  @override
  String get appSettings_languageBg => 'Български';

  @override
  String get appSettings_languageRu => 'Руски';

  @override
  String get appSettings_languageUk => 'Украински';

  @override
  String get appSettings_enableMessageTracing =>
      'Разрешаване на проследяване на съобщения';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Показване на подробни метаданни за маршрутизация и синхронизация за съобщения';

  @override
  String get appSettings_notifications => 'Уведомления';

  @override
  String get appSettings_enableNotifications => 'Активирай Известия';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Получете известия за съобщения и реклами';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Отказвано е разрешение за известия';

  @override
  String get appSettings_notificationsEnabled => 'Уведомителни са активирани';

  @override
  String get appSettings_notificationsDisabled => 'Известия са изключени';

  @override
  String get appSettings_messageNotifications => 'Уведомления';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Покажи известие при получаване на нови съобщения';

  @override
  String get appSettings_channelMessageNotifications =>
      'Уведомления за съобщения от канал';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Покажи известие при получаване на съобщения от канали';

  @override
  String get appSettings_advertisementNotifications => 'Открит нов възел';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Известяване при откриване на нови репитери или контакти';

  @override
  String get appSettings_messaging => 'Съобщения';

  @override
  String get appSettings_clearPathOnMaxRetry => 'Изчисти Път на Макс Опит';

  @override
  String get appSettings_clearPathOnMaxRetrySubtitle =>
      'Възстанови контактния път след 5 неуспешни опита за изпращане';

  @override
  String get appSettings_pathsWillBeCleared =>
      'Пътищата ще бъдат почистени след 5 неуспешни опита.';

  @override
  String get appSettings_pathsWillNotBeCleared =>
      'Пътищата няма да бъдат автоматично изчистени.';

  @override
  String get appSettings_autoRouteRotation =>
      'Автоматично маршрутизиране на завъртания';

  @override
  String get appSettings_autoRouteRotationSubtitle =>
      'Превключете между най-добрите пътища и режим на наводняване';

  @override
  String get appSettings_autoRouteRotationEnabled =>
      'Автоматично маршрутизиране вкл.';

  @override
  String get appSettings_autoRouteRotationDisabled =>
      'Автоматично маршрутизирането е деактивирано';

  @override
  String get appSettings_maxRouteWeight =>
      'Максимално допустимо тегло на маршрута';

  @override
  String get appSettings_maxRouteWeightSubtitle =>
      'Максималното тегло, което един маршрут може да събере от успешни доставки.';

  @override
  String get appSettings_initialRouteWeight =>
      'Първоначална тежест на маршрута';

  @override
  String get appSettings_initialRouteWeightSubtitle =>
      'Начално тегло за новооткрити маршрути';

  @override
  String get appSettings_routeWeightSuccessIncrement =>
      'Увеличение на теглото за успех';

  @override
  String get appSettings_routeWeightSuccessIncrementSubtitle =>
      'Тегло, добавено към път след успешно доставяне.';

  @override
  String get appSettings_routeWeightFailureDecrement =>
      'Намаляване на теглото, свързано с неуспех';

  @override
  String get appSettings_routeWeightFailureDecrementSubtitle =>
      'Тегло, което е било премахнато от пътя след неуспешен опит за доставка.';

  @override
  String get appSettings_maxMessageRetries =>
      'Максимален брой опити за изпращане на съобщение';

  @override
  String get appSettings_maxMessageRetriesSubtitle =>
      'Брой опити за повторно изпращане, преди съобщението да бъде маркирано като неуспешно.';

  @override
  String path_routeWeight(String weight, String max) {
    return '$weight/$max';
  }

  @override
  String get appSettings_battery => 'Батерия';

  @override
  String get appSettings_batteryChemistry => 'Химия на батерията';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Зададено за устройство ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Свържете се с устройство, за да изберете.';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3.0-4.2V)';

  @override
  String get appSettings_batteryLifepo4 => 'Литиево желязо фосфат (2.6-3.65V)';

  @override
  String get appSettings_batteryLipo => 'Литиев полимер (3.0-4.2V)';

  @override
  String get appSettings_keepScreenAwake => 'Поддържане на екрана включен';

  @override
  String get appSettings_keepScreenAwakeSubtitle =>
      'Екранът няма да изгасва, докато приложението е отворено. Изразходва повече батерия.';

  @override
  String get appSettings_mapDisplay => 'Карта за показване';

  @override
  String get appSettings_showRepeaters => 'Показване на повторители';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Показване на възпроизвеждащи се възли на картата';

  @override
  String get appSettings_showChatNodes => 'Покажи Възли на Чат';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Показване на чат възли на картата';

  @override
  String get appSettings_showOtherNodes => 'Покажи други възли';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Покажи други типове възли на картата';

  @override
  String get appSettings_timeFilter => 'Филтриране по време';

  @override
  String get appSettings_timeFilterShowAll => 'Покажи всички възли';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Покажи възли от последните $hours часа';
  }

  @override
  String get appSettings_mapTimeFilter => 'Филтри за време на картата';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Покажи възлите, открити в:';

  @override
  String get appSettings_allTime => 'Всичко време';

  @override
  String get appSettings_lastHour => 'Последната минута';

  @override
  String get appSettings_last6Hours => 'Последни 6 часа';

  @override
  String get appSettings_last24Hours => 'Последно 24 часа';

  @override
  String get appSettings_lastWeek => 'Миналата седмица';

  @override
  String get appSettings_offlineMapCache => 'Кеш на офлайн карти';

  @override
  String get appSettings_unitsTitle => 'единици';

  @override
  String get appSettings_unitsMetric => 'Метрика (m / km)';

  @override
  String get appSettings_unitsImperial => 'Имперска (ft / mi)';

  @override
  String get appSettings_noAreaSelected => 'Няма избрана област';

  @override
  String appSettings_areaSelectedZoom(int minZoom, int maxZoom) {
    return 'Избрана е област (мащаб $minZoom-$maxZoom)';
  }

  @override
  String get appSettings_debugCard => 'Отстрани';

  @override
  String get appSettings_appDebugLogging =>
      'Логване за отстраняване на грешки на приложението';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Записване на съобщения за отстраняване на грешки от приложението за отстраняване на грешки.';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Режимът за отстраняване на грешки в приложението е активиран.';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Логването за отстраняване на грешки в приложението е изключено.';

  @override
  String get contacts_title => 'Контакти';

  @override
  String get contacts_noContacts => 'Няма контакти към момента.';

  @override
  String get contacts_contactsWillAppear =>
      'Контактите ще се появят, когато устройствата рекламират.';

  @override
  String get contacts_unread => 'Непрочетено';

  @override
  String get contacts_searchContactsNoNumber => 'Търси контакти...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Търсене на $number$str контакти...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Търсене на $number$str любими...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Търсене на $number$str потребители...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Търсене на $number$str повтарящи се...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Търсене на $number$str сървъри в стаята...';
  }

  @override
  String contacts_searchSensors(int number, String str) {
    return 'Search $number$str Sensors...';
  }

  @override
  String get contacts_noUnreadContacts => 'Няма непрочетени контакти';

  @override
  String get contacts_noContactsFound => 'Няма намерени контакти или групи.';

  @override
  String get contacts_deleteContact => 'Изтрий Контакт';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Изтрий $contactName от контактите?';
  }

  @override
  String get contacts_manageRepeater => 'Управление на Повтарящ се Елемент';

  @override
  String get contacts_manageSensor => 'Manage Sensor';

  @override
  String get contacts_manageRoom => 'Управление на сървър за стая';

  @override
  String get contacts_roomLogin => 'Вход в стаята';

  @override
  String get contacts_openChat => 'Отвори чат';

  @override
  String get contacts_editGroup => 'Редактирай Група';

  @override
  String get contacts_deleteGroup => 'Изтрий група';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Премахнете \"$groupName\"?';
  }

  @override
  String get contacts_newGroup => 'Нова група';

  @override
  String get contacts_groupName => 'Група';

  @override
  String get contacts_groupNameRequired => 'Името на групата е задължително.';

  @override
  String get contacts_groupNameReserved => 'Това име на група е запазено';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Групата \"$name\" вече съществува.';
  }

  @override
  String get contacts_filterContacts => 'Филтрирайте контактите...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Няма съвпадения с вашия филтър.';

  @override
  String get contacts_noMembers => 'Няма членове';

  @override
  String get contacts_lastSeenNow => 'Последно видяно сега';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return 'Последна активност $minutes минути преди';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Последно видяно преди час';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return 'Последно видян $hours часа преди.';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Последно видяно преди 1 ден';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return 'Последно видян $days дни преди.';
  }

  @override
  String get contact_info => 'Контактна информация';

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
  String get contact_settings => 'Настройки за контакти';

  @override
  String get contact_telemetry => 'Телеметрия';

  @override
  String get contact_lastSeen => 'Последно видян';

  @override
  String get contact_clearChat => 'Изчисти чата';

  @override
  String get contact_teleBase => 'Базата данни за телеметрия';

  @override
  String get contact_teleBaseSubtitle =>
      'Позволи споделяне на ниво на батерията и основна телеметрия';

  @override
  String get contact_teleLoc => 'Местоположение на телеметрията';

  @override
  String get contact_teleLocSubtitle =>
      'Позволи споделяне на данни за местоположение';

  @override
  String get contact_teleEnv => 'Среда на телеметрия';

  @override
  String get contact_teleEnvSubtitle =>
      'Позволи споделяне на данни от средносферните датчици';

  @override
  String get contact_remoteCli => 'Remote CLI';

  @override
  String get contact_remoteCliSubtitle =>
      'Let this contact run CLI commands on your radio';

  @override
  String get contact_cliConsole => 'CLI console';

  @override
  String get channels_title => 'Канали';

  @override
  String get channels_noChannelsConfigured => 'Няма конфигурирани канали';

  @override
  String get channels_addPublicChannel => 'Добави публичен канал';

  @override
  String get channels_searchChannels => 'Търсене на канали...';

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
  String get channels_noChannelsFound => 'Няма намерени канали';

  @override
  String channels_channelIndex(int index) {
    return 'Канал $index';
  }

  @override
  String get channels_public => 'Публично';

  @override
  String channels_via(String path) {
    return 'via $path';
  }

  @override
  String get channels_private => 'Личен';

  @override
  String get channels_editChannel => 'Редактирай канал';

  @override
  String get channels_muteChannel => 'Заглуши канала';

  @override
  String get channels_unmuteChannel => 'Включи известията на канала';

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
  String get channels_deleteChannel => 'Изтрий канала';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Изтрий \"$name\"? Това не може да бъде отменено.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Неуспешно изтриване на канала \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Каналът \"$name\" е изтрит';
  }

  @override
  String get channels_addChannel => 'Добави Канал';

  @override
  String get channels_channelIndexLabel => 'Индекс на канал';

  @override
  String get channels_channelName => 'Име на канала';

  @override
  String get channels_usePublicChannel => 'Използвайте публичен канал';

  @override
  String get channels_standardPublicPsk => 'Стандартен публичен PSK';

  @override
  String get channels_pskHex => 'PSK (шестнадесетичен код)';

  @override
  String get channels_generateRandomPsk => 'Генерирай случайна PSK';

  @override
  String get channels_enterChannelName => 'Моля, въведете име на канал.';

  @override
  String get channels_pskMustBe32Hex =>
      'PSK трябва да бъде 32 шестнаредни знака.';

  @override
  String channels_channelAdded(String name) {
    return 'Каналът \"$name\" е добавен';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Редактирай Канал $index';
  }

  @override
  String get channels_cyr2latCompression => 'Компресия Cyr2Lat';

  @override
  String get channels_cyr2latCompressionDscr =>
      'Заменя някои кирилични символи с латиница при изпращане.';

  @override
  String get channels_cyr2latSettingsHeading => 'Настройки на Cyr2Lat';

  @override
  String get channels_cyr2latSettingsSubheading => 'Списък със замествания';

  @override
  String get channels_cyr2latSettingsDscr =>
      'Редактиране на JSON конфигурацията за заместване на символи';

  @override
  String get channels_cyr2latSettingsDialogHint => 'JSON карта за замествания';

  @override
  String channels_cyr2latSettingsDialogWrongJSON(Object error) {
    return 'Неправилен JSON: $error';
  }

  @override
  String channels_channelUpdated(String name) {
    return 'Каналът \"$name\" е актуализиран';
  }

  @override
  String get settings_cyr2latProfileAdd => 'Добавяне на профил Cyr2Lat';

  @override
  String get settings_cyr2latProfileName => 'Име на профила';

  @override
  String get settings_cyr2latProfileNameEmpty =>
      'Името на профила не може да бъде празно';

  @override
  String get settings_cyr2latProfileAdded => 'Профилът е добавен успешно';

  @override
  String get settings_cyr2latProfileUpdated =>
      'Профилът е актуализиран успешно';

  @override
  String get settings_cyr2latProfileEdit => 'Редактиране на Cyr2Lat профил';

  @override
  String get settings_cyr2latProfileDelete => 'Изтриване на профил Cyr2Lat';

  @override
  String get settings_cyr2latProfileDeleted => 'Профилът беше изтрит успешно';

  @override
  String settings_cyr2latProfileDeleteDscr(String name) {
    return 'Сигурен ли сте, че искате да изтриете профила \"$name\"?';
  }

  @override
  String get channels_publicChannelAdded => 'Публичен канал добавен';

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
  String get channels_sortBy => 'Сортирай по';

  @override
  String get channels_sortManual => 'Ръчно';

  @override
  String get channels_sortAZ => 'От A до Я';

  @override
  String get channels_sortLatestMessages => 'Последни съобщения';

  @override
  String get channels_sortUnread => 'Непрочетено';

  @override
  String get channels_createPrivateChannel => 'Създай Частен Канал';

  @override
  String get channels_createPrivateChannelDesc => 'Защитено с таен ключ.';

  @override
  String get channels_joinPrivateChannel => 'Присъедини се към Частен Канал';

  @override
  String get channels_joinPrivateChannelDesc => 'Ръчно въведете таен ключ.';

  @override
  String get channels_joinPublicChannel =>
      'Присъединете се към Публичния канал';

  @override
  String get channels_joinPublicChannelDesc =>
      'Всеки може да се присъедини към този канал.';

  @override
  String get channels_joinHashtagChannel => 'Присъедини се към Хаштаг Канал';

  @override
  String get channels_joinHashtagChannelDesc =>
      'Всеки може да се присъедини към хаштаговите канали.';

  @override
  String get channels_scanQrCode => 'Сканирайте QR код';

  @override
  String get channels_scanQrCodeComingSoon => 'Ще излезе скоро';

  @override
  String get channels_enterHashtag => 'Въведете хаштаг';

  @override
  String get channels_hashtagHint => 'напр. #отбор';

  @override
  String get chat_noMessages => 'Няма съобщения.';

  @override
  String get chat_sendMessage => 'Изпратете съобщение';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Изпрати съобщение на $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Изпрати съобщение, за да започнеш.';

  @override
  String get chat_originalMessageNotFound => 'Съобщението не е намерено';

  @override
  String chat_replyingTo(String name) {
    return 'Отговарям на $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Отговори на $name';
  }

  @override
  String get chat_location => 'Местоположение';

  @override
  String get chat_typeMessage => 'Въведете съобщение...';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Съобщението е твърде дълго (макс $maxBytes байта).';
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
  String get chat_messageCopied => 'Съобщението е копирано';

  @override
  String get chat_messageDeleted => 'Съобщението е изтрито';

  @override
  String get chat_retryingMessage => 'Опитваме се отново.';

  @override
  String get chat_sendingAgain => 'Sending again';

  @override
  String get message_sendAgain => 'Send Again';

  @override
  String chat_retryCount(int current, int max) {
    return 'Опитай отново $current/$max';
  }

  @override
  String get chat_sendGif => 'Изпрати GIF';

  @override
  String get chat_reply => 'Отговори';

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
  String get chat_addReaction => 'Добави Реакция';

  @override
  String get chat_me => 'Аз';

  @override
  String get emojiCategorySmileys => 'Емотикони';

  @override
  String get emojiCategoryGestures => 'Жестове';

  @override
  String get emojiCategoryHearts => 'Сърца';

  @override
  String get emojiCategoryObjects => 'Обекти';

  @override
  String get gifPicker_title => 'Изберете GIF';

  @override
  String get gifPicker_searchHint => 'Търсене на GIF-ове...';

  @override
  String get gifPicker_poweredBy => 'Задвижвано от GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Няма намерени GIF файлове.';

  @override
  String get gifPicker_failedLoad => 'Не можа да се заредят GIF файловете';

  @override
  String get gifPicker_failedSearch => 'Неуспешно търсене на GIF-ове';

  @override
  String get gifPicker_noInternet => 'Няма интернет връзка';

  @override
  String get debugLog_appTitle =>
      'Лог на отстраняване на грешки на приложението';

  @override
  String get debugLog_bleTitle => 'Лог за отстраняване на грешки на BLE';

  @override
  String get debugLog_copyLog => 'Копирай лог';

  @override
  String get debugLog_clearLog => 'Изчисти логовете';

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
  String get debugLog_copied => 'Копирано лого за отстраняване на грешки';

  @override
  String get debugLog_bleCopied => 'Копиран лог от BLE';

  @override
  String get debugLog_noEntries => 'Все още няма дебъг логове.';

  @override
  String get debugLog_enableInSettings =>
      'Активирайте отстраняване на грешки в настройките на приложението';

  @override
  String get debugLog_frames => 'Рамки';

  @override
  String get debugLog_rawLogRx => 'Необработен лог-RX';

  @override
  String get debugLog_noBleActivity => 'Няма BLE активност към момента.';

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
    return 'Дължина на кадъра: $count байта';
  }

  @override
  String debugFrame_command(String value) {
    return 'Команда: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Съобщение:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Дестинация Публичен Ключ: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Време: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Флагове: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Тип текст: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'Команден ред (CLI)';

  @override
  String get debugFrame_textTypePlain => 'Просто';

  @override
  String debugFrame_text(String text) {
    return '- Текст: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Хексадесетичен Dump:';

  @override
  String get chat_pathManagement => 'Управление на пътища';

  @override
  String get chat_ShowAllPaths => 'Покажи всички пътища';

  @override
  String get chat_routingMode => 'Режим на маршрутизиране';

  @override
  String get chat_autoUseSavedPath => 'Автоматично (използвай запазения път)';

  @override
  String get chat_forceFloodMode => 'Принуди режим на наводняване';

  @override
  String get chat_recentAckPaths =>
      'Неотдавни ACK пътища (докоснете, за да използвате):';

  @override
  String get chat_pathHistoryFull =>
      'Историята на пътя е пълна. Премахнете записи, за да добавите нови.';

  @override
  String get chat_hopSingular => 'скочи';

  @override
  String get chat_hopPlural => 'скоци';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'скача',
      one: 'скача',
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
  String get chat_successes => 'Успехи';

  @override
  String get chat_score => 'Score';

  @override
  String get chat_removePath => 'Премахни пътя';

  @override
  String get chat_noPathHistoryYet =>
      'Няма история на пътищата още.\nИзпратете съобщение, за да откриете пътища.';

  @override
  String get chat_pathActions => 'Действия по пътя:';

  @override
  String get chat_setCustomPath => 'Задайте персонализиран път';

  @override
  String get chat_setCustomPathSubtitle => 'Ръчно укажете маршрутен път';

  @override
  String get chat_clearPath => 'Почисти Път';

  @override
  String get chat_clearPathSubtitle =>
      'Принуди преоткриване при следващо изпращане';

  @override
  String get chat_pathCleared =>
      'Пътят е почистен. Следващото съобщение ще открие маршрута отново.';

  @override
  String get chat_floodModeSubtitle =>
      'Използвайте превключвателя за маршрутизиране в лентата на приложението.';

  @override
  String get chat_floodModeEnabled =>
      'Режим на наводнение е активиран. Включете го отново чрез иконката за маршрутизиране в лентата на приложението.';

  @override
  String get chat_fullPath => 'Пълен път';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Детайлите за пътя все още не са налични. Опитайте да изпратите съобщение, за да освежите.';

  @override
  String chat_pathSetHops(int hopCount, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      hopCount,
      locale: localeName,
      other: 'hops',
      one: 'hop',
    );
    return 'Пътят е зададен: $hopCount $_temp0 - $status';
  }

  @override
  String get chat_pathSavedLocally =>
      'Запазено локално. Свържете се за синхронизиране.';

  @override
  String get chat_pathDeviceConfirmed => 'Устройство потвърдено.';

  @override
  String get chat_pathDeviceNotConfirmed =>
      'Устройството все още не е потвърдено.';

  @override
  String get chat_type => 'Въведете';

  @override
  String get chat_path => 'Пътекино';

  @override
  String get chat_publicKey => 'Публичен ключ';

  @override
  String get chat_floodForced => 'Потоп (принуден)';

  @override
  String get chat_directForced => 'Директно (принудително)';

  @override
  String chat_hopsForced(int count) {
    return '$count скока (принудително)';
  }

  @override
  String get chat_floodAuto => 'Потоп (автоматично)';

  @override
  String get chat_direct => 'Директно';

  @override
  String get chat_poiShared => 'Споделено място от интерес';

  @override
  String chat_unread(int count) {
    return 'Непрочетени: $count';
  }

  @override
  String get chat_markAsUnread => 'Отбелязване като непрочетено';

  @override
  String get chat_newMessages => 'Нови съобщения';

  @override
  String get chat_openLink => 'Отваряне на връзката?';

  @override
  String get chat_openLinkConfirmation =>
      'Искате ли да отворите тази връзка в браузъра си?';

  @override
  String get chat_open => 'Отвори';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Не можа да се отвори връзката: $url';
  }

  @override
  String get chat_invalidLink => 'Невалиден формат на връзката';

  @override
  String get map_title => 'Карта на възлите';

  @override
  String get map_lineOfSight => 'Линия на видимост';

  @override
  String get map_losScreenTitle => 'Линия на видимост';

  @override
  String get map_noNodesWithLocation => 'Няма възли с данни за местоположение.';

  @override
  String get map_nodesNeedGps =>
      'Възлагат се възлозите да споделят техните GPS координати,\nза да се появят на картата.';

  @override
  String map_nodesCount(int count) {
    return 'Нодове: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Ключове: $count';
  }

  @override
  String get map_chat => 'Чат';

  @override
  String get map_repeater => 'Повтарящ се';

  @override
  String get map_room => 'Стая';

  @override
  String get map_sensor => 'Датчик';

  @override
  String get map_pinDm => 'Задържане (DM)';

  @override
  String get map_pinPrivate => 'Задържане (Приватно)';

  @override
  String get map_pinPublic => 'Публичен ключ';

  @override
  String get map_lastSeen => 'Последна видяна';

  @override
  String get map_disconnectConfirm =>
      'Сигурни ли сте, че искате да се откъснете от това устройство?';

  @override
  String get map_from => 'От';

  @override
  String get map_source => 'Източник';

  @override
  String get map_flags => 'Флаг';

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
  String get map_shareMarkerHere => 'Споделете маркер тук';

  @override
  String get map_setAsMyLocation => 'Задайте като моя местоположение';

  @override
  String get map_pinLabel => 'Етикетиране на пин';

  @override
  String get map_label => 'Етикет';

  @override
  String get map_pointOfInterest => 'Точка на интерес';

  @override
  String get map_sendToContact => 'Изпрати на контакт';

  @override
  String get map_sendToChannel => 'Изпрати в канала';

  @override
  String get map_noChannelsAvailable => 'Няма налични канали';

  @override
  String get map_publicLocationShare => 'Споделяне на публично място';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Ще споделите местоположение в $channelLabel. Този канал е публичен и всеки с PSK може да го види.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Свържете се с устройство, за да споделите маркери.';

  @override
  String get map_filterNodes => 'Филтрирайте възли';

  @override
  String get map_nodeTypes => 'Типове възли';

  @override
  String get map_chatNodes => 'Възли на чата';

  @override
  String get map_repeaters => 'Повторители';

  @override
  String get map_otherNodes => 'Други възли';

  @override
  String get map_showOverlaps => 'Покриване на ключа на повтаряча';

  @override
  String get map_alwaysShowNames => 'Always show names';

  @override
  String get map_keyPrefix => 'Префикс на ключа';

  @override
  String get map_filterByKeyPrefix => 'Филтрирайте по префикс на ключ';

  @override
  String get map_publicKeyPrefix => 'Префикс на публичен ключ';

  @override
  String get map_markers => 'Маркери';

  @override
  String get map_showSharedMarkers => 'Покажи споделени маркери';

  @override
  String get map_showGuessedLocations =>
      'Покажете местоположенията на предположените възли.';

  @override
  String get map_showDiscoveryContacts => 'Покажи контакти за откриване';

  @override
  String get map_guessedLocation => 'Предполагано местоположение';

  @override
  String get map_lastSeenTime => 'Последна видяна дата';

  @override
  String get map_sharedPin => 'Споделено копие';

  @override
  String get map_sharedAt => 'Споделено';

  @override
  String get map_joinRoom => 'Присъедини се към стаята';

  @override
  String get map_manageRepeater => 'Управление на Повтарящ се Елемент';

  @override
  String get map_tapToAdd =>
      'Натиснете върху възлите, за да ги добавите към пътя.';

  @override
  String get map_runTrace => 'Изпълни Път на Следване';

  @override
  String get map_runTraceWithReturnPath => 'Върни се по същия път.';

  @override
  String get map_removeLast => 'Премахни Последно';

  @override
  String get map_pathTraceCancelled => 'Отменен е следването на пътя.';

  @override
  String get mapCache_title => 'Кеш на офлайн карти';

  @override
  String get mapCache_selectAreaFirst => 'Изберете област за кеширане първа';

  @override
  String get mapCache_noTilesToDownload =>
      'Няма плочки за изтегляне за тази област.';

  @override
  String get mapCache_downloadTilesTitle => 'Изтегли плочки';

  @override
  String mapCache_downloadTilesPrompt(int count) {
    return 'Изтегли $count плочки за офлайн употреба?';
  }

  @override
  String get mapCache_downloadAction => 'Изтегли';

  @override
  String mapCache_cachedTiles(int count) {
    return 'Кеширани $count плочки';
  }

  @override
  String mapCache_cachedTilesWithFailed(int downloaded, int failed) {
    return 'Запазени $downloaded плочки ($failed неуспешни)';
  }

  @override
  String get mapCache_clearOfflineCacheTitle => 'Изчисти офлайн кеша';

  @override
  String get mapCache_clearOfflineCachePrompt =>
      'Премахнете всички кеширани плочки на картата?';

  @override
  String get mapCache_offlineCacheCleared =>
      'Кешът на устройството е изчистен.';

  @override
  String get mapCache_noAreaSelected => 'Няма избрана област';

  @override
  String get mapCache_cacheArea => 'Област с кеш';

  @override
  String get mapCache_useCurrentView => 'Използвайте текущия изглед';

  @override
  String get mapCache_zoomRange => 'Обхват на увеличението';

  @override
  String mapCache_estimatedTiles(int count) {
    return 'Очаквани плочки: $count';
  }

  @override
  String mapCache_downloadedTiles(int completed, int total) {
    return 'Изтеглено $completed / $total';
  }

  @override
  String get mapCache_downloadTilesButton => 'Изтегли Плочки';

  @override
  String get mapCache_clearCacheButton => 'Изчисти кеша';

  @override
  String mapCache_failedDownloads(int count) {
    return 'Неуспешни изтегляния: $count';
  }

  @override
  String mapCache_boundsLabel(
    String north,
    String south,
    String east,
    String west,
  ) {
    return 'Север $north, Юг $south, Изток $east, Запад $west';
  }

  @override
  String get time_justNow => 'Сега';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes минути преди';
  }

  @override
  String time_hoursAgo(int hours) {
    return '$hours часа преди';
  }

  @override
  String time_daysAgo(int days) {
    return '$days дни преди';
  }

  @override
  String get time_hour => 'час';

  @override
  String get time_hours => 'часове';

  @override
  String get time_day => 'ден';

  @override
  String get time_days => 'дни';

  @override
  String get time_week => 'седмица';

  @override
  String get time_weeks => 'секти';

  @override
  String get time_month => 'месец';

  @override
  String get time_months => 'месеци';

  @override
  String get time_minutes => 'минути';

  @override
  String get time_allTime => 'Всичко време';

  @override
  String get dialog_disconnect => 'Прекъсни';

  @override
  String get dialog_disconnectConfirm =>
      'Сигурни ли сте, че искате да се откъснете от това устройство?';

  @override
  String get login_repeaterLogin => 'Повторител Вход';

  @override
  String get login_roomLogin => 'Вход в стаята';

  @override
  String get login_password => 'Парола';

  @override
  String get login_enterPassword => 'Въведете парола';

  @override
  String get login_savePassword => 'Запази парола';

  @override
  String get login_savePasswordSubtitle =>
      'Паролата ще бъде съхранена сигурно на това устройство.';

  @override
  String get login_repeaterDescription =>
      'Въведете паролата на репитера, за да получите достъп до настройките и статуса.';

  @override
  String get login_roomDescription =>
      'Въведете паролата на стаята, за да получите достъп до настройките и статуса.';

  @override
  String get login_routing => 'Маршрутизиране';

  @override
  String get login_routingMode => 'Режим на маршрутизиране';

  @override
  String get login_autoUseSavedPath => 'Автоматично (използвай запазения път)';

  @override
  String get login_forceFloodMode => 'Принуди режим на наводняване';

  @override
  String get login_managePaths => 'Управление на пътища';

  @override
  String get login_login => 'Вход';

  @override
  String login_attempt(int current, int max) {
    return 'Опитвате $current/$max';
  }

  @override
  String login_failed(String error) {
    return 'Входът не беше успешен: $error';
  }

  @override
  String get login_failedMessage =>
      'Входът не беше успешен. Или паролата е грешна, или повторителят е недостъпен.';

  @override
  String get common_reload => 'Презареди';

  @override
  String get common_clear => 'Изчисти';

  @override
  String path_currentPath(String path) {
    return 'Текущ път: $path';
  }

  @override
  String path_usingHopsPath(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hops',
      one: 'hop',
    );
    return 'Използване на $count $_temp0 път';
  }

  @override
  String get path_enterCustomPath => 'Въведете персонализиран път';

  @override
  String get path_currentPathLabel => 'Текущ път';

  @override
  String get path_suggestedRoute => 'Suggested route (shortest heard)';

  @override
  String get path_searchRepeaters => 'Search repeaters';

  @override
  String get path_hexPrefixInstructions =>
      'Въведете 2-символни шестнадесетични префикси за всеки хоп, разделени с кама.';

  @override
  String get path_hexPrefixExample =>
      'A1,F2,3C (всяка нода използва първия байт от публичния си ключ)';

  @override
  String get path_labelHexPrefixes => 'Пътеки (шестнадесетични префикси)';

  @override
  String get path_helperMaxHops =>
      'Максимум 64 скока. Всеки префикс е 2 шестнадесетични знака (1 байт).';

  @override
  String get path_selectFromContacts => 'Изберете от контакти:';

  @override
  String get path_noRepeatersFound =>
      'Няма намерени репетитори или сървъри на стаи.';

  @override
  String get path_customPathsRequire =>
      'Персонализираните пътища изискват междинни скокове, които могат да препращат съобщения.';

  @override
  String path_invalidHexPrefixes(String prefixes) {
    return 'Невалидни шестнадесетични префикси: $prefixes';
  }

  @override
  String get path_tooLong =>
      'Пътят е твърде дълъг. Максимум 64 скока са разрешени.';

  @override
  String get path_setPath => 'Задайте път';

  @override
  String get repeater_management => 'Управление на повторители';

  @override
  String get room_management => 'Управление на сървъра за стая';

  @override
  String get repeater_guest => 'Информация за ретранслаторите';

  @override
  String get room_guest => 'Информация за сървъра на стаята';

  @override
  String get repeater_managementTools => 'Инструменти за управление';

  @override
  String get repeater_guestTools => 'Инструменти за гости';

  @override
  String get repeater_status => 'Статус';

  @override
  String get repeater_statusSubtitle =>
      'Прегледайте статуса, статистиката и съседните устройства.';

  @override
  String get repeater_telemetry => 'Телеметрия';

  @override
  String get repeater_telemetrySubtitle =>
      'Прегледайте телеметрията на сензорите и системните статистики';

  @override
  String get repeater_cli => 'Команден ред (CLI)';

  @override
  String get repeater_cliSubtitle => 'Изпрати команди към ретранслатора';

  @override
  String get repeater_neighbors => 'Съседи';

  @override
  String get repeater_neighborsSubtitle =>
      'Преглед на съседни възли с нулев скок.';

  @override
  String get repeater_settings => 'Настройки';

  @override
  String get repeater_settingsSubtitle =>
      'Конфигурирайте параметрите на репитера';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Синхронизиране на часовника след влизане';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Автоматично изпращайте съобщение \"синхронизиране на часовника\" след успешно влизане.';

  @override
  String get repeater_statusTitle => 'Статус на повтарянето';

  @override
  String get repeater_routingMode => 'Режим на маршрутизиране';

  @override
  String get repeater_autoUseSavedPath =>
      'Автоматично (използвай запазения път)';

  @override
  String get repeater_forceFloodMode => 'Принуди режим на наводняване';

  @override
  String get repeater_pathManagement => 'Управление на пътища';

  @override
  String get repeater_refresh => 'Презареди';

  @override
  String get repeater_statusRequestTimeout =>
      'Заявката за статус премина прекалено дълго.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Грешка при зареждане на статуса: $error';
  }

  @override
  String get repeater_systemInformation => 'Информация за системата';

  @override
  String get repeater_battery => 'Батерия';

  @override
  String get repeater_clockAtLogin => 'Часовник (при влизане)';

  @override
  String get repeater_uptime => 'Наличност';

  @override
  String get repeater_queueLength => 'Дължина на опашката';

  @override
  String get repeater_debugFlags => 'Контролни точки за отстраняване на грешки';

  @override
  String get repeater_radioStatistics => 'Статистика на радиостанциите';

  @override
  String get repeater_lastRssi => 'Последна RSSI';

  @override
  String get repeater_lastSnr => 'Последна SNR';

  @override
  String get repeater_noiseFloor => 'Ниво на шум';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_chanUtil => 'Използване на канала';

  @override
  String get repeater_packetStatistics => 'Статистика на пакетите';

  @override
  String get repeater_sent => 'Изпратено';

  @override
  String get repeater_received => 'Получено';

  @override
  String get repeater_duplicates => 'Дубликати';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days дни $hoursч $minutesм $secondsс';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Общо: $total, Наводнение: $flood, Директно: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Общо: $total, Наводнение: $flood, Директно: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Поливане: $flood, Директен: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Общо: $total';
  }

  @override
  String get repeater_settingsTitle => 'Настройки на повтарящия се елемент';

  @override
  String get repeater_basicSettings => 'Основни настройки';

  @override
  String get repeater_repeaterName => 'Име на повтарящ се елемент';

  @override
  String get repeater_repeaterNameHelper =>
      'Показване на името на този репитер';

  @override
  String get repeater_adminPassword => 'Парола на администратора';

  @override
  String get repeater_adminPasswordHelper => 'Пълен достъпен парола';

  @override
  String get repeater_guestPassword => 'Парола на гост';

  @override
  String get repeater_guestPasswordHelper => 'Достъп с ограничен достъп';

  @override
  String get repeater_radioSettings => 'Настройки на радиостанцията';

  @override
  String get repeater_frequencyMhz => 'Честота (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Power';

  @override
  String get repeater_txPowerHelper => '1-30 dBm';

  @override
  String get repeater_bandwidth => 'Ширина на честотния спектър';

  @override
  String get repeater_spreadingFactor => 'Фактор на разпространение';

  @override
  String get repeater_codingRate => 'Такса за кодиране';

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
  String get repeater_locationSettings => 'Настройки на местоположението';

  @override
  String get repeater_latitude => 'Широчина';

  @override
  String get repeater_latitudeHelper => 'Десетични градуси (напр. 37.7749)';

  @override
  String get repeater_longitude => 'Дължина';

  @override
  String get repeater_longitudeHelper =>
      'Градуси с десетични знаци (напр. -122.4194)';

  @override
  String get repeater_features => 'Характеристики';

  @override
  String get repeater_packetForwarding => 'Пренасочване на пакети';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Активирайте репитера, за да препращате пакети.';

  @override
  String get repeater_guestAccess => 'Достъп за Гост';

  @override
  String get repeater_guestAccessSubtitle => 'Разрешете самочетене за гости';

  @override
  String get repeater_privacyMode => 'Режим на поверителност';

  @override
  String get repeater_privacyModeSubtitle =>
      'Скриване на име/местоположение в рекламите';

  @override
  String get repeater_advertisementSettings => 'Настройки на рекламите';

  @override
  String get repeater_localAdvertInterval => 'Местен Рекламен Интервал';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes минути';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Интервал на рекламата за наводнения';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours часа';
  }

  @override
  String get repeater_encryptedAdvertInterval => 'Криптиран Рекламен Интервал';

  @override
  String get repeater_dangerZone =>
      'Опасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно';

  @override
  String get repeater_rebootRepeater => 'БеРестартирай Репитер';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Рестартирайте ретранслатора.';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Сигурни ли сте, че искате да рестартирате този репитер?';

  @override
  String get repeater_regenerateIdentityKey =>
      'Генериране на Ключ за Идентичност';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Генериране на нова двойка публичен/частен ключ';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'БеТова ще генерира нова идентичност за репитера. Продължете?';

  @override
  String get repeater_eraseFileSystem => 'Изтрий Файлова Система';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Форматирайте файла на репитера';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'ВНИМАНИЕ: Това ще изтрие всички данни от репетитора. Това не може да бъде отменено!';

  @override
  String get repeater_eraseSerialOnly =>
      'Изтриването е достъпно само през серийния терминал.';

  @override
  String repeater_commandSent(String command) {
    return 'Командата е изпратена: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Грешка при изпращане на командата: $error';
  }

  @override
  String get repeater_confirm => 'БеПотвърди';

  @override
  String get repeater_settingsSaved => 'Настройките са запазени успешно.';

  @override
  String get repeater_rxGain => 'Увеличен коефициент на възвръщаемост (RX)';

  @override
  String get repeater_rxGainHelper =>
      'По-висока чувствителност, по-голям ток (само за SX1262/SX1268)';

  @override
  String get repeater_refreshRxGain =>
      'Възстановете повишената ефективност на RX';

  @override
  String get repeater_multiAcks => 'Множество потвърждения';

  @override
  String get repeater_multiAcksSubtitle =>
      'Признавайте съобщения по множество канали за по-добро доставяне.';

  @override
  String get repeater_refreshMultiAcks => 'Обновете множество потвърждения';

  @override
  String get repeater_networkHealth => 'Състояние на мрежата';

  @override
  String get repeater_loopDetect => 'Откриване на цикли';

  @override
  String get repeater_loopDetectHelper =>
      'Изпратете пакети, които изглеждат като цикли в маршрутизацията.';

  @override
  String get repeater_loopDetectOff => 'Изключено';

  @override
  String get repeater_loopDetectMinimal => 'Минимален';

  @override
  String get repeater_loopDetectModerate => 'Умерен';

  @override
  String get repeater_loopDetectStrict => 'Строг';

  @override
  String get repeater_dutyCycle => 'Цикъл на работа/почивка';

  @override
  String get repeater_dutyCycleHelper =>
      'Максимален процент на използване на времето на въздуха';

  @override
  String repeater_dutyCyclePercent(int percent) {
    return '$percent%';
  }

  @override
  String get repeater_ownerInfo => 'Информация за оператора';

  @override
  String get repeater_ownerInfoHelper => 'Публични метаданни за този репитер';

  @override
  String get repeater_refreshOwnerInfo => 'Обновете информацията за оператора';

  @override
  String get repeater_floodMax => 'Максимален брой скачания при наводнение';

  @override
  String get repeater_floodMaxHelper =>
      'Максималният брой пакети, които един поток може да пренесе (0-64)';

  @override
  String get repeater_advancedSettings => 'Напреднал';

  @override
  String get repeater_advancedSettingsSubtitle =>
      'Регулаторни копчета за опитни оператори';

  @override
  String get repeater_pathHashMode => 'Режим за хеширане на пътища';

  @override
  String get repeater_pathHashModeHelper =>
      'Байтовете, използвани за кодиране на идентификатора на този репитер в таговете за откриване на потоци/цикли, са: 0=1 байт (256 идентификатора, до 64 скача), 1=2 байта (65 000 идентификатора, до 32 скача), 2=3 байта (16 милиона идентификатора, до 21 скача). Версии 1.13 и по-стари версии на фърмуера използват многобайтови пътища – само след като мрежата е актуализирана до версия 1.14 или по-нова.';

  @override
  String get repeater_txDelay => 'Забавяне на проекта \"Flood TX\"';

  @override
  String get repeater_txDelayHelper =>
      'Предавайте разстоянието между пакетите за трафик при наводнения, като множител на времето за пренос на пакета (0-2, по подразбиране 0.5). По-висока стойност означава по-малко сблъсъци, но по-бавно предаване.';

  @override
  String get repeater_directTxDelay => 'Директно забавяне на сигнала';

  @override
  String get repeater_directTxDelayHelper =>
      'Предаване на интервали за директен (не-масивен) трафик, като множител на времето за пренос на пакета (0-2, по подразбиране 0.3).';

  @override
  String get repeater_intThresh => 'Праг на интерференция';

  @override
  String get repeater_intThreshHelper =>
      'Прагът е зададен на нивото на шума на радиото, така че да отхвърля смущения, които са над този праг. 0 – изключва; активирайте само, ако забележите грешки в шумна честотна лента.';

  @override
  String get repeater_agcResetInterval => 'Интервал за рестартиране на AGC';

  @override
  String get repeater_agcResetIntervalHelper =>
      'Колко често да се рестартира автоматичната настройка на усилването, за да се възстанови от състояние, в което усилването е блокирано. Времето за рестартиране е няколко секунди, като се определя като кратна на 4. 0 деактивира периодичното рестартиране.';

  @override
  String get repeater_actionsTitle => 'Действия';

  @override
  String get repeater_sendAdvert => 'Изпратете реклама за навод';

  @override
  String get repeater_sendAdvertSubtitle =>
      'Публикувайте реклама за навод в мрежата.';

  @override
  String get repeater_sendAdvertZeroHop =>
      'Изпратете реклама без преминаване през други системи';

  @override
  String get repeater_sendAdvertZeroHopSubtitle =>
      'Публикувайте реклама, която достига до целевата аудитория само чрез директно разпространение (без използване на посредници).';

  @override
  String get repeater_clockSync => 'Синхронизиране на часовника сега';

  @override
  String get repeater_clockSyncSubtitle =>
      'Настройте времето на телефона си да съвпада с времето на репитера.';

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
      'Настройки запаметени – рестартирайте ретранслатора, за да ги приложите.';

  @override
  String repeater_settingsPartialFailure(String failures) {
    return 'Някои настройки не успяха: $failures';
  }

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Грешка при запазване на настройките: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Обнови Основни Настройки';

  @override
  String get repeater_refreshRadioSettings =>
      'Обнови настройките на радиопредавателите';

  @override
  String get repeater_refreshTxPower => 'Обнови TX захранване';

  @override
  String get repeater_refreshPacketForwarding => 'Обнови пакетно пренасочване';

  @override
  String get repeater_refreshGuestAccess => 'Обнови достъп за гости';

  @override
  String get repeater_refreshPrivacyMode => 'Обнови Режим на поверителност';

  @override
  String repeater_refreshed(String label) {
    return '$label е обновено';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Грешка при обновяване на $label';
  }

  @override
  String get repeater_cliTitle => 'Повторител CLI';

  @override
  String get repeater_debugNextCommand => 'Поправи Следваща Команда';

  @override
  String get repeater_commandHelp => 'Помощ';

  @override
  String get repeater_clearHistory => 'Изчисти История';

  @override
  String get repeater_noCommandsSent => 'Няма изпратени команди засега.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Въведете команда по-долу или използвайте бързи команди';

  @override
  String get repeater_enterCommandHint => 'Въведете команда...';

  @override
  String get repeater_previousCommand => 'Предходна команда';

  @override
  String get repeater_nextCommand => 'Следваща команда';

  @override
  String get repeater_enterCommandFirst => 'Въведете първо команда.';

  @override
  String get repeater_cliCommandFrameTitle => 'Рамка за команда CLI';

  @override
  String repeater_cliCommandError(String error) {
    return 'Грешка: $error';
  }

  @override
  String repeater_cliCommandTimeout(String seconds) {
    return 'Command timed out after $seconds seconds';
  }

  @override
  String get repeater_cliQuickGetName => 'Получи име';

  @override
  String get repeater_cliQuickGetRadio => 'Получи радио';

  @override
  String get repeater_cliQuickGetTx => 'Получи TX';

  @override
  String get repeater_cliQuickNeighbors => 'Съседи';

  @override
  String get repeater_cliQuickVersion => 'Версия';

  @override
  String get repeater_cliQuickAdvertise => 'Рекламирай';

  @override
  String get repeater_cliQuickClock => 'Часовник';

  @override
  String get repeater_cliQuickClockSync => 'Синхронизация на часовника';

  @override
  String get repeater_cliQuickDiscovery => 'Открий Съседи';

  @override
  String get repeater_cliHelpAdvert => 'Изпраща рекламен пакет';

  @override
  String get repeater_cliHelpReboot =>
      'Рестартира устройството. (Забележка, може да получите \'Timeout\', което е нормално)';

  @override
  String get repeater_cliHelpClock =>
      'Показва текущото време според часовника на всяко устройство.';

  @override
  String get repeater_cliHelpPassword =>
      'Задава се нова администраторска парола за устройството.';

  @override
  String get repeater_cliHelpVersion =>
      'Показва версията на устройството и датата на компилация на фърмуера.';

  @override
  String get repeater_cliHelpClearStats =>
      'Рестартира различни статистики броячи до нула.';

  @override
  String get repeater_cliHelpSetAf => 'Задава времето на фактора.';

  @override
  String get repeater_cliHelpSetTx =>
      'Задава се мощността на предаване на LoRa в dBm (отчитане спрямо референтно ниво).';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Активира или деактивира ролята на репитера за този възел.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Сървър на стаята) Ако е \"включено\", тогава влизането с празен парола ще бъде разрешено, но не може да публикува в стаята (само четене).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Задава максималния брой хопове на входящ пакет за заливване (ако >= max, пакетът не се предава).';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Задава праг на интерференцията (в dB). По подразбиране е 14. Задайте на 0, за да деактивирате откриването на интерференция на каналите.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Задава интервала за рестартиране на Автоматичния контролер за усилване. Задайте на 0, за да го деактивирате.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Активира или деактивира функцията \'двойни ACKs\'.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Задава интервала на таймера в минути за изпращане на локален (безпроблемен) рекламен пакет. Задайте на 0, за да го деактивирате.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Задава интервала на таймера в часове за изпращане на пакет с реклама за наводнение. Задайте на 0, за да го деактивирате.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Задава/обновява паролата на гост. (за повторители, гостите могат да изпращат заявката \"Get Stats\")';

  @override
  String get repeater_cliHelpSetName => 'Задава име на обявата.';

  @override
  String get repeater_cliHelpSetLat =>
      'Задава географска ширина на картата с реклами (в десетими градуси).';

  @override
  String get repeater_cliHelpSetLon =>
      'Задава обхвата на дължина на картата на рекламата. (десетими градуса)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Задава напълно нови радио параметри и ги запазва в предпочитанията. Изисква команда \"рестарт\", за да бъдат приложени.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Зададени (експериментални) основи (трябва да е > 1 за ефект) за прилагане на леко забавяне на получените пакети, базирано на силата на сигнала/резултата. Задайте на 0, за да го деактивирате.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Задава фактор, умножен по времето на въздух за пакет в режим на наводнение и с рандомизирана система за слотове, за да забави предаването му (за да намали вероятността от сблъсъци).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Същото като txdelay, но за прилагане на случайна забавяне при препращането на пакети в директен режим.';

  @override
  String get repeater_cliHelpSetBridgeEnabled =>
      'Активиране/Деактивиране на мост.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Задайте забавяне преди преизпращане на пакети.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Изберете дали мостът ще предава препратени пакети или получени пакети.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Задайте скоростта на предаване за RS232 мостовете.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Задайте тайна за мостовете на EspNow.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Задава персонализиран коефициент за коригиране на отчетеното напрежение на батерията (поддържа се само на избрани дъски).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Задава временни радио параметри за посочения брой минути, връщайки се към оригиналните радио параметри след това. (не се запазва в предпочитанията).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Променя ACL. Премахва съответстващия запис (по префикс на pubkey), ако \"permissions\" е нула. Добавя нов запис, ако pubkey-hex е с пълна дължина и не е в ACL. Актуализира запис, съответстващ на префикса на pubkey. Битовете за разрешения варират според ролята на firmware, но долните 2 бита са: 0 (Гост), 1 (Само четене), 2 (Четене и писане), 3 (Администратор).';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Получава тип мост none, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Започва записване на пакети във файловата система.';

  @override
  String get repeater_cliHelpLogStop =>
      'Спира записването на пакети във файловата система.';

  @override
  String get repeater_cliHelpLogErase =>
      'Изтрива логовете от пакета от файловата система.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Показва списък с други възли на репитер, чути чрез нулев хоп реклами. Всяка линия е id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Премахва първия съвпадащ запис (по префикси на pubkey (hex)) от списъка с съседи.';

  @override
  String get repeater_cliHelpRegion =>
      '(сериен режим) Изброява всички дефинирани региони и текущите разрешения за наводнения.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'Забележка: това е специално многокомандно извикване. Всяка следваща команда е име на регион (отстъпен с интервали, за да се покаже йерархията, с минимум един интервал). Завършва се чрез изпращане на празен ред/команда.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Търси регион с даден префикс на име (или \"\" за глобалния обхват). Отговаря с \"-> region-name (parent-name) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Добавя или актуализира дефиниция на регион с дадено име.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Премахва дефиниция на регион с дадено име. (трябва да съвпада точно и да няма подрегиони)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Задава \'Потоп\' разрешение за посочената област. (\'\' за глобалния/стария обхват)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Премахва разрешението \"F\"лоуд за посочената област. (ЗАБЕЛЕЖКА: в момента не се препоръчва да се използва на глобалното/старото ниво!! )';

  @override
  String get repeater_cliHelpRegionHome =>
      'Отговаря с текущия \'home\' регион. (Забележка: не е приложена никъде, запазена за бъдещи нужди).';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Задава \'домашно\' региона.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Запазва списъка/картата с региони в съхранение.';

  @override
  String get repeater_cliHelpGps =>
      'Показва статуса на GPS. Когато GPS е изключен, отговаря само с \"off\", ако е включен отговаря с \"on\", статус, fix, брой на сателити.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Включва/Изключва GPS захранването.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Синхронизира времето на възела с GPS часовника.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Задава координатите на нодата по GPS и запазва предпочитанията.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Предоставя конфигурацията на рекламата за местоположението на възела:\n- none: не включвайте местоположението в рекламите\n- share: споделяйте gps местоположението (от SensorManager)\n- prefs: рекламирайте местоположението, съхранено в предпочитанията';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Задава конфигурация на обявите за местоположение.';

  @override
  String get repeater_commandsListTitle => 'Списък с команди';

  @override
  String get repeater_commandsListNote =>
      'ЗАБЕЛЕЖКА: за различните команди \"set ...\", също така съществува команда \"get ...\".';

  @override
  String get repeater_general => 'Общо';

  @override
  String get repeater_settingsCategory => 'Настройки';

  @override
  String get repeater_bridge => 'Мост';

  @override
  String get repeater_logging => 'Логване';

  @override
  String get repeater_neighborsRepeaterOnly => 'Съседи (Само за повтаряне)';

  @override
  String get repeater_regionManagementRepeaterOnly =>
      'Управление на региони (Само за повтарящ се канал)';

  @override
  String get repeater_regionNote =>
      'Регионните команди са въведени, за да управляват дефинициите и разрешенията на регионите.';

  @override
  String get repeater_gpsManagement => 'Управление на GPS';

  @override
  String get repeater_gpsNote =>
      'GPS командата е въведена, за да управлява теми, свързани с местоположението.';

  @override
  String get repeater_getCategory => 'Получете стойности';

  @override
  String get repeater_powerMgmt => 'Управление на енергията';

  @override
  String get repeater_sensors => 'Датчици';

  @override
  String get repeater_cliHelpPowerOff =>
      'Изключва устройството. (не се очаква отговор)';

  @override
  String get repeater_cliHelpClkReboot =>
      'Възстановява часовника до известна историческа дата и рестартира устройството.';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Изпраща реклама, която достига само до съседни устройства (само до съседни мрежи).';

  @override
  String get repeater_cliHelpStartOta =>
      'Стартира актуализация на фърмуера чрез въздушното, на всички поддържани платки.';

  @override
  String get repeater_cliHelpTime =>
      'Задава времето на устройството към зададените секунди от началото на Unix ерата. Времето не може да се върне назад.';

  @override
  String get repeater_cliHelpBoard =>
      'Показва производителя на платката / идентификатора на хардуера.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Изпраща заявка за откриване на съседни възли. (Само за устройства тип репитер)';

  @override
  String get repeater_cliHelpPowersaving =>
      'Показва дали режимът за пестене на енергия е активиран или деактивиран.';

  @override
  String get repeater_cliHelpPowersavingOnOff =>
      'Активира или деактивира режима за пестене на енергия (ако е поддържан).';

  @override
  String get repeater_cliHelpErase =>
      '(Само за серийни устройства) Форматира файловата система на устройството. Изтрива всички настройки и контакти.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Задава максимално допустимия процент на използване на времето за предаване (от 1 до 100 процента). Вътрешно коригира фактора за времето на предаване.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      '(Само за серийни номера) Заменя личната част от ключа за идентификация на устройството. Необходимо е да се рестартира устройството, за да се приложи. Генерира нов публичен ключ.';

  @override
  String get repeater_cliHelpSetRadioRxGain =>
      '(Само за SX126x) Превключва усиления на приемния сигнал (RX gain) за подобрена чувствителност при по-високо потребление на ток.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Задава низовете с информация за контакт на собственика, които са включени в рекламите. Използвайте \'|\' за нови редове.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Задава режима за хеширане на пътищата. 0 = за стари системи, 1 = за стандартни системи, 2 = за строги системи. Влияе върху начина, по който се съпоставят маршрутите.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Задава чувствителността за откриване на цикли в маршрутизацията: изключена, минимална, умерена или строга.';

  @override
  String get repeater_cliHelpSetFreq =>
      '(Само за серийно управление) Бързо задава само честотата. Необходимо е рестартиране. Препоръчително е да се използват настройките за \"радио\", за да се зададат всички параметри.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      '(Само за моста ESPNow) Определя WiFi канала (от 1 до 14), използван от моста.';

  @override
  String get repeater_cliHelpGetName => 'Показва зададеното име на възела.';

  @override
  String get repeater_cliHelpGetRole =>
      'Показва ролята на фърмуера (например, репитер, сървър за стая и т.н.).';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Показва публичния ключ на устройството.';

  @override
  String get repeater_cliHelpGetPrvKey =>
      '(Само за серийния номер) Показва личната ключа на устройството. Трябва да се третира като тайна.';

  @override
  String get repeater_cliHelpGetRepeat =>
      'Показва дали функцията за пренасочване на пакети (ролята на репитер) е активирана или деактивирана.';

  @override
  String get repeater_cliHelpGetTx => 'Показва текущата мощност на TX в dBm.';

  @override
  String get repeater_cliHelpGetFreq => 'Показва зададената честота в MHz.';

  @override
  String get repeater_cliHelpGetRadio =>
      'Показва пълните радио параметри: честота, ширина на честотния обхват, фактор на разпространение, скорост на кодиране.';

  @override
  String get repeater_cliHelpGetRadioRxGain =>
      '(Само за SX126x) Показва състоянието на усиления сигнал на RX.';

  @override
  String get repeater_cliHelpGetAf =>
      'Показва текущия коефициент на въздействие върху въздуха.';

  @override
  String get repeater_cliHelpGetDutyCycle =>
      'Показва текущия допустим цикъл на работа като процент.';

  @override
  String get repeater_cliHelpGetIntThresh =>
      'Показва прага на интерференцията на канала в децибели (dB).';

  @override
  String get repeater_cliHelpGetAgcResetInterval =>
      'Показва интервала за рестартиране на AGC в секунди.';

  @override
  String get repeater_cliHelpGetMultiAcks =>
      'Показва дали режимът \"двоен ACK\" е активиран (1) или деактивиран (0).';

  @override
  String get repeater_cliHelpGetAllowReadOnly =>
      'Показва дали е разрешено само четене за гостите.';

  @override
  String get repeater_cliHelpGetAdvertInterval =>
      'Показва времето на рекламата в минути.';

  @override
  String get repeater_cliHelpGetFloodAdvertInterval =>
      'Показва интервала на рекламата за навод в часове.';

  @override
  String get repeater_cliHelpGetGuestPassword =>
      'Показва зададения парол за гост.';

  @override
  String get repeater_cliHelpGetLat => 'Показва зададената географска ширина.';

  @override
  String get repeater_cliHelpGetLon => 'Показва зададената дължина.';

  @override
  String get repeater_cliHelpGetRxDelay =>
      'Показва основната стойност на забавянето на сигнала.';

  @override
  String get repeater_cliHelpGetTxDelay =>
      'Показва коефициента за забавяне при режим на наводняване.';

  @override
  String get repeater_cliHelpGetDirectTxDelay =>
      'Показва коефициента за забавяне при директен режим.';

  @override
  String get repeater_cliHelpGetFloodMax =>
      'Показва максималния брой на повторни наводнения.';

  @override
  String get repeater_cliHelpGetOwnerInfo =>
      'Показва информацията за контакт на собственика.';

  @override
  String get repeater_cliHelpGetPathHashMode =>
      'Показва режима на хеширане на пътя (0/1/2).';

  @override
  String get repeater_cliHelpGetLoopDetect =>
      'Показва чувствителността към откриване на цикли.';

  @override
  String get repeater_cliHelpGetAcl =>
      '(Само за серийни номера) Изброява настройките за контрол на достъпа в репитера.';

  @override
  String get repeater_cliHelpGetBridgeEnabled =>
      'Показва дали мостът е активиран.';

  @override
  String get repeater_cliHelpGetBridgeDelay =>
      'Показва забавянето на моста в милисекунди.';

  @override
  String get repeater_cliHelpGetBridgeSource =>
      'Показва дали мостът изпраща или получава пакети RX или TX.';

  @override
  String get repeater_cliHelpGetBridgeBaud =>
      '(Само за мост RS232) Показва скоростта на предаване на данните на моста.';

  @override
  String get repeater_cliHelpGetBridgeChannel =>
      '(Само за моста ESPNow) Показва канала на WiFi на моста.';

  @override
  String get repeater_cliHelpGetBridgeSecret =>
      '(Само за моста ESPNow) Показва споделения секрет на моста.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      '(Само за NRF52) Показва версията на зареждащия софтуер.';

  @override
  String get repeater_cliHelpGetAdcMultiplier =>
      'Показва множителя на аналоговия-цифров преобразувател (мащабиране на напрежението от батерията).';

  @override
  String get repeater_cliHelpGetPwrMgtSupport =>
      'Описва дали борда на директорите има поддръжка за управление на захранването.';

  @override
  String get repeater_cliHelpGetPwrMgtSource =>
      'Показва текущия източник на захранване: външен или батерия.';

  @override
  String get repeater_cliHelpGetPwrMgtBootReason =>
      'Показва най-скорошните причини за рестартиране и изключване.';

  @override
  String get repeater_cliHelpGetPwrMgtBootMv =>
      'Показва напрежението на батерията при стартиране, измерено в миливолта (mV).';

  @override
  String get repeater_cliHelpSensorGet =>
      'Чете персонализирана настройка на сензор чрез клавиш.';

  @override
  String get repeater_cliHelpSensorSet =>
      'Създава персонализирана настройка за сензор.';

  @override
  String get repeater_cliHelpSensorList =>
      'Показва всички настройки на потребителските сензори, разделени на страници, започвайки от опционален индекс.';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Показва текущия обхват на региона по подразбиране.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Задава обхвата на региона по подразбиране. Използвайте \"<null>\", за да го изчистите.';

  @override
  String get repeater_cliHelpRegionListAllowed =>
      'Списва регионите, които позволяват преминаване на превозни средства при наводнение.';

  @override
  String get repeater_cliHelpRegionListDenied =>
      'Списва региони, които забраняват движението по пътищата при наводнения.';

  @override
  String get repeater_cliHelpStatsPackets =>
      '(Само за серия) Показва статистически данни на ниво пакет.';

  @override
  String get repeater_cliHelpStatsRadio =>
      '(Само за конкретен сериал) Показва радиостатистика.';

  @override
  String get repeater_cliHelpStatsCore =>
      '(Само за серийния номер) Показва основните статистически данни за фърмуера.';

  @override
  String get telemetry_receivedData => 'Получени телеметрични данни';

  @override
  String get telemetry_requestTimeout => 'Заявката за телеметрия е прекъсната.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Грешка при зареждане на телеметрията: $error';
  }

  @override
  String get telemetry_noData => 'Няма налични данни за телеметрията.';

  @override
  String telemetry_channelTitle(int channel) {
    return 'Канал $channel';
  }

  @override
  String get telemetry_batteryLabel => 'Батерия';

  @override
  String get telemetry_voltageLabel => 'Напрежение';

  @override
  String get telemetry_mcuTemperatureLabel => 'Температура на MCU';

  @override
  String get telemetry_temperatureLabel => 'Температура';

  @override
  String get telemetry_currentLabel => 'Текущо';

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
  String get telemetry_digitalInputLabel => 'Цифров вход';

  @override
  String get telemetry_digitalOutputLabel => 'Цифров изход';

  @override
  String get telemetry_analogInputLabel => 'Аналогов вход';

  @override
  String get telemetry_analogOutputLabel => 'Аналогов изход';

  @override
  String get telemetry_genericLabel => 'Общ сензор';

  @override
  String get telemetry_luminosityLabel => 'Осветеност';

  @override
  String get telemetry_presenceLabel => 'Присъствие';

  @override
  String get telemetry_humidityLabel => 'Влажност';

  @override
  String get telemetry_accelerometerLabel => 'Акселерометър';

  @override
  String get telemetry_pressureLabel => 'Налягане';

  @override
  String get telemetry_altitudeLabel => 'Надморска височина';

  @override
  String get telemetry_frequencyLabel => 'Честота';

  @override
  String get telemetry_percentageLabel => 'Процент';

  @override
  String get telemetry_concentrationLabel => 'Концентрация';

  @override
  String get telemetry_powerLabel => 'Мощност';

  @override
  String get telemetry_distanceLabel => 'Разстояние';

  @override
  String get telemetry_energyLabel => 'Енергия';

  @override
  String get telemetry_directionLabel => 'Посока';

  @override
  String get telemetry_timeLabel => 'Време';

  @override
  String get telemetry_gyrometerLabel => 'Жироскоп';

  @override
  String get telemetry_colourLabel => 'Цвят';

  @override
  String get telemetry_gpsLabel => 'GPS';

  @override
  String get telemetry_switchLabel => 'Превключвател';

  @override
  String get telemetry_polylineLabel => 'Полилиния';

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
  String get telemetry_autoFetchQuantity => 'Брой заявки';

  @override
  String get telemetry_error => 'Неуспешно получаване на данни';

  @override
  String get neighbors_receivedData => 'Получени данни за съседи';

  @override
  String get neighbors_requestTimedOut => 'Съседите поискат изтичане на време.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Грешка при зареждане на съседи: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Повторители Съседи';

  @override
  String get neighbors_noData => 'Няма налични данни за съседи.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Неизвестна $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Слушано преди $time.';
  }

  @override
  String get channelPath_title => 'Пътеки пъзел';

  @override
  String get channelPath_viewMap => 'Преглед на картата';

  @override
  String get channelPath_otherObservedPaths => 'Други Наблюдавани Пътища';

  @override
  String get channelPath_repeaterHops => 'Повтарящи се скокове';

  @override
  String get channelPath_noHopDetails =>
      'Детайлите за пакета не са предоставени.';

  @override
  String get channelPath_messageDetails => 'Подробности на съобщението';

  @override
  String get channelPath_senderLabel => 'Изпращач';

  @override
  String get channelPath_timeLabel => 'Време';

  @override
  String get channelPath_repeatsLabel => 'Повтаря';

  @override
  String channelPath_pathLabel(int index) {
    return 'Път $index';
  }

  @override
  String get channelPath_observedLabel => 'Наблюдавано';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Наблюдаван път $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Няма данни за местоположение.';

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
  String get channelPath_unknownPath => 'Неизвестно';

  @override
  String get channelPath_floodPath => 'Поливане';

  @override
  String get channelPath_directPath => 'Директно';

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 от $total скокове';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed от $total скокове';
  }

  @override
  String get channelPath_mapTitle => 'Карта на пътя';

  @override
  String get channelPath_noRepeaterLocations =>
      'Няма налични местоположения на повторителите за този път.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Път $index (Основен)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Пътекино';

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
  String get channelPath_observedPathHeader => 'Наблюдаван път';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Няма налични детайли за този пакет.';

  @override
  String get channelPath_unknownRepeater => 'Неизвестен повторител';

  @override
  String get community_title => 'Общност';

  @override
  String get community_create => 'Създай общност';

  @override
  String get community_createDesc =>
      'Създайте нова общност и я споделете чрез QR код.';

  @override
  String get community_join => 'Присъедини се';

  @override
  String get community_joinTitle => 'Присъедини се към общността';

  @override
  String community_joinConfirmation(String name) {
    return 'Искате ли да се присъедините към общността \"$name\"?';
  }

  @override
  String get community_scanQr => 'Сканирайте QR кода на общността';

  @override
  String get community_scanInstructions =>
      'Насочете камерата към QR код на общността';

  @override
  String get community_showQr => 'Покажи QR код';

  @override
  String get community_publicChannel => 'Обществено общност';

  @override
  String get community_hashtagChannel => 'Хаштаг на общността';

  @override
  String get community_name => 'Име на общността';

  @override
  String get community_enterName => 'Въведете име на общността';

  @override
  String community_created(String name) {
    return 'Общността \"$name\" е създадена';
  }

  @override
  String community_joined(String name) {
    return 'Присъединено общност \"$name\"';
  }

  @override
  String get community_qrTitle => 'Споделяне в общността';

  @override
  String community_qrInstructions(String name) {
    return 'Сканирайте този QR код, за да се присъедините към $name.';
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
      'Хаштаг каналите на общността са достъпни само за членове на общността';

  @override
  String get community_invalidQrCode => 'Невалиден QR код на общността';

  @override
  String get community_alreadyMember => 'Вече съм член';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Вие вече сте член на \"$name\".';
  }

  @override
  String get community_addPublicChannel => 'Добави публичен общностен канал';

  @override
  String get community_addPublicChannelHint =>
      'Автоматично добавете публичния канал за тази общност.';

  @override
  String get community_noCommunities => 'Няма присъединени общности още.';

  @override
  String get community_scanOrCreate =>
      'Сканирайте QR код или създайте общност, за да започнете.';

  @override
  String get community_manageCommunities => 'Управление на общности';

  @override
  String get community_delete => 'Напусни общността';

  @override
  String community_deleteConfirm(String name) {
    return 'Напускате \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Това ще изтрие също $count канал(а) и техните съобщения.';
  }

  @override
  String community_deleted(String name) {
    return 'Остави общността \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Регенерейрай секрет';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Регенерация на секретния ключ за \"$name\"? Всички членове ще трябва да сканират новия QR код, за да продължат комуникацията.';
  }

  @override
  String get community_regenerate => 'Регенерация';

  @override
  String community_secretRegenerated(String name) {
    return 'Секретно презареждане за \"$name\"';
  }

  @override
  String get community_updateSecret => 'Актуализирай тайна';

  @override
  String community_secretUpdated(String name) {
    return 'Секретно обновено за \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Сканьорвайте новия QR код, за да актуализирате секрета за \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Добави общностен хаштаг';

  @override
  String get community_addHashtagChannelDesc =>
      'Добавете хаштаг канал за тази общност';

  @override
  String get community_selectCommunity => 'Изберете общност';

  @override
  String get community_regularHashtag => 'Обикновен хаштаг';

  @override
  String get community_regularHashtagDesc =>
      'Общ хаштаг (всеки може да се присъедини)';

  @override
  String get community_communityHashtag => 'Общностен хаштаг';

  @override
  String get community_communityHashtagDesc => 'Само за членове на общността';

  @override
  String community_forCommunity(String name) {
    return 'За $name';
  }

  @override
  String get listFilter_tooltip => 'Филтрирайте и сортирайте';

  @override
  String get listFilter_sortBy => 'Сортирай по';

  @override
  String get listFilter_latestMessages => 'Последни съобщения';

  @override
  String get listFilter_heardRecently => 'Слушано е наскоро';

  @override
  String get listFilter_az => 'А-Я';

  @override
  String get listFilter_filters => 'Филтри';

  @override
  String get listFilter_all => 'Всички';

  @override
  String get listFilter_favorites => 'Любими';

  @override
  String get listFilter_addToFavorites => 'Добави към любими';

  @override
  String get listFilter_removeFromFavorites => 'Премахване от списъка с любими';

  @override
  String get listFilter_users => 'Потребители';

  @override
  String get listFilter_repeaters => 'Повторители';

  @override
  String get listFilter_roomServers => 'Сървъри на стая';

  @override
  String get listFilter_sensors => 'Sensors';

  @override
  String get listFilter_unreadOnly => 'Само непрочетените';

  @override
  String get listFilter_newGroup => 'Нова група';

  @override
  String get pathTrace_you => 'Вие';

  @override
  String get pathTrace_failed => 'Пътят за проследяване не успя.';

  @override
  String get pathTrace_notAvailable => 'Пътека за проследяване не е достъпна.';

  @override
  String get pathTrace_refreshTooltip => 'Обнови Path Trace.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Един или повече от хмелите липсва местоположение!';

  @override
  String get pathTrace_clearTooltip => 'Изчисти пътя';

  @override
  String get losSelectStartEnd => 'Изберете начални и крайни възли за LOS.';

  @override
  String losRunFailed(String error) {
    return 'Проверката на пряката видимост е неуспешна: $error';
  }

  @override
  String get losClearAllPoints => 'Изчистете всички точки';

  @override
  String get losRunToViewElevationProfile =>
      'Стартирайте LOS, за да видите профила на надморската височина';

  @override
  String get losMenuTitle => 'LOS меню';

  @override
  String get losMenuSubtitle =>
      'Докоснете възли или натиснете продължително карта за персонализирани точки';

  @override
  String get losShowDisplayNodes => 'Показване на възли на дисплея';

  @override
  String get losCustomPoints => 'Персонализирани точки';

  @override
  String losCustomPointLabel(int index) {
    return 'Персонализирано $index';
  }

  @override
  String get losPointA => 'Точка А';

  @override
  String get losPointB => 'Точка Б';

  @override
  String losAntennaA(String value, String unit) {
    return 'Антена A: $value $unit';
  }

  @override
  String losAntennaB(String value, String unit) {
    return 'Антена B: $value $unit';
  }

  @override
  String get losRun => 'Стартирайте LOS';

  @override
  String get losNoElevationData => 'Няма данни за надморска височина';

  @override
  String losProfileClear(
    String distance,
    String distanceUnit,
    String clearance,
    String heightUnit,
  ) {
    return '$distance $distanceUnit, чист LOS, минимално разстояние $clearance $heightUnit';
  }

  @override
  String losProfileBlocked(
    String distance,
    String distanceUnit,
    String obstruction,
    String heightUnit,
  ) {
    return '$distance $distanceUnit, блокиран от $obstruction $heightUnit';
  }

  @override
  String get losStatusChecking => 'LOS: проверка...';

  @override
  String get losStatusNoData => 'LOS: няма данни';

  @override
  String losStatusSummary(int clear, int total, int blocked, int unknown) {
    return 'LOS: $clear/$total ясно, $blocked блокирано, $unknown неизвестно';
  }

  @override
  String get losErrorElevationUnavailable =>
      'Няма налични данни за надморска височина за една или повече проби.';

  @override
  String get losErrorInvalidInput =>
      'Невалидни данни за точки/надморска височина за изчисляване на LOS.';

  @override
  String get losRenameCustomPoint => 'Преименувайте персонализирана точка';

  @override
  String get losPointName => 'Име на точката';

  @override
  String get losShowPanelTooltip => 'Показване на LOS панел';

  @override
  String get losHidePanelTooltip => 'Скриване на LOS панела';

  @override
  String get losElevationAttribution =>
      'Данни за надморска височина: Open-Meteo (CC BY 4.0)';

  @override
  String get losLegendRadioHorizon => 'Радиохоризонт';

  @override
  String get losLegendLosBeam => 'Линия на видимост';

  @override
  String get losLegendTerrain => 'Терен';

  @override
  String get losBlockedSpotsTitle => 'Ограничени места';

  @override
  String get losBlockedSpotsHint =>
      'Кликнете върху блокираната точка, за да я отбележите на картата.';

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
  String get losSelectedObstructionTitle => 'Избрано препятствие';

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
  String get losFrequencyLabel => 'Честота';

  @override
  String get losFrequencyInfoTooltip => 'Преглед на детайли за изчислението';

  @override
  String get losFrequencyDialogTitle => 'Изчисляване на радиохоризонта';

  @override
  String losFrequencyDialogDescription(
    double baselineK,
    double baselineFreq,
    double frequencyMHz,
    double kFactor,
  ) {
    return 'Започвайки от k=$baselineK при $baselineFreq MHz, изчислението коригира k-фактора за текущата $frequencyMHz MHz лента, която определя границата на извития радиохоризонт.';
  }

  @override
  String get contacts_pathTrace => 'Пътен проследяване';

  @override
  String get contacts_ping => 'Пинг';

  @override
  String get contacts_repeaterPathTrace => 'Трасировка до повторител';

  @override
  String get contacts_repeaterPing => 'Пингване на повторителя';

  @override
  String contacts_repeaterPathTraceVia(String prefix) {
    return 'Path trace via $prefix';
  }

  @override
  String get contacts_roomPathTrace => 'Трасиране на път до съ';

  @override
  String get contacts_roomPing => 'Ping на сървъра на стаята';

  @override
  String get contacts_chatTraceRoute => 'Трасиране на път';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Проследи маршрут към $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Клипборда е празна.';

  @override
  String get contacts_invalidAdvertFormat => 'Невалидни данни за контакт';

  @override
  String get contacts_contactImported => 'Контактът е импортиран.';

  @override
  String get contacts_contactImportFailed =>
      'Контактът не е успешно импортиран.';

  @override
  String get contacts_zeroHopAdvert => 'Реклама без скок';

  @override
  String get contacts_floodAdvert => 'Потопна реклама';

  @override
  String get contacts_copyAdvertToClipboard => 'Копирай обявата в клипборда';

  @override
  String get contacts_addContactFromClipboard => 'Добави контакт от клипборда';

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
  String get contacts_ShareContact => 'Копирай контакт в клипборда';

  @override
  String get contacts_ShareContactZeroHop => 'Сподели контакт чрез обява';

  @override
  String get contacts_zeroHopContactAdvertSent => 'Изпратен контакт по обява.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Неуспешно изпращане на контакт.';

  @override
  String get contacts_contactAdvertCopied =>
      'Рекламата е копирана в клипборда.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Копирането на обявата в клипборда не успя.';

  @override
  String get notification_activityTitle => 'Активност на MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'съобщения',
      one: 'съобщение',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'съобщения в канали',
      one: 'съобщение в канал',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'нови възли',
      one: 'нов възел',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Открит нов $contactType';
  }

  @override
  String get notification_receivedNewMessage => 'Получено ново съобщение';

  @override
  String get settings_gpxExportRepeaters =>
      'Експортиране на повтарящи се устройства / сървър на стаята до GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Изпраща повторители / roomserver с местоположение в GPX файл.';

  @override
  String get settings_gpxExportContacts => 'Експортирай спътници към GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Експортира спътници с местоположение в GPX файл.';

  @override
  String get settings_gpxExportAll => 'Експортирай всички контакти в GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Експортира всички контакти с местоположение в файл GPX.';

  @override
  String get settings_gpxExportSuccess => 'Успешно изlexport на файл GPX.';

  @override
  String get settings_gpxExportNoContacts => 'Няма контакти за изlexport.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Не е поддържан на вашето устройство/ОС';

  @override
  String get settings_gpxExportError => 'Възникна грешка при изнасяне.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Местоположения на повторител и сървър на стаята';

  @override
  String get settings_gpxExportChat => 'Местоположения на спътници';

  @override
  String get settings_gpxExportAllContacts =>
      'Местоположения на всички контакти';

  @override
  String get settings_gpxExportShareText =>
      'Картинни данни изнесени от meshcore-open';

  @override
  String get settings_gpxExportShareSubject =>
      'meshcore-open износ на данни за карта в формат GPX';

  @override
  String get snrIndicator_nearByRepeaters => 'Близки повтарящи се устройства';

  @override
  String get snrIndicator_noNeighbors =>
      'No neighbors heard currently. Messages still broadcast and route.';

  @override
  String get snrIndicator_lastSeen => 'Последно видян';

  @override
  String get contactsSettings_title => 'Настройки на контактите';

  @override
  String get contactsSettings_autoAddTitle => 'Автоматично откриване';

  @override
  String get contactsSettings_otherTitle =>
      'Други настройки свързани с контакти';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Автоматично добавяне на потребители';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Позволи на спътника да добавя автоматично откритите потребители.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Автоматично добавяне на повтарящи се елементи';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Позволи на спътника да добавя автоматично откритите повтарящи се устройства.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Автоматично добавяне на сървъри на стаите';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Позволи на спътника да добавя автоматично откритите сървъри на стаите.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Автоматично добавяне на датчици';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Позволи на спътника да добавя автоматично откритите датчици.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Премахни най-старото';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Когато списъкът с контакти е пълен, най-старият неключов контакт ще бъде заменен.';

  @override
  String get discoveredContacts_Title => 'Открити контакти';

  @override
  String get discoveredContacts_noMatching => 'Няма съвпадащи контакти';

  @override
  String get discoveredContacts_searchHint => 'Търсене на открити контакти';

  @override
  String get discoveredContacts_contactAdded => 'Контакт добавен';

  @override
  String get discoveredContacts_addContact => 'Добави контакт';

  @override
  String get discoveredContacts_copyContact => 'Копирай контакт в клипборда';

  @override
  String get discoveredContacts_deleteContact => 'Изтрий контакт';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Изтриване на Всички Открити Контакти';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Сигурни ли сте, че искате да изтриете всички открити контакти?';

  @override
  String get chat_sendCooldown =>
      'Моля, изчакайте малко, преди да изпратите отново.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Преминете към най-старата непочетена статия';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Когато отворите чат с непрочетени съобщения, плъзнете надолу, за да видите първото непрочетено съобщение, вместо най-новото.';

  @override
  String get appSettings_languageHu => 'Унгарски';

  @override
  String get appSettings_languageJa => 'Японски';

  @override
  String get appSettings_languageKo => 'Корейски';

  @override
  String get radioStats_tooltip => 'Статистика за радио и мрежа';

  @override
  String get radioStats_screenTitle =>
      'Статистически данни за радиопредаванията';

  @override
  String get radioStats_notConnected =>
      'Свържете се с устройство, за да видите статистически данни за радиопредаване.';

  @override
  String get radioStats_firmwareTooOld =>
      'Статистиката на радиостанцията изисква съвместимо софтуерно решение версия 8 или по-нова.';

  @override
  String get radioStats_waiting => 'Изчакване на данни…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Ниво на шума: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Последен RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Последна стойност на SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Време на въздух (общо): $seconds секунди';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Общо време на използване на RX (в секунди): $seconds с';
  }

  @override
  String get radioStats_chartCaption =>
      'Ниво на шума (dBm) за последните измервания.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Ниво на шума: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Извличане на данни за радиото…';

  @override
  String get radioStats_settingsTile => 'Статистически данни за радиостанции';

  @override
  String get radioStats_settingsSubtitle =>
      'Ниво на шума, RSSI, SNR и време на пренос';

  @override
  String get translation_title => 'Превод';

  @override
  String get translation_enableTitle => 'Активирайте превода';

  @override
  String get translation_enableSubtitle =>
      'Превеждайте входящите съобщения и позволявайте предварително превеждане преди изпращане.';

  @override
  String get translation_composerTitle => 'Преведете преди да изпратите';

  @override
  String get translation_composerSubtitle =>
      'Контролира началния статус на иконата за превод, създадена от композитора.';

  @override
  String get translation_autoIncomingTitle => 'Автоматичен превод на съобщения';

  @override
  String get translation_autoIncomingSubtitle =>
      'Превежда автоматично съобщенията за известия, както и за чатове или канали.';

  @override
  String get translation_translateMessage => 'Преведи съобщението';

  @override
  String get translation_targetLanguage => 'Целеви език';

  @override
  String get translation_useAppLanguage => 'Използвайте езика на приложението';

  @override
  String get translation_downloadedModelLabel => 'Изтегнат модел';

  @override
  String get translation_presetModelLabel =>
      'Предварително конфигуриран модел от Hugging Face';

  @override
  String get translation_manualUrlLabel => 'URL на ръководството';

  @override
  String get translation_downloadModel => 'Изтеглете модела';

  @override
  String get translation_downloading => 'Изтегляне...';

  @override
  String get translation_working => 'Работа...';

  @override
  String get translation_stop => 'Спрете';

  @override
  String get translation_mergingChunks =>
      'Съединяване на изтеглените части в един файл...';

  @override
  String get translation_downloadedModels => 'Изтеглени модели';

  @override
  String get translation_deleteModel => 'Изтриване на модела';

  @override
  String get translation_modelDownloaded => 'Моделът за превод е изтеглен.';

  @override
  String get translation_downloadStopped => 'Изтеглянето беше прекъснато.';

  @override
  String translation_downloadFailed(String error) {
    return 'Не успях да изтегля: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Въведете първо URL адрес на модела.';

  @override
  String get scanner_linuxPairingShowPin => 'Покажи PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Скриване на PIN кода';

  @override
  String get scanner_linuxPairingPinTitle => 'PIN за съвпадение чрез Bluetooth';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Въведете PIN кода за $deviceName (оставете празно, ако няма такъв).';
  }

  @override
  String get translation_messageTranslation => 'Превод на съобщението';

  @override
  String get translation_translateBeforeSending =>
      'Преведете преди да изпратите';

  @override
  String get translation_composerEnabledHint =>
      'Съобщенията ще бъдат преведени, преди да бъдат изпратени.';

  @override
  String get translation_composerDisabledHint =>
      'Изпращайте съобщения на оригиналния въведен език.';

  @override
  String translation_translateTo(String language) {
    return 'Превеждане на $language';
  }

  @override
  String get translation_translationOptions => 'Опции за превод';

  @override
  String get translation_systemLanguage => 'Език на системата';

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
