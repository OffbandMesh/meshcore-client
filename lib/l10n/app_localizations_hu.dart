// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get appTitle => 'Offband MeshCore';

  @override
  String get nav_contacts => 'Kapcsolatok';

  @override
  String get nav_channels => 'Csatornák';

  @override
  String get nav_map => 'Térkép';

  @override
  String get common_cancel => 'Át kell venni';

  @override
  String get common_ok => 'Rendben';

  @override
  String get common_connect => 'Kapcsolódj';

  @override
  String get common_unknownDevice => 'Tudatlan eszköz';

  @override
  String get common_save => 'Mentés';

  @override
  String get common_delete => 'Töröl';

  @override
  String get common_deleteAll => 'Minden törlés';

  @override
  String get common_close => 'Bezárás';

  @override
  String get common_done => 'Done';

  @override
  String get common_edit => 'Szerkesztés';

  @override
  String get common_add => 'Hozzáad';

  @override
  String get common_settings => 'Beállítások';

  @override
  String get common_disconnect => 'Csatlakozást megszakasztani';

  @override
  String get common_connected => 'Kapcsolódó';

  @override
  String get common_disconnected => 'Elválasztva';

  @override
  String get common_create => 'Készítsd';

  @override
  String get common_continue => 'Folytatás';

  @override
  String get common_share => 'Ossza meg';

  @override
  String get common_copy => 'Másolat';

  @override
  String get common_retry => 'Újrapróbálja';

  @override
  String get common_stop => 'Stop';

  @override
  String get common_hide => 'Elrejt';

  @override
  String get common_remove => 'Eltávolít';

  @override
  String get common_enable => 'Engedélyezés';

  @override
  String get common_disable => 'Leteteszt';

  @override
  String get common_reboot => 'Újraindítás';

  @override
  String get common_loading => 'Betöltés...';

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
  String get common_autoRefresh => 'Automatikus frissítés';

  @override
  String get common_interval => 'Intervallum';

  @override
  String get scanner_title => 'MeshCore nyitott';

  @override
  String get connectionChoiceUsbLabel => 'USB';

  @override
  String get connectionChoiceBluetoothLabel => 'Bluetooth';

  @override
  String get connectionChoiceTcpLabel => 'TCP';

  @override
  String get tcpScreenTitle => 'TCP-n keresztül kapcsolódjon';

  @override
  String get tcpHostLabel => 'IP-cím';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Múzeum';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected =>
      'Adja meg a célpontot, majd kapcsolja össze.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Kapcsolat a $endpoint-hez...';
  }

  @override
  String get tcpErrorHostRequired => 'Az IP-címet meg kell adni.';

  @override
  String get tcpErrorPortInvalid => 'Az érték 1 és 65535 között kell lennie.';

  @override
  String get tcpErrorUnsupported =>
      'A TCP-protokoll nem támogatott ez a platformon.';

  @override
  String get tcpErrorTimedOut => 'A TCP-kapcsolat időtúllépett.';

  @override
  String tcpConnectionFailed(String error) {
    return 'A TCP-kapcsolat sikertelen: $error';
  }

  @override
  String get usbScreenTitle => 'USB-en keresztül csatlakoztassuk';

  @override
  String get usbScreenSubtitle =>
      'Válasszon egy azonosított soros eszközt, és közvetlenül csatlakoztassa a MeshCore-hoz.';

  @override
  String get usbScreenStatus => 'Válasszon egy USB-es eszközt';

  @override
  String get usbScreenNote =>
      'Az USB-es soros kommunikáció a támogatott Android eszközökön és asztali rendszereken is elérhető.';

  @override
  String get usbScreenEmptyState =>
      'Nincs USB eszköz megtalálva. Csatlakoztasson egyet, majd frissítse a rendszert.';

  @override
  String get usbErrorPermissionDenied => 'A USB-es hozzáférés megtagadva.';

  @override
  String get usbErrorDeviceMissing =>
      'Az kiválasztott USB eszköz már nem elérhető.';

  @override
  String get usbErrorInvalidPort => 'Válasszon egy érvényes USB-eszközt.';

  @override
  String get usbErrorBusy =>
      'Egy másik USB-csatlakozás kérése már folyamatban van.';

  @override
  String get usbErrorNotConnected => 'Nincs csatlakoztatott USB eszköz.';

  @override
  String get usbErrorOpenFailed =>
      'Nem sikerült megnyitni a kiválasztott USB-eszközöt.';

  @override
  String get usbErrorConnectFailed =>
      'Nem sikerült kapcsolatot létesíteni a kiválasztott USB-eszközhöz.';

  @override
  String get usbErrorUnsupported =>
      'Ez a platform nem támogat USB-es soros kommunikációt.';

  @override
  String get usbErrorAlreadyActive => 'Az USB-kapcsolat már be van állítva.';

  @override
  String get usbErrorNoDeviceSelected => 'Nincs kiválasztva USB eszköz.';

  @override
  String get usbErrorPortClosed => 'Az USB-kapcsolat nem aktív.';

  @override
  String get usbErrorConnectTimedOut =>
      'Kapcsolódás sikertelen. Ellenőrizze, hogy a eszköz rendelkezik-e USB-hez tartozó firmware-rel.';

  @override
  String get usbFallbackDeviceName => 'Web-szériás eszköz';

  @override
  String get usbStatus_notConnected => 'Válasszon egy USB-es eszközt';

  @override
  String get usbStatus_connecting => 'USB eszközhez való csatlakozás...';

  @override
  String get usbStatus_searching => 'USB eszközök keresése...';

  @override
  String usbConnectionFailed(String error) {
    return 'USB-kapcsolat sikertelen: $error';
  }

  @override
  String get scanner_scanning => 'Készülékek keresése...';

  @override
  String get scanner_connecting => 'Kapcsolódás...';

  @override
  String get scanner_disconnecting => 'Kapcsolat megszakad...';

  @override
  String get scanner_notConnected => 'Nem csatlakozva';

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
    return 'Kapcsolódik a $deviceName-hez';
  }

  @override
  String get scanner_searchingDevices => 'MeshCore eszközök keresése...';

  @override
  String get scanner_tapToScan =>
      'A Tap Scan funkció segítségével kereshet MeshCore eszközöket.';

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
    return 'Kapcsolódás sikertelen: $error';
  }

  @override
  String get scanner_stop => 'Megállj';

  @override
  String get scanner_scan => 'Szkenálás';

  @override
  String get scanner_bluetoothOff => 'A Bluetooth kikapcsolva';

  @override
  String get scanner_bluetoothOffMessage =>
      'Kérjük, kapcsolja be a Bluetooth-ot, hogy eszközök keresése lehessen.';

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
  String get scanner_chromeRequired => 'Chrome böngésző szükséges';

  @override
  String get scanner_chromeRequiredMessage =>
      'Ez az alkalmazás a Bluetooth funkcióhoz Google Chrome-ot vagy Chromium alapú böngészőt igényel.';

  @override
  String get scanner_enableBluetooth => 'Engedje be a Bluetooth funkciót';

  @override
  String get device_quickSwitch => 'Gyors váltás';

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
  String get settings_title => 'Beállítások';

  @override
  String get settings_deviceInfo => 'A készülék információi';

  @override
  String get settings_appSettings => 'Alkalmazási beállítások';

  @override
  String get settings_appSettingsSubtitle =>
      'Megjelenés, fordítás és térképbeállítások';

  @override
  String get settings_messageSettings => 'Message Settings';

  @override
  String get settings_messageSettingsSubtitle =>
      'Notifications and message handling';

  @override
  String get settings_nodeSettings => 'Műközép beállítások';

  @override
  String get settings_nodeName => 'Vonal neve';

  @override
  String get settings_nodeNameNotSet => 'Nem megállapított';

  @override
  String get settings_nodeNameHint => 'Adja meg a csomópont nevét';

  @override
  String get settings_nodeNameUpdated => 'Neve frissítve';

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
  String get settings_radioSettings => 'Rádióbeállítások';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frekvencia, teljesítmény, szélesítési tényező';

  @override
  String get settings_radioSettingsUpdated => 'A rádió beállítások frissítve';

  @override
  String get settings_location => 'Helyszín';

  @override
  String get settings_locationSubtitle => 'GPS koordináták';

  @override
  String get settings_locationUpdated =>
      'A helyzet és a GPS beállítások frissítve';

  @override
  String get settings_locationBothRequired =>
      'Kérjük, adja meg a földrajzi szélességet és hosszúságot.';

  @override
  String get settings_locationInvalid =>
      'Érvénytelen szélesszög vagy hosszszög.';

  @override
  String get settings_locationGPSEnable => 'GPS engedélyezve';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Lehetővé teszi, hogy a GPS automatikusan frissítse a helyzetet.';

  @override
  String get settings_locationIntervalSec =>
      'GPS-számolási intervallum (másodpercek)';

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
      'Az intervallum legalább 60 másodpercnek, de legfeljebb 86400 másodpercnak kell lennie.';

  @override
  String get settings_latitude => 'Nyugat-–––––––––––––––––––––––––––––––';

  @override
  String get settings_longitude => 'hosszúság';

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
  String get settings_contactSettings => 'Kapcsolat beállítások';

  @override
  String get settings_contactSettingsSubtitle =>
      'Beállítások, amelyek meghatározzák, hogyan lehet új kapcsolatokat hozzáadni.';

  @override
  String get settings_privacyMode => 'Adatvédelem mód';

  @override
  String get settings_privacyModeSubtitle =>
      'Elrejtsük a nevét/a helyszínt az űrianyagokban';

  @override
  String get settings_privacyModeToggle =>
      'Engedje be a privát üzemmódot, hogy elrejtse a nevét és a helyét az online hirdetésekben.';

  @override
  String get settings_privacyModeEnabled => 'Adatvédelem mód beállítva';

  @override
  String get settings_privacyModeDisabled => 'Adatvédelem mód kikapcsolva';

  @override
  String get settings_privacy => 'Adatvédelem beállítások';

  @override
  String get settings_privacySubtitle =>
      'Ellenőrizd, hogy milyen információkat osztanak meg.';

  @override
  String get settings_privacySettingsDescription =>
      'Válassza ki, hogy az eszközének melyik információkat oszt meg másokkal.';

  @override
  String get settings_denyAll => 'Elutasítom';

  @override
  String get settings_allowByContact =>
      'Lehetővé teszi a kapcsolatok kezelését';

  @override
  String get settings_allowAll => 'Engedje meg mindent';

  @override
  String get settings_telemetryBaseMode => 'Adatkapcsolati alapállapot';

  @override
  String get settings_telemetryLocationMode => 'Adatkapcsolási helyszín mód';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Adatkapcsolati környezeti mód';

  @override
  String get settings_advertLocation => 'Reklám megjelenési hely';

  @override
  String get settings_advertLocationSubtitle =>
      'A hirdetés tartalmazza a helyszínt.';

  @override
  String get settings_multiAck => 'Többszörös visszaigazolások';

  @override
  String get settings_telemetryModeUpdated => 'A telemetriamód frissítve';

  @override
  String get settings_actions => 'Tevékenységek';

  @override
  String get settings_deleteAllPaths => 'Delete All Paths';

  @override
  String get settings_deleteAllPathsSubtitle =>
      'Clear all path data from contacts.';

  @override
  String get settings_sendAdvertisement => 'Hirdetés küldése';

  @override
  String get settings_sendAdvertisementSubtitle => 'A nyilvános megjelenés';

  @override
  String get settings_advertisementSent => 'Hirdetés elküldve';

  @override
  String get settings_syncTime => 'Szinkronizációs idő';

  @override
  String get settings_syncTimeSubtitle =>
      'Állítsa a készülék időzítését a telefon időjére';

  @override
  String get settings_timeSynchronized => 'Időben szinkronizált';

  @override
  String get settings_refreshContacts => 'Újraindítsd a kapcsolatok listát';

  @override
  String get settings_refreshContactsSubtitle =>
      'Újra töltse a kontaktlista-adatokat a készülékről';

  @override
  String get settings_rebootDevice => 'Újraindítás';

  @override
  String get settings_rebootDeviceSubtitle =>
      'Indítsa újra a MeshCore eszközt.';

  @override
  String get settings_rebootDeviceConfirm =>
      'Biztosan szeretné újraindítani a készüléket? Ebben az esetben a kapcsolat megszűnik.';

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
  String get settings_debug => 'Hibakeresés';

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
  String get settings_companionDebugLog => 'Párhuzamos hibakeresési napló';

  @override
  String get settings_companionDebugLogSubtitle =>
      'BLE/TCP/USB parancsok, válaszok és alapvető adatok';

  @override
  String get settings_appDebugLog => 'App-debug log';

  @override
  String get settings_appDebugLogSubtitle => 'Programozási hibajelzések';

  @override
  String get settings_about => 'Ról';

  @override
  String settings_aboutVersion(String version) {
    return 'Offband MeshCore $version verzió';
  }

  @override
  String get settings_aboutLegalese =>
      '2026-os MeshCore nyílt forráskódú projekt';

  @override
  String get settings_aboutDescription =>
      'Egy nyílt forráskódú Flutter kliens a MeshCore LoRa hálózati eszközök számára.';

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
      'LOS magassági adatok: Open-Meteo (CC BY 4.0)';

  @override
  String get settings_aboutPresetsAttribution =>
      'Regional radio presets: MeshCore\'s suggested settings, maintained by Liam Cottle (api.meshcore.nz), with Offband additions.';

  @override
  String get settings_infoName => 'Név';

  @override
  String get settings_infoId => 'Az azonosító';

  @override
  String get settings_infoStatus => 'Állapot';

  @override
  String get settings_infoFirmware => 'Firmware';

  @override
  String get settings_infoModel => 'Model';

  @override
  String get settings_infoOffbandCaps => 'Offband capabilities';

  @override
  String get settings_infoBattery => 'Akku';

  @override
  String get settings_infoPublicKey => 'Nyelvkönyv';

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
  String get settings_infoContactsCount => 'Kapcsolatok száma';

  @override
  String get settings_infoChannelCount => 'Csatorna száma';

  @override
  String get settings_presets => 'Előre beállított beállítások';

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
  String get settings_frequency => 'Frekvencia (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 – 2500,0';

  @override
  String get settings_frequencyInvalid =>
      'Érvénytelen frekvencia (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Kapacitás';

  @override
  String get settings_spreadingFactor => 'Terjesztési tényező';

  @override
  String get settings_codingRate => 'Kódolási sebesség';

  @override
  String get settings_txPower => 'TX teljesítmény (dBm)';

  @override
  String get settings_txPowerHelper => '0 – 22';

  @override
  String get settings_txPowerInvalid =>
      'Érvénytelen TX teljesítmény (0-22 dBm)';

  @override
  String get settings_clientRepeat => 'Autonóm rendszer újra';

  @override
  String get settings_clientRepeatSubtitle =>
      'Engedje, hogy ez a eszköz mások számára is ismételje a hálózati csomagokat.';

  @override
  String get settings_femLna => 'Receive amplifier (FEM LNA)';

  @override
  String get settings_femLnaSubtitle =>
      'Boosts receive sensitivity. Leave on unless you are troubleshooting a strong nearby signal.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'A hálózat nélküli kommunikációhoz 433, 869 vagy 918 MHz frekvenciát igényel.';

  @override
  String settings_error(String message) {
    return 'Hiba: $message';
  }

  @override
  String get appSettings_title => 'Alkalmazási beállítások';

  @override
  String get appSettings_appearance => 'Megjelenés';

  @override
  String get appSettings_theme => 'Téma';

  @override
  String get appSettings_themeSystem => 'Alapértékek';

  @override
  String get appSettings_themeLight => 'Világítás';

  @override
  String get appSettings_themeDark => 'Sötét';

  @override
  String get appSettings_clock => 'Clock';

  @override
  String get appSettings_clockSystem => 'System default';

  @override
  String get appSettings_clock12h => '12-hour';

  @override
  String get appSettings_clock24h => '24-hour';

  @override
  String get appSettings_language => 'Nyelv';

  @override
  String get appSettings_languageSystem => 'Alapértékek';

  @override
  String get appSettings_languageEn => 'Angol';

  @override
  String get appSettings_languageFr => 'Francia';

  @override
  String get appSettings_languageEs => 'Spanyol';

  @override
  String get appSettings_languageDe => 'Német';

  @override
  String get appSettings_languagePl => 'Lengyel';

  @override
  String get appSettings_languageSl => 'szlovén nyelv';

  @override
  String get appSettings_languagePt => 'Portugál';

  @override
  String get appSettings_languageIt => 'Olasz';

  @override
  String get appSettings_languageZh => 'Kínai';

  @override
  String get appSettings_languageSv => 'Svéd';

  @override
  String get appSettings_languageNl => 'Hollandi';

  @override
  String get appSettings_languageSk => 'Szlovén nyelvre fordítás';

  @override
  String get appSettings_languageBg => 'Bulgár';

  @override
  String get appSettings_languageRu => 'Orosz';

  @override
  String get appSettings_languageUk => 'Украинский';

  @override
  String get appSettings_enableMessageTracing =>
      'Engedje meg a üzenetek nyomon követését';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Adja meg a üzenetek részletes útvonal- és időzítési adatokat.';

  @override
  String get appSettings_notifications => 'Értesítések';

  @override
  String get appSettings_enableNotifications => 'Engedélyezze az értesítéseket';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Kapjon értesítéseket üzenetekről és hirdetésekről.';

  @override
  String get appSettings_notificationPermissionDenied =>
      'A értesítési engedély megtagadva';

  @override
  String get appSettings_notificationsEnabled =>
      'A figyelmeztetések engedélyezve';

  @override
  String get appSettings_notificationsDisabled =>
      'A figyelmeztetések kikapcsolva';

  @override
  String get appSettings_messageNotifications => 'Üzenet értesítések';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'A figyelmeztetést megjelenítve, amikor új üzenet érkezik';

  @override
  String get appSettings_channelMessageNotifications =>
      'Csatorna-üzenetek értesítése';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'A figyelmeztetést megjelenítve, amikor új üzenet érkezik a csatornáról';

  @override
  String get appSettings_advertisementNotifications => 'Új csomópont észlelve';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Értesítés, ha új átjátszók vagy névjegyek érkeznek';

  @override
  String get appSettings_messaging => 'Üzenetek küldése';

  @override
  String get appSettings_clearPathOnMaxRetry =>
      'Egyértelmű út a Max Retry funkció használatával';

  @override
  String get appSettings_clearPathOnMaxRetrySubtitle =>
      'A kapcsolat visszaállítás 5 sikertelen továbbítás után';

  @override
  String get appSettings_pathsWillBeCleared =>
      'Ha 5-szer sikertelenül próbálunk, a útvonalat automatikusan tisztítjuk.';

  @override
  String get appSettings_pathsWillNotBeCleared =>
      'A utak automatikusan nem tisztítódnak.';

  @override
  String get appSettings_autoRouteRotation => 'Autóútok forgása';

  @override
  String get appSettings_autoRouteRotationSubtitle =>
      'Válasszon a legjobb útvonalak között, vagy válassza a vízözön-módot.';

  @override
  String get appSettings_autoRouteRotationEnabled =>
      'Az automatikus útvonalváltás engedélyezve';

  @override
  String get appSettings_autoRouteRotationDisabled =>
      'Az automatikus útvonal-választás funkció kikapcsolva.';

  @override
  String get appSettings_maxRouteWeight => 'Maximális útvonal súly';

  @override
  String get appSettings_maxRouteWeightSubtitle =>
      'A lehető legnagyobb súly, amit egy útvonal sikeres szállítmányok során összegyűjthet.';

  @override
  String get appSettings_initialRouteWeight => 'A kezdeti útvonal súlya';

  @override
  String get appSettings_initialRouteWeightSubtitle =>
      'Az új, felfedezett útvonalakhoz tartozó kezdeti súly';

  @override
  String get appSettings_routeWeightSuccessIncrement =>
      'Sikerhez vezető növelés';

  @override
  String get appSettings_routeWeightSuccessIncrementSubtitle =>
      'A sikeresen teljesített útvonalhoz hozzáadott súly.';

  @override
  String get appSettings_routeWeightFailureDecrement => 'Hibás súly csökkenése';

  @override
  String get appSettings_routeWeightFailureDecrementSubtitle =>
      'A jártatásból eltávolított súly, ami a sikertelen szállítás következménye.';

  @override
  String get appSettings_maxMessageRetries =>
      'Maximális üzenetek újraküldési próbálkozások';

  @override
  String get appSettings_maxMessageRetriesSubtitle =>
      'A próbálkozások száma, mielőtt egy üzenetet hibásnak jelölünk.';

  @override
  String path_routeWeight(String weight, String max) {
    return '$weight/$max';
  }

  @override
  String get appSettings_battery => 'Akku';

  @override
  String get appSettings_batteryChemistry => 'Aakkum töltés kémia';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Beállítások $deviceName-hez';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Csatlakozzon egy eszközhez, hogy kiválassza';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0-4,2 V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6–3,65 V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0-4,2 V)';

  @override
  String get appSettings_keepScreenAwake => 'Képernyő ébren tartása';

  @override
  String get appSettings_keepScreenAwakeSubtitle =>
      'Megakadályozza a képernyő elalvását, amíg az alkalmazás nyitva van. Több akkumulátort fogyaszt.';

  @override
  String get appSettings_mapDisplay => 'Térkép megjelenítése';

  @override
  String get appSettings_showRepeaters => 'Megismétlés';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'A térképen megjelenítsük a repeater-eket.';

  @override
  String get appSettings_showChatNodes => 'Megjeleníts kommunikációs pontokat';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'A chat-szobákat megjelenítsük a térképen';

  @override
  String get appSettings_showOtherNodes => 'Mutasson további csomópontokat';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Mutassa meg a többi hálózati elemet a térképen';

  @override
  String get appSettings_timeFilter => 'Időbeli szűrés';

  @override
  String get appSettings_timeFilterShowAll =>
      'Mutassa meg az összes csomópontot';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Mutasson az utolsó $hours órából származó adatokat.';
  }

  @override
  String get appSettings_mapTimeFilter => 'Térkép időszűrő';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Megjeleníts olyan węzveket, amelyek a következő területen lettek felfedezve:';

  @override
  String get appSettings_allTime => 'Minden időpont';

  @override
  String get appSettings_lastHour => 'Az utolsó óra';

  @override
  String get appSettings_last6Hours => 'Az utóban 6 óra';

  @override
  String get appSettings_last24Hours => 'Az utóbbi 24 óra';

  @override
  String get appSettings_lastWeek => 'A múlt héten';

  @override
  String get appSettings_offlineMapCache => 'Offline térkép tárolás';

  @override
  String get appSettings_unitsTitle => 'Egységek';

  @override
  String get appSettings_unitsMetric => 'Méter (m / kilométer)';

  @override
  String get appSettings_unitsImperial => 'Királyi (láb / mérföld)';

  @override
  String get appSettings_noAreaSelected => 'Nincs kiválasztott terület.';

  @override
  String appSettings_areaSelectedZoom(int minZoom, int maxZoom) {
    return 'Kiválasztott terület (zoom: $minZoom-$maxZoom)';
  }

  @override
  String get appSettings_debugCard => 'Hibakeresés';

  @override
  String get appSettings_appDebugLogging =>
      'App-ban történő hibakereséshez használt naplózás';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Log alkalmazás hibaelhárítási üzenetek';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Az alkalmazás hibaelhárítási naplózás engedélyezve';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Az alkalmazás hibaelhárítási naplózatának bekapcsolása kiküszöbölve';

  @override
  String get contacts_title => 'Kapcsolatok';

  @override
  String get contacts_noContacts => 'Jelenleg még nincs kapcsolat.';

  @override
  String get contacts_contactsWillAppear =>
      'A kapcsolatok megjelennek, amikor a eszközök hirdetnek.';

  @override
  String get contacts_unread => 'Olvasatlan';

  @override
  String get contacts_searchContactsNoNumber => 'Kapcsolatok keresése...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Keresés $number-ban $str…';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Keresés $number$str... Kedvencek';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Search $number$str Users...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Keresés $number-on, $str típusú adóállomások között...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Keresés $number-ban $str...';
  }

  @override
  String contacts_searchSensors(int number, String str) {
    return 'Search $number$str Sensors...';
  }

  @override
  String get contacts_noUnreadContacts => 'Nincs olvasatlan üzenetek';

  @override
  String get contacts_noContactsFound =>
      'Nincs megtalálva semmilyen kapcsolat vagy csoport.';

  @override
  String get contacts_deleteContact => 'Kapcsolattól töröl';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Hogy töröljem a $contactName nevű személyt a kontaktlistából?';
  }

  @override
  String get contacts_manageRepeater => 'Ellenőriző eszköz kezelése';

  @override
  String get contacts_manageSensor => 'Manage Sensor';

  @override
  String get contacts_manageRoom => 'A szobai szerver kezelése';

  @override
  String get contacts_roomLogin => 'Szoba szerverbe való bejelentkezés';

  @override
  String get contacts_openChat => 'Nyitott beszélgetés';

  @override
  String get contacts_editGroup => 'Edit csoport';

  @override
  String get contacts_deleteGroup => 'Csoport törlése';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Hogy töröljem a \"$groupName\"-t?';
  }

  @override
  String get contacts_newGroup => 'Új csoport';

  @override
  String get contacts_groupName => 'Csoport neve';

  @override
  String get contacts_groupNameRequired =>
      'A csoportnak meg kell adni a nevét.';

  @override
  String get contacts_groupNameReserved => 'Ez a csoportnév foglalt';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'A \"$name\" nevű csoport már létezik.';
  }

  @override
  String get contacts_filterContacts => 'Szűrj kontaktokat...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Nincs találat a megadott szűrés alapján.';

  @override
  String get contacts_noMembers => 'Nincsenek tagok';

  @override
  String get contacts_lastSeenNow => 'utóbbi időben';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '~ $minutes perc';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Kb. 1 óra';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '~ $hours óra';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Kb. 1 nap';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '~ $days days';
  }

  @override
  String get contact_info => 'Kapcsolattartási információk';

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
  String get contact_settings => 'Kapcsolat beállítások';

  @override
  String get contact_telemetry => 'Adatvisszaadás';

  @override
  String get contact_lastSeen => 'Utoljára, amikor látták';

  @override
  String get contact_clearChat => 'Tiszta beszélgetés';

  @override
  String get contact_teleBase => 'Adatgyűjtő központ';

  @override
  String get contact_teleBaseSubtitle =>
      'Engedje meg a akkumulátor töltöttségi szintjének és alapvető adatoknak megosztását.';

  @override
  String get contact_teleLoc => 'Adatkapcsolati helyszín';

  @override
  String get contact_teleLocSubtitle => 'Engedje meg a helyadatok megosztását';

  @override
  String get contact_teleEnv => 'Adatkapcsolati környezet';

  @override
  String get contact_teleEnvSubtitle =>
      'Engedje meg az érzékelő adatok megosztását';

  @override
  String get contact_remoteCli => 'Remote CLI';

  @override
  String get contact_remoteCliSubtitle =>
      'Let this contact run CLI commands on your radio';

  @override
  String get contact_cliConsole => 'CLI console';

  @override
  String get channels_title => 'Csatornák';

  @override
  String get channels_noChannelsConfigured => 'Nincs konfigurált csatorna.';

  @override
  String get channels_addPublicChannel => 'Hozzon létre nyilvános csatornát';

  @override
  String get channels_searchChannels => 'Keresési opciók...';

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
  String get channels_noChannelsFound => 'Nincs megtalálható csatorna';

  @override
  String channels_channelIndex(int index) {
    return '$index-os csatorna';
  }

  @override
  String get channels_public => 'A nyilvánosság számára';

  @override
  String channels_via(String path) {
    return 'via $path';
  }

  @override
  String get channels_private => 'Személyes';

  @override
  String get channels_editChannel => 'Csatorna szerkesztése';

  @override
  String get channels_muteChannel => 'Csendes csatorna';

  @override
  String get channels_unmuteChannel => 'Engedje be a hangot';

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
  String get channels_deleteChannel => 'Mozdony törlése';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Törlés $name? Ez nem visszafordítható.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Nem sikerült törölni a \"$name\" nevű csatornát.';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'A \"$name\" nevű csatorna törölve';
  }

  @override
  String get channels_addChannel => 'Csatorna hozzáadása';

  @override
  String get channels_channelIndexLabel => 'Csatorna index';

  @override
  String get channels_channelName => 'Csatorna neve';

  @override
  String get channels_usePublicChannel => 'Használja a nyilvános csatornát';

  @override
  String get channels_standardPublicPsk =>
      'Általános, állami által finanszírozott PSK';

  @override
  String get channels_pskHex => 'PSK (Hexadecimális kód)';

  @override
  String get channels_generateRandomPsk => 'Véletlenszerűen generáljon PSK-t';

  @override
  String get channels_enterChannelName => 'Kérjük, adja meg egy csatorna nevét';

  @override
  String get channels_pskMustBe32Hex =>
      'A PSK 32-bázisú hexadecimális karakterből áll.';

  @override
  String channels_channelAdded(String name) {
    return 'A \"$name\" csatorna hozzáadva';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Módosítsd a csatornát $index';
  }

  @override
  String get channels_cyr2latCompression => 'Cyr2Lat kompresszió';

  @override
  String get channels_cyr2latCompressionDscr =>
      'Néhány Cirill betűt Latin betűkkel helyettesít küldéskor.';

  @override
  String get channels_cyr2latSettingsHeading => 'Cyr2Lat beállítások';

  @override
  String get channels_cyr2latSettingsSubheading => 'Helyettesítési lista';

  @override
  String get channels_cyr2latSettingsDscr =>
      'A karakterhelyettesítési JSON-konfiguráció szerkesztése';

  @override
  String get channels_cyr2latSettingsDialogHint => 'JSON-csere táblázat';

  @override
  String channels_cyr2latSettingsDialogWrongJSON(Object error) {
    return 'Hibás JSON: $error';
  }

  @override
  String channels_channelUpdated(String name) {
    return 'A $name csatorna frissítve';
  }

  @override
  String get settings_cyr2latProfileAdd => 'Cyr2Lat-profil hozzáadása';

  @override
  String get settings_cyr2latProfileName => 'Profil neve';

  @override
  String get settings_cyr2latProfileNameEmpty => 'A profil neve nem lehet üres';

  @override
  String get settings_cyr2latProfileAdded => 'A profil hozzáadása sikeres';

  @override
  String get settings_cyr2latProfileUpdated => 'A profil frissítése sikeres';

  @override
  String get settings_cyr2latProfileEdit => 'Cyr2Lat profil szerkesztése';

  @override
  String get settings_cyr2latProfileDelete => 'Cyr2Lat profil törlése';

  @override
  String get settings_cyr2latProfileDeleted =>
      'A profil törlése sikeresen megtörtént';

  @override
  String settings_cyr2latProfileDeleteDscr(String name) {
    return 'Biztosan törölni szeretné a \"$name\" profilt?';
  }

  @override
  String get channels_publicChannelAdded => 'A nyilvános csatorna hozzáadva';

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
  String get channels_sortBy => 'Szűrés';

  @override
  String get channels_sortManual => 'Használati útmutató';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Legfrissebb üzenetek';

  @override
  String get channels_sortUnread => 'Olvasatlan';

  @override
  String get channels_createPrivateChannel => 'Létrehoz egy privát csatornát';

  @override
  String get channels_createPrivateChannelDesc =>
      'Titkos kulcs segítségével védelem.';

  @override
  String get channels_joinPrivateChannel =>
      'Csatlakozzon egy privát csatornához';

  @override
  String get channels_joinPrivateChannelDesc =>
      'Kézzel adja meg a titkos kulcsot.';

  @override
  String get channels_joinPublicChannel =>
      'Csatlakozzon a nyilvános csatornához';

  @override
  String get channels_joinPublicChannelDesc =>
      'Bárki csatlakozhat ehhez a csatornához.';

  @override
  String get channels_joinHashtagChannel =>
      'Csatlakozzon egy hashtage-os csatornához';

  @override
  String get channels_joinHashtagChannelDesc =>
      'Bárkinek lehet csatlakoznia a hashtagekhez tartozó csatornához.';

  @override
  String get channels_scanQrCode => 'Scanned egy QR-kódot';

  @override
  String get channels_scanQrCodeComingSoon => 'Hamarosan';

  @override
  String get channels_enterHashtag => 'Írja be a hashtaget';

  @override
  String get channels_hashtagHint => 'pl. #csapat';

  @override
  String get chat_noMessages => 'Még nincs üzenet.';

  @override
  String get chat_sendMessage => 'Üzenet küldése';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Küldj üzenetet $contactName-nek';
  }

  @override
  String get chat_sendMessageToStart => 'Küldj egy üzenetet, hogy elindulj!';

  @override
  String get chat_originalMessageNotFound => 'A eredeti üzenet nem található.';

  @override
  String chat_replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String get chat_location => 'Helyszín';

  @override
  String get chat_typeMessage => 'Írjon üzenetet...';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'A üzenet túl hosszú (a maximális $maxBytes bájt).';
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
  String get chat_messageCopied => 'Üzenet másolva';

  @override
  String get chat_messageDeleted => 'Üzenet törölve';

  @override
  String get chat_retryingMessage => 'Újrapróbálási üzenet';

  @override
  String get chat_sendingAgain => 'Sending again';

  @override
  String get message_sendAgain => 'Send Again';

  @override
  String chat_retryCount(int current, int max) {
    return 'Újrapróbál $current/$max';
  }

  @override
  String get chat_sendGif => 'Küldj GIF-ot';

  @override
  String get chat_reply => 'Válasz';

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
  String get chat_addReaction => 'Hozzon létre reakciót';

  @override
  String get chat_me => 'Én';

  @override
  String get emojiCategorySmileys => 'Emoji';

  @override
  String get emojiCategoryGestures => 'Testmozgások';

  @override
  String get emojiCategoryHearts => 'Szívak';

  @override
  String get emojiCategoryObjects => 'Tárgyak';

  @override
  String get gifPicker_title => 'Válasszon egy GIF-et';

  @override
  String get gifPicker_searchHint => 'GIF-ek keresése...';

  @override
  String get gifPicker_poweredBy => 'Forrás: GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Nincsenek GIF-ek megtalálva.';

  @override
  String get gifPicker_failedLoad => 'Nem sikerült betölteni a GIF-fájlokat.';

  @override
  String get gifPicker_failedSearch => 'Nem sikerült a GIF-eket megtalálni.';

  @override
  String get gifPicker_noInternet => 'Nincs internetkapcsolat.';

  @override
  String get debugLog_appTitle => 'App-debug log';

  @override
  String get debugLog_bleTitle => 'BLE hibajelentő napló';

  @override
  String get debugLog_copyLog => 'Másolat napló';

  @override
  String get debugLog_clearLog => 'Jelzett napló';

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
  String get debugLog_copied => 'Hibajelentő napló másolva';

  @override
  String get debugLog_bleCopied => 'BLE-log másolva';

  @override
  String get debugLog_noEntries =>
      'Jelenleg még nem léteznek hibaelhárítási naplókat.';

  @override
  String get debugLog_enableInSettings =>
      'Engedje be az alkalmazás hibaelhárítási naplózását a beállítások menüben.';

  @override
  String get debugLog_frames => 'Keretek';

  @override
  String get debugLog_rawLogRx => 'Az eredeti Log-RX';

  @override
  String get debugLog_noBleActivity =>
      'Jelenleg nincs BLE-hez kapcsolódó tevékenység.';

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
    return 'Keret hossza: $count bájt';
  }

  @override
  String debugFrame_command(String value) {
    return 'Parancs: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Címzett:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Célhely: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Időbélyeg: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Jelvények: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Tartalom típusa: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'Parancssori felület (CLI)';

  @override
  String get debugFrame_textTypePlain => 'Egyszerű, alap, hagyományos';

  @override
  String debugFrame_text(String text) {
    return '- Tartalom: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Hex-dump:';

  @override
  String get chat_pathManagement => 'Útvonal-kezelés';

  @override
  String get chat_ShowAllPaths => 'Mutasson meg minden útvonalat';

  @override
  String get chat_routingMode => 'Útvonal-kezelési mód';

  @override
  String get chat_autoUseSavedPath =>
      'Automatikus (az eddigi útvonal használata)';

  @override
  String get chat_forceFloodMode => 'Erőforrás-alapú áramlás mód';

  @override
  String get chat_recentAckPaths =>
      'Legutóbbi használt útvonalak (gombra kattintva):';

  @override
  String get chat_pathHistoryFull =>
      'Az előző lépések listája teljes. Törölj ki a bejegyzéseket, hogy újokat hozzáadhatsd.';

  @override
  String get chat_hopSingular => 'ugor';

  @override
  String get chat_hopPlural => 'babér';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ugrások',
      one: 'ugrás',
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
  String get chat_successes => 'sikerek';

  @override
  String get chat_score => 'Score';

  @override
  String get chat_removePath => 'Törölje a elérési útvonalat';

  @override
  String get chat_noPathHistoryYet =>
      'Még nincs útvonal-történet.\nKüldjön egy üzenetet, hogy megtudja a lehetséges útvonalakat.';

  @override
  String get chat_pathActions => 'Céltúrások:';

  @override
  String get chat_setCustomPath => 'Beállítsd a saját útvonalat';

  @override
  String get chat_setCustomPathSubtitle => 'Kézzel megadott útvonal';

  @override
  String get chat_clearPath => 'Egyértelmű út';

  @override
  String get chat_clearPathSubtitle =>
      'A parancs új küldéskor újra kell aktivizálnia.';

  @override
  String get chat_pathCleared =>
      'Útvonal cleared. A következő üzenet újból feltérképezheti az útvonalat.';

  @override
  String get chat_floodModeSubtitle =>
      'Használja a \"útvonal\" kapcsolót az alkalmazás sávjában.';

  @override
  String get chat_floodModeEnabled =>
      'Árvízvédelmi mód bekapcsolva. A visszaállítás a alkalmazásban található útvonal ikon segítségével.';

  @override
  String get chat_fullPath => 'Teljes elérési út';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Az útvonal részletei még nem elérhetők. Próbálja meg küldeni egy üzenetet, hogy frissítse az információkat.';

  @override
  String chat_pathSetHops(int hopCount, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      hopCount,
      locale: localeName,
      other: 'hops',
      one: 'hop',
    );
    return 'Path set: $hopCount $_temp0 - $status';
  }

  @override
  String get chat_pathSavedLocally =>
      'Helyileg mentve. Kapcsolódjon a szinkronizáláshoz.';

  @override
  String get chat_pathDeviceConfirmed => 'A készülék megvan.';

  @override
  String get chat_pathDeviceNotConfirmed => 'A készülék még nem bizonyított.';

  @override
  String get chat_type => 'Típus';

  @override
  String get chat_path => 'Út';

  @override
  String get chat_publicKey => 'Nyelvkönyv';

  @override
  String get chat_floodForced => 'Áradás (kényszerített)';

  @override
  String get chat_directForced => 'Közvetlen (erélyes)';

  @override
  String chat_hopsForced(int count) {
    return '$count ánusz (erővel)';
  }

  @override
  String get chat_floodAuto => 'Vízosztás (autó)';

  @override
  String get chat_direct => 'Közvetlen';

  @override
  String get chat_poiShared => 'Közös erőforrás';

  @override
  String chat_unread(int count) {
    return 'Olvasatlan: $count';
  }

  @override
  String get chat_markAsUnread => 'Merekje olvashatóként';

  @override
  String get chat_newMessages => 'Új üzenetek';

  @override
  String get chat_openLink => 'Nyisd meg a linket?';

  @override
  String get chat_openLinkConfirmation =>
      'Szeretnéd megnyitni ezt a linket a böngésződben?';

  @override
  String get chat_open => 'Nyitott';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Nem sikerült megnyitni a hivat: $url';
  }

  @override
  String get chat_invalidLink => 'Érvénytelen hivatkozás formátum';

  @override
  String get map_title => 'Grafikus ábrázás';

  @override
  String get map_lineOfSight => 'Látási vonal';

  @override
  String get map_losScreenTitle => 'Látási vonal';

  @override
  String get map_noNodesWithLocation =>
      'Nincs olyan adatpont, amelyhez helyszín-információk tartoznak.';

  @override
  String get map_nodesNeedGps =>
      'A pontoknak meg kell osztaniuk GPS koordinátáikat, hogy megjelenjenek a térképen.';

  @override
  String map_nodesCount(int count) {
    return 'Csúcsok: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Csapok: $count';
  }

  @override
  String get map_chat => 'Csevegés';

  @override
  String get map_repeater => 'Ismétlő';

  @override
  String get map_room => 'szoba';

  @override
  String get map_sensor => 'Érzékelő';

  @override
  String get map_pinDm => 'Jel (DM)';

  @override
  String get map_pinPrivate => 'Titkos (privát)';

  @override
  String get map_pinPublic => 'Jelmez (nyilvános)';

  @override
  String get map_lastSeen => 'Utoljára látva';

  @override
  String get map_disconnectConfirm =>
      'Biztosan szeretné kiírni ezt a készüléket?';

  @override
  String get map_from => 'Attól';

  @override
  String get map_source => 'Forrás';

  @override
  String get map_flags => 'Zászló';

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
  String get map_shareMarkerHere => 'Osztja ezt a tartalmat itt';

  @override
  String get map_setAsMyLocation => 'Állítsa be a jelenlegi helyzetemként';

  @override
  String get map_pinLabel => 'Címkét ragasztani';

  @override
  String get map_label => 'Címke';

  @override
  String get map_pointOfInterest => 'Érdekes hely';

  @override
  String get map_sendToContact => 'Kapcsolatfelvételi űrlap';

  @override
  String get map_sendToChannel => 'Küldés a csatornán';

  @override
  String get map_noChannelsAvailable => 'Nincs elérhető csatorna.';

  @override
  String get map_publicLocationShare => 'Térköz, nyilvános hely';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Most egy helyszínt megosztasz a $channelLabel csatornán. Ez a csatorna nyilvános, és bárki, aki rendelkezik a PSK-val, megtekintheti.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Kapcsolódjon egy eszközhöz, hogy megoszthassa a vonalzókat.';

  @override
  String get map_filterNodes => 'Szűrési pontok';

  @override
  String get map_nodeTypes => 'Vonalak típusai';

  @override
  String get map_chatNodes => 'Csevegési pontok';

  @override
  String get map_repeaters => 'Újraküldők';

  @override
  String get map_otherNodes => 'Egyéb csomópontok';

  @override
  String get map_showOverlaps => 'Az ismétlő kulcsok ütköznek';

  @override
  String get map_alwaysShowNames => 'Always show names';

  @override
  String get map_keyPrefix => 'Kulcsfontosságú előtag';

  @override
  String get map_filterByKeyPrefix => 'Szűrj a kulcsos előtér szerint';

  @override
  String get map_publicKeyPrefix => 'Névfelhasználó kulc-prefix';

  @override
  String get map_markers => 'Jelölők';

  @override
  String get map_showSharedMarkers => 'Mutassa meg a közös jeleket';

  @override
  String get map_showGuessedLocations =>
      'Megjelenítsa a megjósolt csomópontok helyét';

  @override
  String get map_showDiscoveryContacts =>
      'Megjelenítse a Discovery-nál elérhet kontaktokat';

  @override
  String get map_guessedLocation => 'Tippolt hely';

  @override
  String get map_lastSeenTime => 'Utoljára megjelent idő';

  @override
  String get map_sharedPin => 'Gemeinsames PIN-kód';

  @override
  String get map_sharedAt => 'Megosztva';

  @override
  String get map_joinRoom => 'Csatlakozás a szobához';

  @override
  String get map_manageRepeater => 'Ellenőriző eszköz kezelése';

  @override
  String get map_tapToAdd =>
      'Nyomj meg a csomópontokhoz, hogy hozzáadd őket az útvonalhoz.';

  @override
  String get map_runTrace => 'Útvonal követés';

  @override
  String get map_runTraceWithReturnPath => 'Visszaforduljon az eredeti úton.';

  @override
  String get map_removeLast => 'Törölj utolsó';

  @override
  String get map_pathTraceCancelled => 'Az útvonal követés megszakadt.';

  @override
  String get mapCache_title => 'Offline térkép tárolás';

  @override
  String get mapCache_selectAreaFirst =>
      'Válasszon egy területet, amelyet először cache-oljon.';

  @override
  String get mapCache_noTilesToDownload =>
      'Nincsenek letölthető tile-ok ebben a területben.';

  @override
  String get mapCache_downloadTilesTitle => 'Letöltsd a tile-okat';

  @override
  String mapCache_downloadTilesPrompt(int count) {
    return 'Töltse le $count darab tile-t offline használatra?';
  }

  @override
  String get mapCache_downloadAction => 'Letöltés';

  @override
  String mapCache_cachedTiles(int count) {
    return 'Tárolt $count darab';
  }

  @override
  String mapCache_cachedTilesWithFailed(int downloaded, int failed) {
    return 'Cached $downloaded tiles ($failed failed)';
  }

  @override
  String get mapCache_clearOfflineCacheTitle => 'Tiszta offline tárhely';

  @override
  String get mapCache_clearOfflineCachePrompt =>
      'Távolítsa el az összes tárolt térképmegjelenítőt?';

  @override
  String get mapCache_offlineCacheCleared => 'A helyi memóriát töröltük.';

  @override
  String get mapCache_noAreaSelected => 'Nincs kiválasztott terület.';

  @override
  String get mapCache_cacheArea => 'Tároló terület';

  @override
  String get mapCache_useCurrentView => 'Használja a jelenlegi nézetet';

  @override
  String get mapCache_zoomRange => 'Zoom tartomány';

  @override
  String mapCache_estimatedTiles(int count) {
    return 'Becsült kerámiák: $count';
  }

  @override
  String mapCache_downloadedTiles(int completed, int total) {
    return 'Letöltve $completed / $total';
  }

  @override
  String get mapCache_downloadTilesButton => 'Letöltsd a tile-okat';

  @override
  String get mapCache_clearCacheButton => 'Ósztótt adatokat';

  @override
  String mapCache_failedDownloads(int count) {
    return 'Sikertelen letöltések: $count';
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
  String get time_justNow => 'Most';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes perckel ezelőtt';
  }

  @override
  String time_hoursAgo(int hours) {
    return '$hours óva';
  }

  @override
  String time_daysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get time_hour => 'óra';

  @override
  String get time_hours => 'órák';

  @override
  String get time_day => 'nap';

  @override
  String get time_days => 'napok';

  @override
  String get time_week => 'het';

  @override
  String get time_weeks => 'het, hetek';

  @override
  String get time_month => 'hónap';

  @override
  String get time_months => 'hónapok';

  @override
  String get time_minutes => 'percek';

  @override
  String get time_allTime => 'Bármely időpont';

  @override
  String get dialog_disconnect => 'Csatlakozást megszakasztani';

  @override
  String get dialog_disconnectConfirm =>
      'Biztosan szeretné kiírni ezt a készüléket?';

  @override
  String get login_repeaterLogin => 'Ismételt bejelentkezés';

  @override
  String get login_roomLogin => 'Szoba szerverbe való bejelentkezés';

  @override
  String get login_password => 'Jelszó';

  @override
  String get login_enterPassword => 'Adja meg a jelszót';

  @override
  String get login_savePassword => 'Mentse el a jelszót';

  @override
  String get login_savePasswordSubtitle =>
      'A jelszó biztonságosan tárolódik ezen a készüléken.';

  @override
  String get login_repeaterDescription =>
      'Adja meg a repeater (ismétítő) jelszót, hogy hozzáférhessen a beállításokhoz és az állapot információkhoz.';

  @override
  String get login_roomDescription =>
      'Adja meg a belépési kódot, hogy hozzáférhessen a beállításokhoz és az állapot információkhoz.';

  @override
  String get login_routing => 'Útvonal meghatározás';

  @override
  String get login_routingMode => 'Útvonal-kezelési mód';

  @override
  String get login_autoUseSavedPath =>
      'Automatikus (az eddigi útvonal használata)';

  @override
  String get login_forceFloodMode => 'Erőforrás-alapú áramlás mód';

  @override
  String get login_managePaths => 'Útvonalak kezelése';

  @override
  String get login_login => 'Bejelentkezés';

  @override
  String login_attempt(int current, int max) {
    return 'Megpróbálás $current/$max-adik';
  }

  @override
  String login_failed(String error) {
    return 'Belépés sikertelen: $error';
  }

  @override
  String get login_failedMessage =>
      'Belépés sikertelen. Vagy a jelszó helytelen, vagy a hálózati kapcsolat nem létesül.';

  @override
  String get common_reload => 'Újra töltés';

  @override
  String get common_clear => 'Egyértelmű';

  @override
  String path_currentPath(String path) {
    return 'Jelenlegi útvonal: $path';
  }

  @override
  String path_usingHopsPath(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ugrások',
      one: 'ugrás',
    );
    return '$count $_temp0 útvonal használata';
  }

  @override
  String get path_enterCustomPath => 'Adja meg a saját elérési útvonalat';

  @override
  String get path_currentPathLabel => 'Jelenlegi útvonal';

  @override
  String get path_suggestedRoute => 'Suggested route (shortest heard)';

  @override
  String get path_searchRepeaters => 'Search repeaters';

  @override
  String get path_hexPrefixInstructions =>
      'Adja meg a 2 karakteres hexadecimális előtagokat minden lépéshez, tagolva kommával.';

  @override
  String get path_hexPrefixExample =>
      'Példa: A1, F2, 3C (minden csomó az első részét használja a nyilvános kulcsából)';

  @override
  String get path_labelHexPrefixes => 'Út (hex-prefixek)';

  @override
  String get path_helperMaxHops =>
      'A maximális hossz 64 karakter. Minden előző rész 2 hatos számjegyből áll (1 bájt).';

  @override
  String get path_selectFromContacts =>
      'Válasszon a kontaktlista elembek közül:';

  @override
  String get path_noRepeatersFound =>
      'Nincs megtalálva semmilyen ismétlődő vagy helyiség-szolgáltató szervert.';

  @override
  String get path_customPathsRequire =>
      'Az egyedi útvonalaknak szükségük van átjáró pontokra, amelyek képesek üzeneteket továbbítani.';

  @override
  String path_invalidHexPrefixes(String prefixes) {
    return 'Érvénytelen hexadecimális előtagok: $prefixes';
  }

  @override
  String get path_tooLong =>
      'Az út túl hosszú. A maximális engedélyezett lépések száma 64.';

  @override
  String get path_setPath => 'Útvonal meghatározása';

  @override
  String get repeater_management => 'Adatkapcsolás kezelése';

  @override
  String get room_management => 'Szoba-szerver kezelés';

  @override
  String get repeater_guest => 'Adatok a repeaterről';

  @override
  String get room_guest => 'Szoba szerver információk';

  @override
  String get repeater_managementTools => 'Menedzsmentes eszközök';

  @override
  String get repeater_guestTools => 'Vendégek számára elérhető eszközök';

  @override
  String get repeater_status => 'Állapot';

  @override
  String get repeater_statusSubtitle =>
      'Megtekintheted a repeater állapotát, statisztikáit és a környező eszközök adatait.';

  @override
  String get repeater_telemetry => 'Adatvisszaadás';

  @override
  String get repeater_telemetrySubtitle =>
      'Tekintsük a szenzorok és a rendszer állapotának adatát';

  @override
  String get repeater_cli => 'Parancssori felület (CLI)';

  @override
  String get repeater_cliSubtitle => 'Küldj parancsokat a repeaternek.';

  @override
  String get repeater_neighbors => 'Szomszédok';

  @override
  String get repeater_neighborsSubtitle =>
      'Tekintsük a nullás lépésű szomszédokat.';

  @override
  String get repeater_settings => 'Beállítások';

  @override
  String get repeater_settingsSubtitle => 'Állítsa be a repeater paramétereket';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Óra szinkronizálás bejelentkezés után';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Automatikusan küldje el a \"óra szinkronizálás\" üzenetet a sikeres bejelentkezés után.';

  @override
  String get repeater_statusTitle => 'Adatkapcsolódás állapot';

  @override
  String get repeater_routingMode => 'Útvonal-kezelési mód';

  @override
  String get repeater_autoUseSavedPath =>
      'Automatikus (az eddigi útvonal használata)';

  @override
  String get repeater_forceFloodMode => 'Erőforrás-alapú áramlás mód';

  @override
  String get repeater_pathManagement => 'Útvonal-kezelés';

  @override
  String get repeater_refresh => 'Újrafriszol';

  @override
  String get repeater_statusRequestTimeout => 'Az állapotkérés időtúlt.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Hiba a státusz betöltés közben: $error';
  }

  @override
  String get repeater_systemInformation => 'Rendszerinformációk';

  @override
  String get repeater_battery => 'Akku';

  @override
  String get repeater_clockAtLogin => 'Óra (bejelentkezéskor)';

  @override
  String get repeater_uptime => 'A rendszer elérhetősége';

  @override
  String get repeater_queueLength => 'Várakozási sor hossza';

  @override
  String get repeater_debugFlags => 'Hibakeresési beállítások';

  @override
  String get repeater_radioStatistics => 'Rádió statisztika';

  @override
  String get repeater_lastRssi => 'Utolsó RSSI érték';

  @override
  String get repeater_lastSnr => 'Utolsó SNR';

  @override
  String get repeater_noiseFloor => 'Háttérzaj szint';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_chanUtil => 'Csatorna-használat';

  @override
  String get repeater_packetStatistics => 'Csomagok statisztikája';

  @override
  String get repeater_sent => 'Elküldve';

  @override
  String get repeater_received => 'Megérkezett';

  @override
  String get repeater_duplicates => 'Duplák';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days days ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Összesen: $total, Árvíz: $flood, Közvetlen: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Összesen: $total, Árvíz: $flood, Közvetlen: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Áradás: $flood, Közvetlen: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Összesen: $total';
  }

  @override
  String get repeater_settingsTitle => 'Adatátvisszaadási beállítások';

  @override
  String get repeater_basicSettings => 'Alapbeállítások';

  @override
  String get repeater_repeaterName => 'Adóállomás neve';

  @override
  String get repeater_repeaterNameHelper => 'Ez a repeater neve';

  @override
  String get repeater_adminPassword => 'Adminisztrátori jelszó';

  @override
  String get repeater_adminPasswordHelper => 'Teljes jogosultságú jelszó';

  @override
  String get repeater_guestPassword => 'Vendég felhasználói név/jelszó';

  @override
  String get repeater_guestPasswordHelper =>
      'Csak olvasási jogosítást biztosító jelszó';

  @override
  String get repeater_radioSettings => 'Rádióbeállítások';

  @override
  String get repeater_frequencyMhz => 'Frekvencia (MHz)';

  @override
  String get repeater_frequencyHelper => '300–2500 MHz';

  @override
  String get repeater_txPower => 'TX Power';

  @override
  String get repeater_txPowerHelper => '1-30 dBm';

  @override
  String get repeater_bandwidth => 'Adatkapacitás';

  @override
  String get repeater_spreadingFactor => 'Terjesztési tényező';

  @override
  String get repeater_codingRate => 'Kódolási sebesség';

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
  String get repeater_locationSettings => 'Helyszínbeállítások';

  @override
  String get repeater_latitude => 'Nyugat–keleti szélesség';

  @override
  String get repeater_latitudeHelper => 'Desztes fokok (pl. 37,7749)';

  @override
  String get repeater_longitude => 'hosszúság';

  @override
  String get repeater_longitudeHelper => 'Desztes fokok (pl. -122.4194)';

  @override
  String get repeater_features => 'Jellemzők';

  @override
  String get repeater_packetForwarding => 'Csomagok továbbítás';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Engedje, hogy a repeater továbbítsa a csomagokat.';

  @override
  String get repeater_guestAccess => 'Vendégek számára elérhető';

  @override
  String get repeater_guestAccessSubtitle =>
      'Engedje meg a vendégek számára, hogy csak olvassák a tartalmat';

  @override
  String get repeater_privacyMode => 'Adatvédelem mód';

  @override
  String get repeater_privacyModeSubtitle =>
      'Elrejtse a nevét/a helyszínt az űrlapon';

  @override
  String get repeater_advertisementSettings => 'Reklámbeállítások';

  @override
  String get repeater_localAdvertInterval => 'Helyi hirdetés időtartama';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes perc';
  }

  @override
  String get repeater_floodAdvertInterval => 'Vízosztály-hirdetés időtartama';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours óra';
  }

  @override
  String get repeater_encryptedAdvertInterval => 'Kódolt hirdetés-szünet';

  @override
  String get repeater_dangerZone => 'Veszélyzóna';

  @override
  String get repeater_rebootRepeater => 'Újraindítás';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Indítsa újra a repeater-t.';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Biztosan szeretné újraindítani ezt a repeatert?';

  @override
  String get repeater_regenerateIdentityKey =>
      'Újra generálja az azonosító kulcsot';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Új nyilvános/személyes kulcs-párt generáljon';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Ez új azonosítást fog létrehozni a repeater számára. Folytatni?';

  @override
  String get repeater_eraseFileSystem => 'Törölje a fájlrendszert';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formázza a duplázó fájlrendszert.';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'FIGYELEM: Ez törli az összes adatot a repeater-en. Ez nem visszafordítható!';

  @override
  String get repeater_eraseSerialOnly =>
      'Az Erase funkció csak a soros konzolon érhető el.';

  @override
  String repeater_commandSent(String command) {
    return 'Parancs elküldve: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Hibás parancs küldés: $error';
  }

  @override
  String get repeater_confirm => 'Beküldve';

  @override
  String get repeater_settingsSaved => 'Beállítások sikeresen mentve';

  @override
  String get repeater_rxGain => 'Nagyobb RX-jel erősítés';

  @override
  String get repeater_rxGainHelper =>
      'Magasabb érzékenység, nagyobb áramfelvétel (csak SX1262/SX1268 esetén)';

  @override
  String get repeater_refreshRxGain => 'Újraindított, fokozott RX hatás';

  @override
  String get repeater_multiAcks => 'Többszörös visszaigazolások';

  @override
  String get repeater_multiAcksSubtitle =>
      'Ismerje el üzeneteket több úton is, hogy biztosítsa a jobb átadást.';

  @override
  String get repeater_refreshMultiAcks =>
      'Frissítse a többször is kapott visszaigazolásokat.';

  @override
  String get repeater_networkHealth => 'Hálózati állapot';

  @override
  String get repeater_loopDetect => 'Ciklusok azonosítása';

  @override
  String get repeater_loopDetectHelper =>
      'Készíts olyan \"vízfolyást\" megjelenítő csomagokat, amelyek úgy néznek ki, mint egy hibaút.';

  @override
  String get repeater_loopDetectOff => 'Le, kikap';

  @override
  String get repeater_loopDetectMinimal => 'Minimális';

  @override
  String get repeater_loopDetectModerate => 'Közepes';

  @override
  String get repeater_loopDetectStrict => 'Szigorú';

  @override
  String get repeater_dutyCycle => 'Munka- és pihenőidő aránya';

  @override
  String get repeater_dutyCycleHelper =>
      'A maximális időszámítás százalékos aránya';

  @override
  String repeater_dutyCyclePercent(int percent) {
    return '$percent%';
  }

  @override
  String get repeater_ownerInfo => 'Üzemeltető információ';

  @override
  String get repeater_ownerInfoHelper =>
      'A nyilvánosan elérhető metadatak a repeaterhez';

  @override
  String get repeater_refreshOwnerInfo => 'Frissítse az üzemeltető adatokat';

  @override
  String get repeater_floodMax => 'A vízmaximumos ugrások';

  @override
  String get repeater_floodMaxHelper =>
      'A legmagasabb szám, amely egy vízszint-csomagban szerepelhet (0-64)';

  @override
  String get repeater_advancedSettings => 'Haladó';

  @override
  String get repeater_advancedSettingsSubtitle =>
      'Erkélő kapcsolók tapasztalt kezelők számára';

  @override
  String get repeater_pathHashMode => 'Út-hash mód';

  @override
  String get repeater_pathHashModeHelper =>
      'A byte-ok, amelyek az alábbi repeater-ek azonosítójának kódolására szolgálnak a flood-útvonal/ciklus-észlelő címkékben. 0=1 byte (256 azonosító, akár 64 útvonal), 1=2 byte (65 000 azonosító, akár 32 útvonal), 2=3 byte (16 millió azonosító, akár 21 útvonal). A v1.13-as verziótól kezdődően és az azt követő verziókban a több byte-os útvonalak megszűntek – csak egyetlen útvonal létesül, miután a hálózat a v1.14-es verzióra vagy az azt követő verzióra frissült.';

  @override
  String get repeater_txDelay => 'Flood TX késés';

  @override
  String get repeater_txDelayHelper =>
      'Újraküldési intervallum árvíz esetén, amely a csomag átviteli idejének (0-2, alapérték 0,5) szorzata. Minél nagyobb az érték, annál kevesebb ütközés, de lassabb a továbbítás.';

  @override
  String get repeater_directTxDelay => 'Közvetlen TX késés';

  @override
  String get repeater_directTxDelayHelper =>
      'A közvetlen (nem tömeges) forgalomhoz tartozó adatcsomagok újrádiózására szolgáló intervallum, amely a csomag átviteli idejének (0-2, alapértelmezett érték 0,3) szorzata.';

  @override
  String get repeater_intThresh => 'Interferencia határ';

  @override
  String get repeater_intThreshHelper =>
      'A határt a rádió zajszintjének kalibrálására állították, így elutasítja a fenti szint feletti interferenciákat. 0 kikapcsol – csak akkor állítsa be, ha zajos frekvencián RX hibákat észlel.';

  @override
  String get repeater_agcResetInterval => 'AGC visszazárási intervallum';

  @override
  String get repeater_agcResetIntervalHelper =>
      'Mennyi időnként kell a rádió automatikus hangerőszabályozását visszaállítani, hogy kijavítsa a problémát? A visszaállítás időtartama: másoderek, amely 4-szeresével osztható. A 0 érték a periodikus visszaállítás kikapcsolását jelzi.';

  @override
  String get repeater_actionsTitle => 'Tevékenységek';

  @override
  String get repeater_sendAdvert => 'Eljuttass flood hirdetést';

  @override
  String get repeater_sendAdvertSubtitle =>
      'Terjesztse egy árvíz elleni reklámot a hálózaton keresztül.';

  @override
  String get repeater_sendAdvertZeroHop => 'Küldj egy közvetlen hirdetést';

  @override
  String get repeater_sendAdvertZeroHopSubtitle =>
      'Adja közzé egyetlen átjáró hirdetést (nincs átjátszás).';

  @override
  String get repeater_clockSync => 'Synchronizálja az órát';

  @override
  String get repeater_clockSyncSubtitle =>
      'Állítsa be a telefon időzítését a repeaterhez.';

  @override
  String repeater_actionSucceeded(String action) {
    return '$action sikert aratott';
  }

  @override
  String repeater_actionFailed(String action, String error) {
    return '$action sikertelen: $error';
  }

  @override
  String get repeater_settingsSavedRebootNeeded =>
      'Beállítások mentve – újraindítsa a repeatert, hogy alkalmazza';

  @override
  String repeater_settingsPartialFailure(String failures) {
    return 'Bizonyos beállítások nem sikerültek: $failures';
  }

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Hibás beállítások mentése: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Visszaállítás az alapértékekre';

  @override
  String get repeater_refreshRadioSettings => 'Frissítse a rádió beállításait';

  @override
  String get repeater_refreshTxPower => 'Újraindítás TX-támogatással';

  @override
  String get repeater_refreshPacketForwarding =>
      'Csomagok továbbításának frissítése';

  @override
  String get repeater_refreshGuestAccess => 'Újraindítás vendégHozzáférés';

  @override
  String get repeater_refreshPrivacyMode =>
      'Visszaállítás a magánéletvédő módra';

  @override
  String repeater_refreshed(String label) {
    return '$label frissítve';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Hiba a $label frissítés közben';
  }

  @override
  String get repeater_cliTitle => 'CLI (parancssori felület)';

  @override
  String get repeater_debugNextCommand => 'Hibakeresés, következő parancs';

  @override
  String get repeater_commandHelp => 'Segítség';

  @override
  String get repeater_clearHistory => 'Egyértelmű történet';

  @override
  String get repeater_noCommandsSent => 'Még egyik parancsot sem küldtünk.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Írja be a parancsot alább, vagy használja a gyors parancsokat.';

  @override
  String get repeater_enterCommandHint => 'Írja be a parancsot...';

  @override
  String get repeater_previousCommand => 'Előző parancs';

  @override
  String get repeater_nextCommand => 'Következő parancs';

  @override
  String get repeater_enterCommandFirst => 'Add meg először egy parancsot';

  @override
  String get repeater_cliCommandFrameTitle => 'CLI parancssor felépítése';

  @override
  String repeater_cliCommandError(String error) {
    return 'Hiba: $error';
  }

  @override
  String repeater_cliCommandTimeout(String seconds) {
    return 'Command timed out after $seconds seconds';
  }

  @override
  String get repeater_cliQuickGetName => 'Kapcsold össze a nevet';

  @override
  String get repeater_cliQuickGetRadio => 'Szerezd a rádiót';

  @override
  String get repeater_cliQuickGetTx => 'Szerezd a TX-t';

  @override
  String get repeater_cliQuickNeighbors => 'Szomszédok';

  @override
  String get repeater_cliQuickVersion => 'Verzió';

  @override
  String get repeater_cliQuickAdvertise => 'Hirdetés';

  @override
  String get repeater_cliQuickClock => 'óra';

  @override
  String get repeater_cliQuickClockSync => 'Óra szinkronizálás';

  @override
  String get repeater_cliQuickDiscovery => 'Fedezd fel a szomszédokat';

  @override
  String get repeater_cliHelpAdvert => 'Elküldi egy hirdetési csomagot';

  @override
  String get repeater_cliHelpReboot =>
      'Újraindítja a készüléket. (Kérjük, vegye figyelembe, hogy valószínűleg \"Időhiba\" üzenetet fog kapni, ami normális)';

  @override
  String get repeater_cliHelpClock =>
      'A jelenlegi időt mutatja az egyes eszközök karórája alapján.';

  @override
  String get repeater_cliHelpPassword =>
      'Új adminisztrációs jelszót állít be a eszköz számára.';

  @override
  String get repeater_cliHelpVersion =>
      'Megjeleníti a készülék verzióját és a szoftver verziószámát.';

  @override
  String get repeater_cliHelpClearStats =>
      'Visszaállítja a különböző statisztikai mérőszámokat a nullára.';

  @override
  String get repeater_cliHelpSetAf => 'Beállítja az idő-szabályozási tényezőt.';

  @override
  String get repeater_cliHelpSetTx =>
      'Beállítja a LoRa átviteli teljesítményt dBm-ben (a rendszer újraindításával alkalmazható).';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Engedélyezi vagy tiltja meg a repeater szerepet ezen a csomón.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Szoba szerver) Ha \"igen\", akkor üres jelszóval történő bejelentkezés engedélyezett lesz, de nem lehet üzeneteket küldeni a szobában. (Csak olvasási funkció)';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Beállítja a bejövő adatcsomagok maximális számát (ha ez a érték nagyobb vagy egyenlő a maximális értékkel, a csomag nem továbbítódik).';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Beállítja az interferencia határértéket (dB-ben). Az alapérték 14. Ha 0-ra állítja, kiküntheti a csatornák közötti interferencia detektálást.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Beállítja az intervallumot, amely a \"Automatikus gain\" szabályozó újraindításához szükséges. Beállítás értéke 0, ha a funkciót le kell tiltani.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Engedélyezi vagy kikapcsolja a „dupla visszaigazolás” funkciót.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Beállítja az időzítő intervallumot percenként, hogy egy helyi (nincs átjáró) hirdetési csomagot küldjen. Beállítás értéke 0, ha a funkciót le szeretné tiltani.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Beállítja az időzítő intervallumot órában, hogy egy \"áramló\" hirdetési üzenetet küldjön. Beállítás értéke 0, ha a funkciót kikapcsolni kell.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Beállítja/frissíti a vendég felhasználói fiókot. (Ez lehetővé teszi a visszatérő felhasználók számára, hogy a \"Statistika lekérdezése\" kérést elküldjék)';

  @override
  String get repeater_cliHelpSetName => 'Megadja az űrlap neve.';

  @override
  String get repeater_cliHelpSetLat =>
      'Beállítja az hirdetés térképen megjelenő pont koordinátájának (tizedes fokokban) a latitude-ját.';

  @override
  String get repeater_cliHelpSetLon =>
      'Beállítja az hirdetés térképen megjelenő hosszúság koordinátát (tizedes fokokban).';

  @override
  String get repeater_cliHelpSetRadio =>
      'Teljesen új rádióparamétereket állít be, és azokat a beállításokba menti. Az alkalmazásához \"újraindítás\" parancs szükséges.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Beállítások (kísérleti): Alapérték (legalább 1 értékre kell állítani, hogy hatás legyen), amely alapján a fogadott csomagokhoz enyhe késést alkalmazunk, a jelet ereje/pontszám alapján. 0-ra állítva a funkciót lekapcsoljuk.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Beállítja egy tényezőt, amely a légköri idővel szorozva, egy áramlás-üzem módú csomaghoz, valamint egy véletlenszerű slot-rendszerhez, hogy késleltesse a továbbítását. (az ütközések valószínűségének csökkentése érdekében)';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Hasonló a txdelay-hez, de ebben az esetben egy véletlenszerű késést alkalmazunk a közvetlen módú csomagok továbbításakor.';

  @override
  String get repeater_cliHelpSetBridgeEnabled =>
      'Engedélyez/Tiltás a híd funkciójának.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Állíts be egy késleztatást a csomagok újbóli továbbításakor.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Döntse el, hogy a híd fogadott vagy elküldött csomagokat fogja-e továbbítani.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Állítsa be a soros kommunikáció sebességét az RS232 hídok számára.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Állítsa be a titkos kapcsolatot az ESPNOW hídokhoz.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Lehetővé teszi a felhasználónak, hogy egyedi tényezőt állíts be a riportolt akkumulátor feszültségének módosításához (ez csak bizonyos alkatrészeken támogatott).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Időjárás szerinti rádióparamétereket állít be a megadott időtartamra, majd visszaállítja az eredeti beállításokat. (Nem menti a beállításokat a beállítások részben).';

  @override
  String get repeater_cliHelpSetPerm =>
      'A ACL-t módosítja. Ha a \"permissions\" érték 0, akkor eltávolítja a megfelelő bejegyzést (a pubkey előtag alapján). Új bejegyzést hoz létre, ha a pubkey-hex teljes hossza, és jelenleg nem szerepel az ACL-ben. A bejegyzést frissíti a megfelelő pubkey előtag alapján. A engedélyek különbözőek a különböző firmware szerepek között, de az alsó 2 bit a következő értékeket képviseli: 0 (Vendég), 1 (Csak olvasás), 2 (Olvasás és írás), 3 (Adminisztrátor)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Kapcsolatok: hid típusú, RS232, ESPNOW';

  @override
  String get repeater_cliHelpLogStart =>
      'Elindítja a csomagok naplózását a fájlrendszerbe.';

  @override
  String get repeater_cliHelpLogStop =>
      'Megállítja a csomagok naplózását a fájlrendszerbe.';

  @override
  String get repeater_cliHelpLogErase =>
      'Törli a fájlrendszerből a csomagok log-fájljait.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Mutat egy listát, amely tartalmazza a más repeater-ek által hallott adatok listáját, amelyek 0-hop hirdetések révén érhetők el. Minden sor az alábbi formát követi: id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Törli az első, a megadott kulcs-prefix (hexadecimális formában) alapján megegyező bejegyzést a szomszédok listájából.';

  @override
  String get repeater_cliHelpRegion =>
      '(sorozat) Lista az összes meghatározott területet és a jelenlegi árvízvédelmi engedélyeket.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'FIGYELEM: ez egy speciális, több parancsot tartalmazó futtatás. Minden következő parancs egy területtel kapcsolatos, amely egyenletes szóközökkel (a szülő-gyermek kapcsolatot jelző) megkülönböztethető. A parancs végrehajtása egy üres sor/parancs küldésével történik.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Keresések egy adott név előtérrel (vagy \"*\" globális hatókörre). Válasz: \"-> region-név (szülő-név) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Hozzáad vagy frissíti egy régió definíciót megadott néven.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Eltávolítja a megadott nevet használó régió-definíciót. (pontosan meg kell egyeznie, és nem lehet gyermekrégiója)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Beállítja a megadott területre vonatkozó \"víz\" jogosultságot. (A globális/régi beállítások esetén a \"*\" jelölő)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Eltávolítja a megadott területre vonatkozó \"F\"lood (víz) engedélyt. (FIGYELEM: jelenleg nem javasolt ezt a globális/régi verzióban használni!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Visszaállítja a jelenlegi „otthoni” régiót. (Ez a beállítás még nem került alkalmazásra, csak jövőbeli használatra fenyelve)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Beállítja a \"házi\" régiót.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Megőrzi a régió listát/térképet a tárolóban.';

  @override
  String get repeater_cliHelpGps =>
      'Megadja a GPS állapotát. Ha a GPS kikapcsolva van, akkor csak \"ki\" választot ad, ha be van, akkor \"be\", \"állapot\", \"pozíció\", \"satellitok száma\" értékeket ad.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Engedi a GPS működés állapotát.';

  @override
  String get repeater_cliHelpGpsSync =>
      'A hálózati időt az GPS óra időjével szinkronizálja.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Beállítja a węsz pozícióját GPS koordináták alapján, és menti a beállításokat.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Adja meg a hirdetés konfigurációjának helyszín-információját:\n- none: ne tartalmazza a helyszínt a hirdetésekben\n- share: megosztja a GPS-helyszínt (SensorManager-ből)\n- prefs: hirdeti a beállításokban tárolt helyszínt';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Beállítja a hirdetés helyszín-specifikus beállításait.';

  @override
  String get repeater_commandsListTitle => 'Parancsok listája';

  @override
  String get repeater_commandsListNote =>
      'FIGYELEM: a különböző \"set ...\" parancsok mellett létezik egy \"get ...\" parancs is.';

  @override
  String get repeater_general => 'Általános';

  @override
  String get repeater_settingsCategory => 'Beállítások';

  @override
  String get repeater_bridge => 'Híd';

  @override
  String get repeater_logging => 'Naplózás';

  @override
  String get repeater_neighborsRepeaterOnly =>
      'Szomszédok (Csak ismétlő funkció)';

  @override
  String get repeater_regionManagementRepeaterOnly =>
      'Regionális menedzsment (Csak egyirányú kommunikáció)';

  @override
  String get repeater_regionNote =>
      'Region-specifikus parancsokat vezettek be a régiók definiálására és a hozzájuk tartozó engedélyek kezelésére.';

  @override
  String get repeater_gpsManagement => 'GPS-vezérlés';

  @override
  String get repeater_gpsNote =>
      'Az GPS-al kapcsolatos funkciók lehetővé teszik a helyszín-személyesítéssel kapcsolatos feladatok kezelését.';

  @override
  String get repeater_getCategory => 'Szereplő értékek';

  @override
  String get repeater_powerMgmt =>
      'Energiahatékonyság, energiafelhasználás optimalizálása';

  @override
  String get repeater_sensors => 'Érzékelők';

  @override
  String get repeater_cliHelpPowerOff =>
      'Át kapcsolja a készüléket. (nincs válasz elvárás)';

  @override
  String get repeater_cliHelpClkReboot =>
      'Visszaállítja az órát egy ismert időpontra, majd újraindítja a készüléket.';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Küld egy közvetlen szomszédoknak szóló hirdetést, amely közvetlen kapcsolatot igényel.';

  @override
  String get repeater_cliHelpStartOta =>
      'Elindítja a vezeték nélküli útvonalon történő firmware frissítést a támogatott kártyákon.';

  @override
  String get repeater_cliHelpTime =>
      'Beállítja a eszköz óráját a megadott Unix-időpont (Unix epoch) időpontra. Az óra nem tud visszanyúlni.';

  @override
  String get repeater_cliHelpBoard =>
      'Megjeleníti a gyártó nevét/a hardver azonosítóját.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Kérést küld a közeli eszközöknek, hogy azok is megtalálják egymást. (Csak egy repeater eszköz számára)';

  @override
  String get repeater_cliHelpPowersaving =>
      'Megmutatja, hogy a takarékos üzemmód engedélyezve van-e vagy nem.';

  @override
  String get repeater_cliHelpPowersavingOnOff =>
      'Engedélyezi vagy kikapcsolja a takarékos üzemmódot (ha támogatott).';

  @override
  String get repeater_cliHelpErase =>
      '(Csak sorozatban) Formázza a eszköz fájlrendszerét. Eltávolítja az összes beállítást és a kapcsolatokat.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Beállítja a maximális engedélyezett átviteli időtartamot százalékban (1-100). Belsőleg módosítja az időtartam-szabályozást.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      '(Csak sorozatban) Cseréli a eszköz egyedi kulcsát. Az alkalmazáshoz újraindítás szükséges. Új nyilvános kulcsot generál.';

  @override
  String get repeater_cliHelpSetRadioRxGain =>
      '(Csak SX126x család) A növelt RX erősítést be- és kikapcsolható, így a nagyobb áramfelvétel esetén is javítható a érzékenység.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Megadja az üvegezésben megjelenő tulajdonos elérhetőségeinek szövegét. Használja a \'|\' karaktert új sorok elválasztására.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Beállítja a hálózati útvonal-hash módot. 0 = régebbi, 1 = szabványos, 2 = szigorú. Hatással van a hálózati útvonalak megadatalására.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Beállítja a hibaforrás-keresés érzékenységét: kikapcsolva, minimális, közepes vagy szigorú.';

  @override
  String get repeater_cliHelpSetFreq =>
      '(Csak soros mód) Gyorsan beállítja a frekvenciát. A rendszer újraindítás szükséges. A teljes rádióparaméterek beállításához a \"rádió beállítás\" funkciót javaslom.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      '(Csak ESPNow híd esetén) Beállítja a híd által használt WiFi-csatornát (1-14).';

  @override
  String get repeater_cliHelpGetName =>
      'Megjeleníti a konfigurált csomópont nevét.';

  @override
  String get repeater_cliHelpGetRole =>
      'Megmutatja a firmware funkcióját (repeater, szobai szerver stb.).';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Megjeleníti a eszköz nyilvános kulcsát.';

  @override
  String get repeater_cliHelpGetPrvKey =>
      '(Csak soros mód) Megjeleníti a eszköz privát kulcsát. Kezelje titkos információként.';

  @override
  String get repeater_cliHelpGetRepeat =>
      'Megmutatja, hogy a csomagok továbbításának (repeater funkció) engedélyezve van-e vagy nem.';

  @override
  String get repeater_cliHelpGetTx =>
      'Megmutatja a jelenlegi TX (átvitel) teljesítményt dBm-ben.';

  @override
  String get repeater_cliHelpGetFreq =>
      'Megjeleníti a konfigurált rádiófrekvenciát MHz-ben.';

  @override
  String get repeater_cliHelpGetRadio =>
      'Megjeleníti az összes rádióparamétert: frekvencia, sávszélesség, széttétező tényező, kódolási ráta.';

  @override
  String get repeater_cliHelpGetRadioRxGain =>
      '(Csak SX126x családra) Megjeleníti az RX erősítés állapotát.';

  @override
  String get repeater_cliHelpGetAf => 'Megmutatja az aktuális időadó tényezőt.';

  @override
  String get repeater_cliHelpGetDutyCycle =>
      'Megmutatja az aktuális engedélyezett működési ciklust százalékban.';

  @override
  String get repeater_cliHelpGetIntThresh =>
      'Megmutatja a csatornák közötti interferencia szintjét dB-ben.';

  @override
  String get repeater_cliHelpGetAgcResetInterval =>
      'Megmutatja az AGC (automatikus gain-kontroll) visszaállítási időt másodpercekben.';

  @override
  String get repeater_cliHelpGetMultiAcks =>
      'Megmutatja, hogy a kettős visszaigazolás (double-ACK) mód engedélyezve van-e (1), vagy kikapcsolva (0).';

  @override
  String get repeater_cliHelpGetAllowReadOnly =>
      'Megmutatja, hogy a vendég csak olvasási jogosítást engedélyez-e.';

  @override
  String get repeater_cliHelpGetAdvertInterval =>
      'Megmutatja a helyi hirdetés időtartamát percenként.';

  @override
  String get repeater_cliHelpGetFloodAdvertInterval =>
      'Megmutatja az aktuális időzítést, amikor megjelenik a vízparti reklám, órákonként.';

  @override
  String get repeater_cliHelpGetGuestPassword =>
      'Megjeleníti a konfigurált vendégjelszót.';

  @override
  String get repeater_cliHelpGetLat => 'Megjeleníti a beállított szélességet.';

  @override
  String get repeater_cliHelpGetLon => 'Megjeleníti a beállított hosszúságot.';

  @override
  String get repeater_cliHelpGetRxDelay =>
      'Megmutatja az alapértéket a késéshez.';

  @override
  String get repeater_cliHelpGetTxDelay =>
      'Megmutatja a vízszint-érzékelő jelátviteli késésének tényezőjét.';

  @override
  String get repeater_cliHelpGetDirectTxDelay =>
      'Megmutatja a közvetlen módban használt késés tényezőt.';

  @override
  String get repeater_cliHelpGetFloodMax =>
      'Megmutatja a maximális vízszint-emelkedés mértékét.';

  @override
  String get repeater_cliHelpGetOwnerInfo =>
      'Megjeleníti az tulajdonos elérhetőségének szövegét.';

  @override
  String get repeater_cliHelpGetPathHashMode =>
      'Megjeleníti a hash-alapú mód (0/1/2) beállításokat.';

  @override
  String get repeater_cliHelpGetLoopDetect =>
      'Mutatja a cikkszám-azonosító érzékenységet.';

  @override
  String get repeater_cliHelpGetAcl =>
      '(Csak sorozat) A repeateren található hozzáférési szabályok listája.';

  @override
  String get repeater_cliHelpGetBridgeEnabled =>
      'Megmutatja, hogy a híd engedélyezve van-e.';

  @override
  String get repeater_cliHelpGetBridgeDelay =>
      'Megmutatja a hídon bekövetkező késést másodpercben.';

  @override
  String get repeater_cliHelpGetBridgeSource =>
      'Megmutatja, hogy a híd RX vagy TX csomagokat fogad-e.';

  @override
  String get repeater_cliHelpGetBridgeBaud =>
      '(Csak RS232 híd) Megjeleníti a híd sebességét.';

  @override
  String get repeater_cliHelpGetBridgeChannel =>
      '(Csak ESPNow híd) Megjeleníti a híd által használt WiFi csatornát.';

  @override
  String get repeater_cliHelpGetBridgeSecret =>
      '(Csak ESPNow híd esetén) Megjeleníti a híd által megosztott titkos kulcsot.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      '(Csak NRF52 esetén) Megjeleníti a bootloader verzióját.';

  @override
  String get repeater_cliHelpGetAdcMultiplier =>
      'A bemeneti feszültség-átalakító (akkumulátor-feszültség-szabályozó) működését mutatja.';

  @override
  String get repeater_cliHelpGetPwrMgtSupport =>
      'Megállapítja, hogy a felügyelet rendelkezik-e energiahatékonysági támogatással.';

  @override
  String get repeater_cliHelpGetPwrMgtSource =>
      'Megmutatja az aktuális energiaforrást: külső vagy akkumulátor.';

  @override
  String get repeater_cliHelpGetPwrMgtBootReason =>
      'Megjeleníti az utolsó újraindítás és leállítás okait.';

  @override
  String get repeater_cliHelpGetPwrMgtBootMv =>
      'Megjeleníti a rendszerindításkor mért akkumulátor feszültséget millivoltban (mV).';

  @override
  String get repeater_cliHelpSensorGet =>
      'Beolvas egy felhasználó által definiált szenzor beállítást kulcs segítségével.';

  @override
  String get repeater_cliHelpSensorSet =>
      'Egyedi szenzorbeállítások létrehozása.';

  @override
  String get repeater_cliHelpSensorList =>
      'Összesíti az összes egyedi szenzor beállításot, oldalanként, opcionális kezdő index alapján.';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Megmutatja a jelenlegi alapértelmezett régió határait.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Beállítja az alapértelmezett régió hatókörét. Használja a \"<null>\" értéket a törléshez.';

  @override
  String get repeater_cliHelpRegionListAllowed =>
      'Felhasználható területek, ahol árvíz esetén forgalmat engedélyeznek.';

  @override
  String get repeater_cliHelpRegionListDenied =>
      'Felhasznál, amelyek elutasítják a árvíz okozta forgalmat.';

  @override
  String get repeater_cliHelpStatsPackets =>
      '(Csak sorozat) A csomagok szintjén történő statisztikát mutat.';

  @override
  String get repeater_cliHelpStatsRadio =>
      '(Csak sorozat) Mutat rádióstatisztikákat.';

  @override
  String get repeater_cliHelpStatsCore =>
      '(Csak soros mód) A főfirmware-adatokat mutatja.';

  @override
  String get telemetry_receivedData => 'Kapott adatokat a szenzorokról';

  @override
  String get telemetry_requestTimeout => 'Az adatkapcsolati kérés sikertelen.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Hiba az adatok begyűjtésében: $error';
  }

  @override
  String get telemetry_noData => 'Nincsenek elérhető telemetriadatok.';

  @override
  String telemetry_channelTitle(int channel) {
    return '$channel csatorna';
  }

  @override
  String get telemetry_batteryLabel => 'Akku';

  @override
  String get telemetry_voltageLabel => 'Feszültség';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU hőmérséklet';

  @override
  String get telemetry_temperatureLabel => 'Hőmérséklet';

  @override
  String get telemetry_currentLabel => 'Jelenlegi';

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
    return '$celsius °C / $fahrenheit °F';
  }

  @override
  String get telemetry_digitalInputLabel => 'Digitális bemenet';

  @override
  String get telemetry_digitalOutputLabel => 'Digitális kimenet';

  @override
  String get telemetry_analogInputLabel => 'Analóg bemenet';

  @override
  String get telemetry_analogOutputLabel => 'Analóg kimenet';

  @override
  String get telemetry_genericLabel => 'Általános érzékelő';

  @override
  String get telemetry_luminosityLabel => 'Fényerő';

  @override
  String get telemetry_presenceLabel => 'Jelenlét';

  @override
  String get telemetry_humidityLabel => 'Páratartalom';

  @override
  String get telemetry_accelerometerLabel => 'Gyorsulásmérő';

  @override
  String get telemetry_pressureLabel => 'Nyomás';

  @override
  String get telemetry_altitudeLabel => 'Magasság';

  @override
  String get telemetry_frequencyLabel => 'Frekvencia';

  @override
  String get telemetry_percentageLabel => 'Százalék';

  @override
  String get telemetry_concentrationLabel => 'Koncentráció';

  @override
  String get telemetry_powerLabel => 'Teljesítmény';

  @override
  String get telemetry_distanceLabel => 'Távolság';

  @override
  String get telemetry_energyLabel => 'Energia';

  @override
  String get telemetry_directionLabel => 'Irány';

  @override
  String get telemetry_timeLabel => 'Idő';

  @override
  String get telemetry_gyrometerLabel => 'Giroszkóp';

  @override
  String get telemetry_colourLabel => 'Szín';

  @override
  String get telemetry_gpsLabel => 'GPS';

  @override
  String get telemetry_switchLabel => 'Kapcsoló';

  @override
  String get telemetry_polylineLabel => 'Töröttvonal';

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
  String get telemetry_autoFetchQuantity => 'Kérések száma';

  @override
  String get telemetry_error => 'Nem sikerült lekérni az adatokat';

  @override
  String get neighbors_receivedData => 'Kapott szomszédok adatait';

  @override
  String get neighbors_requestTimedOut =>
      'A szomszédok kérik, hogy tiltsák le a kamerát.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Hiba a szomszédok betöltésében: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Ismétlő eszközök, szomszédok';

  @override
  String get neighbors_noData => 'Nincsenek elérhető szomszédokról adatok.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Tudatlan $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Értsd: $time sitten';
  }

  @override
  String get channelPath_title => 'Csomagok útvonala';

  @override
  String get channelPath_viewMap => 'Megtekinthető térkép';

  @override
  String get channelPath_otherObservedPaths => 'Egyéb megfigyelt utak';

  @override
  String get channelPath_repeaterHops => 'Adat továbbító lépések';

  @override
  String get channelPath_noHopDetails =>
      'Ez a csomag nem tartalmaz részletes információkat a \"hop\" (vagy más hasonló) szót használó kifejezésekről.';

  @override
  String get channelPath_messageDetails => 'Üzenet részletei';

  @override
  String get channelPath_senderLabel => 'Megküldő';

  @override
  String get channelPath_timeLabel => 'Idő';

  @override
  String get channelPath_repeatsLabel => 'Ismétli';

  @override
  String channelPath_pathLabel(int index) {
    return 'Útvonal $index';
  }

  @override
  String get channelPath_observedLabel => 'Megfigyelt';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Megfigyelt útvonal: $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Nincs helyszínadat.';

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
  String get channelPath_unknownPath => 'Megfejt';

  @override
  String get channelPath_floodPath => 'Árvíz';

  @override
  String get channelPath_directPath => 'Közvetlen';

  @override
  String channelPath_observedZeroOf(int total) {
    return '0-ból $total';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed of $total hops';
  }

  @override
  String get channelPath_mapTitle => 'Útvonal térkép';

  @override
  String get channelPath_noRepeaterLocations =>
      'Ez a útvonal nem támogat repeater-t.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Útvonal $index (Elsődleges)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Út';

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
  String get channelPath_observedPathHeader => 'Megfigyelt útvonal';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Ez a csomag nem tartalmaz részletes információkat a szállításhoz.';

  @override
  String get channelPath_unknownRepeater => 'Tudatlan erősítő';

  @override
  String get community_title => 'Helyi közösség';

  @override
  String get community_create => 'Teremtsd meg a közösséget';

  @override
  String get community_createDesc =>
      'Légyon létre egy új közösséget, és osszák meg QR-kód segítségével.';

  @override
  String get community_join => 'Csatlakozjon';

  @override
  String get community_joinTitle => 'Csatlakozzon a közösséghez';

  @override
  String community_joinConfirmation(String name) {
    return 'Szeretne csatlakozni a közösséghez, $name?';
  }

  @override
  String get community_scanQr => 'QR-kód olvasó a közösség számára';

  @override
  String get community_scanInstructions =>
      'Fordítsa a kamerát egy közösségi QR-kód irányába.';

  @override
  String get community_showQr => 'Megjelenítse a QR-kódot';

  @override
  String get community_publicChannel => 'Összetartó, közösségi';

  @override
  String get community_hashtagChannel => 'Helyi hashtaget';

  @override
  String get community_name => 'Helyi közösség neve';

  @override
  String get community_enterName => 'Kérjük, a közösség nevét írja be.';

  @override
  String community_created(String name) {
    return 'A \"$name\" nevű közösség létrehozva';
  }

  @override
  String community_joined(String name) {
    return 'Csatlakozott a $name közösséghez';
  }

  @override
  String get community_qrTitle => 'Osszpontosítás a közösségben';

  @override
  String community_qrInstructions(String name) {
    return 'Scanned this QR-kódot, hogy csatlakozhat a $name csoporthoz.';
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
      'A közösségi hashtagekhez tartozó csatornák csak a közösség tagjai számára érhetők el.';

  @override
  String get community_invalidQrCode => 'Érvénytelen közösségi QR-kód';

  @override
  String get community_alreadyMember => 'Már tag vagy';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Már tagja $name-nek.';
  }

  @override
  String get community_addPublicChannel =>
      'Hozzon létre egy közösségi nyilvános csatornát';

  @override
  String get community_addPublicChannelHint =>
      'Automatikusan hozzon létre ezt a csatornát a közösség számára.';

  @override
  String get community_noCommunities => 'Még egyik közösség sem csatlakozott.';

  @override
  String get community_scanOrCreate =>
      'Scelle egy QR-kódot, vagy hozzon létre egy közösséget, hogy elinduljon.';

  @override
  String get community_manageCommunities => 'Közösségek kezelése';

  @override
  String get community_delete => 'Hagyományos közösségi élet';

  @override
  String community_deleteConfirm(String name) {
    return 'Hagyom $name-et?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Ezem törli is $count csatornát és a hozzá tartozó üzeneteket.';
  }

  @override
  String community_deleted(String name) {
    return 'A közösség, amely $name';
  }

  @override
  String get community_regenerateSecret => 'Titkos visszaállítás';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Újra kell generálni a titkos kulcsot $name számára? Minden tagnak be kell szkennelnie az új QR-kódot, hogy továbbra is kommunikálhasson.';
  }

  @override
  String get community_regenerate => 'Újraalakítás';

  @override
  String community_secretRegenerated(String name) {
    return 'Titkos kulcs megújult $name számára.';
  }

  @override
  String get community_updateSecret => 'Frissítési titok';

  @override
  String community_secretUpdated(String name) {
    return 'Titkos információ frissítve $name számára';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Scanned a új QR-kódot, hogy frissítsük a $name számára megőrzött titkos információt.';
  }

  @override
  String get community_addHashtagChannel => 'Adjon egy közösségi hashtaget';

  @override
  String get community_addHashtagChannelDesc =>
      'Hozz létre egy hashtage-os csatornát ennek a közösségnek';

  @override
  String get community_selectCommunity => 'Válasszon közösséget';

  @override
  String get community_regularHashtag => 'Rendszeres hashtag';

  @override
  String get community_regularHashtagDesc =>
      'Önmagas szintű hashtaget (bárki csatlakozhat)';

  @override
  String get community_communityHashtag => 'Helyi hashtaget';

  @override
  String get community_communityHashtagDesc => 'Csak a közösség tagjai számára';

  @override
  String community_forCommunity(String name) {
    return '$name számára';
  }

  @override
  String get listFilter_tooltip => 'Szűrés és rendezés';

  @override
  String get listFilter_sortBy => 'Szűrés';

  @override
  String get listFilter_latestMessages => 'Legfrissebb üzenetek';

  @override
  String get listFilter_heardRecently => 'Úgy hallottam, hogy...';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Szűrők';

  @override
  String get listFilter_all => 'Mind';

  @override
  String get listFilter_favorites => 'Kedvencek';

  @override
  String get listFilter_addToFavorites => 'Megerősítés kívánságlistára';

  @override
  String get listFilter_removeFromFavorites => 'Törölj a kedvencekből';

  @override
  String get listFilter_users => 'Felhasználók';

  @override
  String get listFilter_repeaters => 'Újraküldők';

  @override
  String get listFilter_roomServers => 'Szoba-szolgálatok';

  @override
  String get listFilter_sensors => 'Sensors';

  @override
  String get listFilter_unreadOnly => 'Csak olvasatlan';

  @override
  String get listFilter_newGroup => 'Új csoport';

  @override
  String get pathTrace_you => 'Te';

  @override
  String get pathTrace_failed => 'A útvonal követése sikertelen.';

  @override
  String get pathTrace_notAvailable =>
      'Az útvonal követési funkció nem elérhető.';

  @override
  String get pathTrace_refreshTooltip => 'Út mentesség frissítése.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Egy vagy több búzavirág hiányozik a helyszínéről!';

  @override
  String get pathTrace_clearTooltip => 'Egyértelmű út.';

  @override
  String get losSelectStartEnd =>
      'Válassza ki a kezdő és a végpontokat a LOS-hoz.';

  @override
  String losRunFailed(String error) {
    return 'A látószög ellenőrzése sikertelen: $error';
  }

  @override
  String get losClearAllPoints => 'Teljesen tisztázzuk az összes pontot';

  @override
  String get losRunToViewElevationProfile =>
      'Használja a LOS-t, hogy megtekinthesse a magasságkülönbségek diagramját.';

  @override
  String get losMenuTitle => 'LOS menü';

  @override
  String get losMenuSubtitle =>
      'A térképen található pontok kiválasztására vagy a térképen hosszúra nyomva, hogy egyedi pontokat definiálhassunk.';

  @override
  String get losShowDisplayNodes => 'Megjelenítsen a megjelenítési egységeket';

  @override
  String get losCustomPoints => 'Egyedi pontok';

  @override
  String losCustomPointLabel(int index) {
    return 'Egyedi $index';
  }

  @override
  String get losPointA => 'A pont A';

  @override
  String get losPointB => 'Pont B';

  @override
  String losAntennaA(String value, String unit) {
    return 'Antenna A: $value $unit';
  }

  @override
  String losAntennaB(String value, String unit) {
    return 'Antenna B: $value $unit';
  }

  @override
  String get losRun => 'Futtass a LOS-on';

  @override
  String get losNoElevationData => 'Nincsenek emelkedési adatok.';

  @override
  String losProfileClear(
    String distance,
    String distanceUnit,
    String clearance,
    String heightUnit,
  ) {
    return '$distance $distanceUnit, clear LOS, min clearance $clearance $heightUnit';
  }

  @override
  String losProfileBlocked(
    String distance,
    String distanceUnit,
    String obstruction,
    String heightUnit,
  ) {
    return '$distance $distanceUnit, amelyet $obstruction akadályoz meg $heightUnit-ban';
  }

  @override
  String get losStatusChecking => 'LOS: ellenőrzés...';

  @override
  String get losStatusNoData => 'LOS: nincs adat';

  @override
  String losStatusSummary(int clear, int total, int blocked, int unknown) {
    return 'LOS: $clear/$total tisztított, $blocked blokkolt, $unknown ismeretlen';
  }

  @override
  String get losErrorElevationUnavailable =>
      'Az alábbi minták esetében nem áll rendelkezésre magasságadat.';

  @override
  String get losErrorInvalidInput =>
      'Hibás vagy hiányos táblázatok a LOS (Loss of Signal) számításához.';

  @override
  String get losRenameCustomPoint => 'Állítsa meg a saját pont nevét';

  @override
  String get losPointName => 'Pont neve';

  @override
  String get losShowPanelTooltip => 'Megjelenítse a LOS paneelt';

  @override
  String get losHidePanelTooltip => 'Rejtse el a LOS paneelt';

  @override
  String get losElevationAttribution =>
      'Magasságadatok: Open-Meteo (CC BY 4.0)';

  @override
  String get losLegendRadioHorizon => 'Radio Horizont';

  @override
  String get losLegendLosBeam => 'LOS jelzés';

  @override
  String get losLegendTerrain => 'Terület';

  @override
  String get losBlockedSpotsTitle => 'Foglalhatatlan területek';

  @override
  String get losBlockedSpotsHint =>
      'A blokkolt területet megjelölve, hogy a térképen kiemeljük.';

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
  String get losSelectedObstructionTitle => 'Kiválasztott akadály';

  @override
  String losSelectedObstructionDetails(
    String obstruction,
    String heightUnit,
    String distanceFromA,
    String distanceUnit,
    String distanceFromB,
  ) {
    return 'Elakadt a $obstruction miatt, $heightUnit magasságban, $distanceFromA méterrel A-tól és $distanceFromB méterrel B-től ($distanceUnit).';
  }

  @override
  String get losFrequencyLabel => 'Hatósság';

  @override
  String get losFrequencyInfoTooltip => 'Lásd a számítás részleteit';

  @override
  String get losFrequencyDialogTitle =>
      'A rádióhullámok hatótávolságának kiszámítása';

  @override
  String losFrequencyDialogDescription(
    double baselineK,
    double baselineFreq,
    double frequencyMHz,
    double kFactor,
  ) {
    return 'A $baselineK értékből kezdve, $baselineFreq MHz-os frekvencián, a számítás az aktuális $frequencyMHz MHz-os sávhoz igazítja a k-tényezőt, amely meghatározza a görbös rádióhatótávolság határát.';
  }

  @override
  String get contacts_pathTrace => 'Útvonal követése';

  @override
  String get contacts_ping => 'Ping';

  @override
  String get contacts_repeaterPathTrace => 'Az útvonal követése a repeaterig';

  @override
  String get contacts_repeaterPing => 'Ping-szinkronizáló';

  @override
  String contacts_repeaterPathTraceVia(String prefix) {
    return 'Path trace via $prefix';
  }

  @override
  String get contacts_roomPathTrace => 'Kapcsolat a szobai szerverrel';

  @override
  String get contacts_roomPing => 'Ping-szolgáló szerver';

  @override
  String get contacts_chatTraceRoute => 'Útvonal meghatározása';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Keresse meg a $name címét.';
  }

  @override
  String get contacts_clipboardEmpty => 'A kiválasztott szöveg üres.';

  @override
  String get contacts_invalidAdvertFormat => 'Érvénytelen kontaktinformáció';

  @override
  String get contacts_contactImported => 'Kapcsolat létrejött.';

  @override
  String get contacts_contactImportFailed =>
      'Nem sikerült a kapcsolatot importálni.';

  @override
  String get contacts_zeroHopAdvert => 'Zero Hop reklám';

  @override
  String get contacts_floodAdvert => 'Árvízre vonatkozó hirdetés';

  @override
  String get contacts_copyAdvertToClipboard =>
      'Másolja a hirdetést a kiválasztási ablakba';

  @override
  String get contacts_addContactFromClipboard =>
      'Adjon hozzá egy kapcsolatot a kiválasztott listából';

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
  String get contacts_ShareContact => 'Másolja a kapcsolatot a kiválasztóba';

  @override
  String get contacts_ShareContactZeroHop =>
      'Ossza meg a kapcsolatot hirdetés segítségével';

  @override
  String get contacts_zeroHopContactAdvertSent =>
      'Kapcsolatot a hirdetésen keresztül.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Nem sikerült a kapcsolatot elküldeni.';

  @override
  String get contacts_contactAdvertCopied => 'A hirdetés másolva a vágólapra.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Az hirdetés másolása a vágólapra sikertelen.';

  @override
  String get notification_activityTitle => 'MeshCore tevékenységek';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'üzenetek',
      one: 'üzenet',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'csatornaüzenetek',
      one: 'csatornaüzenet',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'új csomópontok',
      one: 'új csomópont',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Új $contactType megtalálva';
  }

  @override
  String get notification_receivedNewMessage => 'Új üzenetet kaptam';

  @override
  String get settings_gpxExportRepeaters =>
      'Külső eszközök / helyi szerver a GPX formátumba';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exportálható repeater/szobaterm-szerver, amely egy GPX fájlban tárolja a helyzetet.';

  @override
  String get settings_gpxExportContacts => 'GPX export funkciók';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Az export funkció lehetővé teszi, hogy a GPS fájlban megadott helyszínen is megőrizzük az útvonalat.';

  @override
  String get settings_gpxExportAll =>
      'Exportálja az összes kapcsolatot GPX formátumban.';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Az összes elérhetőséget, amelyekhez egy helyszín tartozik, egy GPX fájlba exportálja.';

  @override
  String get settings_gpxExportSuccess =>
      'A GPX fájl sikeresen exportálva lett.';

  @override
  String get settings_gpxExportNoContacts => 'Nincs exportálható kapcsolatok.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Nem támogatott a jelenlegi eszközön/rendszeren.';

  @override
  String get settings_gpxExportError => 'Hiba történt az export során.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Adatátvisszaadó eszközök és helyiségi szerverek helyei';

  @override
  String get settings_gpxExportChat => 'Kapcsolódó helyszínek';

  @override
  String get settings_gpxExportAllContacts => 'Az összes kapcsolat helyszíne';

  @override
  String get settings_gpxExportShareText =>
      'A meshcore-open-ból exportált térkéadatumok';

  @override
  String get settings_gpxExportShareSubject =>
      'meshcore-open GPX formátumú térképi adatok export';

  @override
  String get snrIndicator_nearByRepeaters => 'Helyszíni erősítők';

  @override
  String get snrIndicator_noNeighbors =>
      'No neighbors heard currently. Messages still broadcast and route.';

  @override
  String get snrIndicator_lastSeen => 'Utoljára, amikor látták';

  @override
  String get contactsSettings_title => 'Kapcsolatok beállításai';

  @override
  String get contactsSettings_autoAddTitle => 'Automatikus felfedezés';

  @override
  String get contactsSettings_otherTitle =>
      'Egyéb kapcsolattal kapcsolatos beállítások';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Automatikus felhasználói hozzáadás';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Engedje, hogy a segítő automatikusan hozzáadja az új felhasználókat.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Automatikus visszatöltés';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Engedje, hogy a segítő eszköz automatikusan hozzáadja az új, megtalált jelzőállomásokat.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Automatikus szobák szerverek hozzáadása';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Engedje, hogy a segítő automatikusan hozzáadja az új, megtalált hálózati szervereket.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Automatikus érzékelők hozzáadása';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Engedje, hogy a kísérő automatikusan hozzáadja az új, megtalált szenzorokat.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Felülírja a legrégebbet';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Amikor a névsor telítődik, a legidősebb, de még nem kedvencként jelölt személyt helyettesíti egy újabb.';

  @override
  String get discoveredContacts_Title => 'Megtalált kapcsolatok';

  @override
  String get discoveredContacts_noMatching => 'Nincs megegyező kapcsolat.';

  @override
  String get discoveredContacts_searchHint => 'Keress új kapcsolatokat';

  @override
  String get discoveredContacts_contactAdded => 'Kapcsolat hozzáadva';

  @override
  String get discoveredContacts_addContact => 'Adjon személyhez';

  @override
  String get discoveredContacts_copyContact =>
      'Másolja a kapcsolatot a vágólapra';

  @override
  String get discoveredContacts_deleteContact =>
      'Törölj a feltalált kapcsolatot';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Törölj minden megtalált kapcsolatot';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Biztos, hogy szeretné törölni az összes eddig megtalált kapcsolatot?';

  @override
  String get chat_sendCooldown =>
      'Kérjük, várjon egy pillanatot, mielőtt újra elküldené.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Jelentkezzen az legörebb, olvasatlan üzenetre';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Amikor egy új csevet indítunk, amelyben vannak olvashatatlan üzenetek, görgessük a listát, hogy a legelső, olvashatatlan üzenet megjelenjen, nem pedig az utolsó.';

  @override
  String get appSettings_languageHu => 'Magyar';

  @override
  String get appSettings_languageJa => 'Japán';

  @override
  String get appSettings_languageKo => 'Koreai';

  @override
  String get radioStats_tooltip => 'Rádió és hálózati statisztikák';

  @override
  String get radioStats_screenTitle => 'Rádió statisztikák';

  @override
  String get radioStats_notConnected =>
      'Csatlakozzon egy eszközhöz, hogy megtekinthesse a rádió adatok statisztikáit.';

  @override
  String get radioStats_firmwareTooOld =>
      'A rádió statisztikákhoz v8 vagy újabb verziójú szoftver szükséges.';

  @override
  String get radioStats_waiting => 'Adatokra vár…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Háttérzaj szint: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Utolsó RSSI érték: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Utolsó SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'TX-es idő (összesen): $seconds másodperc';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'RX használat időtartama (összesen): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Háttérzaj szint (dBm) a legutóbbi minták alapján.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Háttérzaj szint: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Rádió adatok begyűjtése…';

  @override
  String get radioStats_settingsTile => 'Rádió statisztikák';

  @override
  String get radioStats_settingsSubtitle =>
      'Háttérzaj, RSSI, zaj-sűrűség, és a használat időtartama';

  @override
  String get translation_title => 'Fordítás';

  @override
  String get translation_enableTitle => 'Engedje meg a fordítást';

  @override
  String get translation_enableSubtitle =>
      'Fordítsa az érkező üzeneteket, és lehetővé tegye a küldés előtti fordítást.';

  @override
  String get translation_composerTitle => 'Fordítsa el, mielőtt elküldi';

  @override
  String get translation_composerSubtitle =>
      'Ellenőrzi a zeneszerző fordítási ikon alapértékét.';

  @override
  String get translation_autoIncomingTitle => 'Üzenetek automatikus fordítása';

  @override
  String get translation_autoIncomingSubtitle =>
      'Automatikusan lefordítja az üzeneteket az értesítésekhez, valamint a csevegésekhez vagy csatornákhoz.';

  @override
  String get translation_translateMessage => 'Üzenet fordítása';

  @override
  String get translation_targetLanguage => 'Célnyelv';

  @override
  String get translation_useAppLanguage =>
      'Használja az alkalmazás nyelvének beállítását.';

  @override
  String get translation_downloadedModelLabel => 'Letöltött modell';

  @override
  String get translation_presetModelLabel =>
      'Előre definiált Hugging Face-modell';

  @override
  String get translation_manualUrlLabel => 'Manuális modell URL';

  @override
  String get translation_downloadModel => 'Letöltés';

  @override
  String get translation_downloading => 'Letöltés...';

  @override
  String get translation_working => 'Munkában vagyok...';

  @override
  String get translation_stop => 'Halt';

  @override
  String get translation_mergingChunks =>
      'A letöltött részek összeállítása a végleges fájlba...';

  @override
  String get translation_downloadedModels => 'Letöltött modelok';

  @override
  String get translation_deleteModel => 'Törölje a modellt';

  @override
  String get translation_modelDownloaded => 'Fordítási modell letöltve.';

  @override
  String get translation_downloadStopped => 'A letöltés leállt.';

  @override
  String translation_downloadFailed(String error) {
    return 'Letöltés sikertelen: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Addon először egy modell URL-t.';

  @override
  String get scanner_linuxPairingShowPin => 'Megjelenítse a PIN-kódot';

  @override
  String get scanner_linuxPairingHidePin => 'Rejtse el a PIN-kódot';

  @override
  String get scanner_linuxPairingPinTitle => 'Bluetooth párosítási PIN';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Adja meg a(z) $deviceName PIN-kódját (hagyja üresen, ha nincs).';
  }

  @override
  String get translation_messageTranslation => 'Üzenet fordítása';

  @override
  String get translation_translateBeforeSending =>
      'Fordítsa el, mielőtt elküldi';

  @override
  String get translation_composerEnabledHint =>
      'A üzenetek fordítását a küldés előtt elvégezzük.';

  @override
  String get translation_composerDisabledHint =>
      'Küldj üzeneteket az eredeti, nyomtatott nyelven.';

  @override
  String translation_translateTo(String language) {
    return 'Fordítás $language-ra';
  }

  @override
  String get translation_translationOptions => 'Fordítási lehetőségek';

  @override
  String get translation_systemLanguage => 'Rendszer nyelvé';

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
