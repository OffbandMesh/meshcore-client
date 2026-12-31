// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Offband MeshCore';

  @override
  String get nav_contacts => 'Contacts';

  @override
  String get nav_channels => 'Channels';

  @override
  String get nav_map => 'Map';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_ok => 'OK';

  @override
  String get common_connect => 'Connect';

  @override
  String get common_unknownDevice => 'Unknown Device';

  @override
  String get common_save => 'Save';

  @override
  String get common_delete => 'Delete';

  @override
  String get common_deleteAll => 'Delete All';

  @override
  String get common_close => 'Close';

  @override
  String get common_done => 'Done';

  @override
  String get common_edit => 'Edit';

  @override
  String get common_add => 'Add';

  @override
  String get common_settings => 'Settings';

  @override
  String get common_disconnect => 'Disconnect';

  @override
  String get common_connected => 'Connected';

  @override
  String get common_disconnected => 'Disconnected';

  @override
  String get common_create => 'Create';

  @override
  String get common_continue => 'Continue';

  @override
  String get common_share => 'Share';

  @override
  String get common_copy => 'Copy';

  @override
  String get common_retry => 'Retry';

  @override
  String get common_stop => 'Stop';

  @override
  String get common_hide => 'Hide';

  @override
  String get common_remove => 'Remove';

  @override
  String get common_enable => 'Enable';

  @override
  String get common_disable => 'Disable';

  @override
  String get common_reboot => 'Reboot';

  @override
  String get common_loading => 'Loading...';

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
  String get common_autoRefresh => 'Autorefresh';

  @override
  String get common_interval => 'Interval';

  @override
  String get scanner_title => 'Offband MeshCore';

  @override
  String get connectionChoiceUsbLabel => 'USB';

  @override
  String get connectionChoiceBluetoothLabel => 'Bluetooth';

  @override
  String get connectionChoiceTcpLabel => 'TCP';

  @override
  String get tcpScreenTitle => 'Connect over TCP';

  @override
  String get tcpHostLabel => 'Endpoint';

  @override
  String get tcpHostHint => '192.168.40.10 / example.com';

  @override
  String get tcpPortLabel => 'Port';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Enter endpoint and connect';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Connecting to $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Host is required.';

  @override
  String get tcpErrorPortInvalid => 'Port must be between 1 and 65535.';

  @override
  String get tcpErrorUnsupported =>
      'TCP transport is not supported on this platform.';

  @override
  String get tcpErrorTimedOut => 'TCP connection timed out.';

  @override
  String tcpConnectionFailed(String error) {
    return 'TCP connection failed: $error';
  }

  @override
  String get usbScreenTitle => 'Connect over USB';

  @override
  String get usbScreenSubtitle =>
      'Choose a detected serial device and connect directly to your MeshCore node.';

  @override
  String get usbScreenStatus => 'Select a USB device';

  @override
  String get usbScreenNote =>
      'USB serial is active on supported Android devices and desktop platforms.';

  @override
  String get usbScreenEmptyState =>
      'No USB devices found. Plug one in and refresh.';

  @override
  String get usbErrorPermissionDenied => 'USB permission was denied.';

  @override
  String get usbErrorDeviceMissing =>
      'The selected USB device is no longer available.';

  @override
  String get usbErrorInvalidPort => 'Select a valid USB device.';

  @override
  String get usbErrorBusy =>
      'Another USB connection request is already in progress.';

  @override
  String get usbErrorNotConnected => 'No USB device is connected.';

  @override
  String get usbErrorOpenFailed => 'Failed to open the selected USB device.';

  @override
  String get usbErrorConnectFailed =>
      'Failed to connect to the selected USB device.';

  @override
  String get usbErrorUnsupported =>
      'USB serial is not supported on this platform.';

  @override
  String get usbErrorAlreadyActive => 'A USB connection is already active.';

  @override
  String get usbErrorNoDeviceSelected => 'No USB device was selected.';

  @override
  String get usbErrorPortClosed => 'The USB connection is not open.';

  @override
  String get usbErrorConnectTimedOut =>
      'Connection timed out. Make sure the device has USB Companion firmware.';

  @override
  String get usbFallbackDeviceName => 'Web Serial Device';

  @override
  String get usbStatus_notConnected => 'Select a USB device';

  @override
  String get usbStatus_connecting => 'Connecting to USB device...';

  @override
  String get usbStatus_searching => 'Searching for USB devices...';

  @override
  String usbConnectionFailed(String error) {
    return 'USB connection failed: $error';
  }

  @override
  String get scanner_scanning => 'Scanning for devices...';

  @override
  String get scanner_connecting => 'Connecting...';

  @override
  String get scanner_disconnecting => 'Disconnecting...';

  @override
  String get scanner_notConnected => 'Not connected';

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
    return 'Connected to $deviceName';
  }

  @override
  String get scanner_searchingDevices => 'Searching for MeshCore devices...';

  @override
  String get scanner_tapToScan => 'Tap Scan to find MeshCore devices';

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
    return 'Connection failed: $error';
  }

  @override
  String get scanner_stop => 'Stop';

  @override
  String get scanner_scan => 'Scan';

  @override
  String get scanner_bluetoothOff => 'Bluetooth is off';

  @override
  String get scanner_bluetoothOffMessage =>
      'Please turn on Bluetooth to scan for devices';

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
  String get scanner_chromeRequired => 'Chrome Browser Required';

  @override
  String get scanner_chromeRequiredMessage =>
      'This web application requires Google Chrome or a Chromium-based browser for Bluetooth support.';

  @override
  String get scanner_enableBluetooth => 'Enable Bluetooth';

  @override
  String get device_quickSwitch => 'Quick switch';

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
  String get settings_title => 'Settings';

  @override
  String get settings_deviceInfo => 'Device Info';

  @override
  String get settings_appSettings => 'App Settings';

  @override
  String get settings_appSettingsSubtitle =>
      'Appearance, translation, and map preferences';

  @override
  String get settings_messageSettings => 'Message Settings';

  @override
  String get settings_messageSettingsSubtitle =>
      'Notifications and message handling';

  @override
  String get settings_nodeSettings => 'Node Settings';

  @override
  String get settings_nodeName => 'Node Name';

  @override
  String get settings_nodeNameNotSet => 'Not set';

  @override
  String get settings_nodeNameHint => 'Enter node name';

  @override
  String get settings_nodeNameUpdated => 'Name updated';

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
  String get settings_radioSettings => 'Radio Settings';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frequency, power, spreading factor';

  @override
  String get settings_radioSettingsUpdated => 'Radio settings updated';

  @override
  String get settings_location => 'Location';

  @override
  String get settings_locationSubtitle => 'GPS coordinates';

  @override
  String get settings_locationUpdated => 'Location and GPS settings updated';

  @override
  String get settings_locationBothRequired =>
      'Enter both latitude and longitude.';

  @override
  String get settings_locationInvalid => 'Invalid latitude or longitude.';

  @override
  String get settings_locationGPSEnable => 'GPS Enable';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Enables GPS to automatically update location.';

  @override
  String get settings_locationIntervalSec => 'Interval for GPS (Seconds)';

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
      'Interval must be at least 60 seconds, and less than 86400 seconds.';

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
  String get settings_contactSettings => 'Contact Settings';

  @override
  String get settings_contactSettingsSubtitle =>
      'Settings for how contacts are added.';

  @override
  String get settings_privacyMode => 'Privacy Mode';

  @override
  String get settings_privacyModeSubtitle =>
      'Hide name/location in advertisements';

  @override
  String get settings_privacyModeToggle =>
      'Toggle privacy mode to hide your name and location in advertisements.';

  @override
  String get settings_privacyModeEnabled => 'Privacy mode enabled';

  @override
  String get settings_privacyModeDisabled => 'Privacy mode disabled';

  @override
  String get settings_privacy => 'Privacy Settings';

  @override
  String get settings_privacySubtitle => 'Control what information is shared.';

  @override
  String get settings_privacySettingsDescription =>
      'Choose what information your device shares with others.';

  @override
  String get settings_denyAll => 'Deny all';

  @override
  String get settings_allowByContact => 'Allow by contact flags';

  @override
  String get settings_allowAll => 'Allow all';

  @override
  String get settings_telemetryBaseMode => 'Telemetry Base Mode';

  @override
  String get settings_telemetryLocationMode => 'Telemetry Location Mode';

  @override
  String get settings_telemetryEnvironmentMode => 'Telemetry Environment Mode';

  @override
  String get settings_advertLocation => 'Advert Location';

  @override
  String get settings_advertLocationSubtitle => 'Include location in advert.';

  @override
  String get settings_multiAck => 'Multi-ACKs';

  @override
  String get settings_telemetryModeUpdated => 'Telemetry mode updated';

  @override
  String get settings_actions => 'Actions';

  @override
  String get settings_deleteAllPaths => 'Delete All Paths';

  @override
  String get settings_deleteAllPathsSubtitle =>
      'Clear all path data from contacts.';

  @override
  String get settings_sendAdvertisement => 'Send Advertisement';

  @override
  String get settings_sendAdvertisementSubtitle => 'Broadcast presence now';

  @override
  String get settings_advertisementSent => 'Advertisement sent';

  @override
  String get settings_syncTime => 'Sync Time';

  @override
  String get settings_syncTimeSubtitle => 'Set device clock to phone time';

  @override
  String get settings_timeSynchronized => 'Time synchronized';

  @override
  String get settings_refreshContacts => 'Refresh Contacts';

  @override
  String get settings_refreshContactsSubtitle =>
      'Reload contact list from device';

  @override
  String get settings_rebootDevice => 'Reboot Device';

  @override
  String get settings_rebootDeviceSubtitle => 'Restart the MeshCore device';

  @override
  String get settings_rebootDeviceConfirm =>
      'Are you sure you want to reboot the device? You will be disconnected.';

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
  String get settings_debug => 'Debug';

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
  String get settings_companionDebugLog => 'Companion Debug Log';

  @override
  String get settings_companionDebugLogSubtitle =>
      'BLE/TCP/USB commands, responses, and raw data';

  @override
  String get settings_appDebugLog => 'App Debug Log';

  @override
  String get settings_appDebugLogSubtitle => 'Application debug messages';

  @override
  String get settings_about => 'About';

  @override
  String settings_aboutVersion(String version) {
    return 'Offband MeshCore v$version';
  }

  @override
  String get settings_aboutLegalese =>
      '© 2026 Offband. Based on MeshCore Open by zjs81, MIT licensed.';

  @override
  String get settings_aboutDescription =>
      'Offband MeshCore is an open-source client for MeshCore LoRa mesh networking devices.';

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
      'LOS elevation data: Open-Meteo (CC BY 4.0)';

  @override
  String get settings_aboutPresetsAttribution =>
      'Regional radio presets: MeshCore\'s suggested settings, maintained by Liam Cottle (api.meshcore.nz), with Offband additions.';

  @override
  String get settings_infoName => 'Name';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Status';

  @override
  String get settings_infoFirmware => 'Firmware';

  @override
  String get settings_infoModel => 'Model';

  @override
  String get settings_infoOffbandCaps => 'Offband capabilities';

  @override
  String get settings_infoBattery => 'Battery';

  @override
  String get settings_infoPublicKey => 'Public Key';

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
  String get settings_infoContactsCount => 'Contacts Count';

  @override
  String get settings_infoChannelCount => 'Channel Count';

  @override
  String get settings_presets => 'Presets';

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
  String get settings_frequency => 'Frequency (MHz)';

  @override
  String get settings_frequencyHelper => '300.0 - 2500.0';

  @override
  String get settings_frequencyInvalid => 'Invalid frequency (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Bandwidth';

  @override
  String get settings_spreadingFactor => 'Spreading Factor';

  @override
  String get settings_codingRate => 'Coding Rate';

  @override
  String get settings_txPower => 'TX Power (dBm)';

  @override
  String get settings_txPowerHelper => '0 - 22';

  @override
  String get settings_txPowerInvalid => 'Invalid TX power (0-22 dBm)';

  @override
  String get settings_clientRepeat => 'Off-Grid Repeat';

  @override
  String get settings_clientRepeatSubtitle =>
      'Allow this device to repeat mesh packets for others';

  @override
  String get settings_femLna => 'Receive amplifier (FEM LNA)';

  @override
  String get settings_femLnaSubtitle =>
      'Boosts receive sensitivity. Leave on unless you are troubleshooting a strong nearby signal.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Off-grid repeat requires 433, 869, or 918 MHz frequency';

  @override
  String settings_error(String message) {
    return 'Error: $message';
  }

  @override
  String get appSettings_title => 'App Settings';

  @override
  String get appSettings_appearance => 'Appearance';

  @override
  String get appSettings_theme => 'Theme';

  @override
  String get appSettings_themeSystem => 'System default';

  @override
  String get appSettings_themeLight => 'Light';

  @override
  String get appSettings_themeDark => 'Dark';

  @override
  String get appSettings_clock => 'Clock';

  @override
  String get appSettings_clockSystem => 'System default';

  @override
  String get appSettings_clock12h => '12-hour';

  @override
  String get appSettings_clock24h => '24-hour';

  @override
  String get appSettings_language => 'Language';

  @override
  String get appSettings_languageSystem => 'System default';

  @override
  String get appSettings_languageEn => 'English';

  @override
  String get appSettings_languageFr => 'Français';

  @override
  String get appSettings_languageEs => 'Español';

  @override
  String get appSettings_languageDe => 'Deutsch';

  @override
  String get appSettings_languagePl => 'Polski';

  @override
  String get appSettings_languageSl => 'Slovenščina';

  @override
  String get appSettings_languagePt => 'Português';

  @override
  String get appSettings_languageIt => 'Italiano';

  @override
  String get appSettings_languageZh => '中文';

  @override
  String get appSettings_languageSv => 'Svenska';

  @override
  String get appSettings_languageNl => 'Nederlands';

  @override
  String get appSettings_languageSk => 'Slovenčina';

  @override
  String get appSettings_languageBg => 'Български';

  @override
  String get appSettings_languageRu => 'Русский';

  @override
  String get appSettings_languageUk => 'Українська';

  @override
  String get appSettings_enableMessageTracing => 'Enable Message Tracing';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Show detailed routing and timing metadata for messages';

  @override
  String get appSettings_notifications => 'Notifications';

  @override
  String get appSettings_enableNotifications => 'Enable Notifications';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Receive notifications for messages and adverts';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Notification permission denied';

  @override
  String get appSettings_notificationsEnabled => 'Notifications enabled';

  @override
  String get appSettings_notificationsDisabled => 'Notifications disabled';

  @override
  String get appSettings_messageNotifications => 'Message Notifications';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Show notification when receiving new messages';

  @override
  String get appSettings_channelMessageNotifications =>
      'Channel Message Notifications';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Show notification when receiving channel messages';

  @override
  String get appSettings_advertisementNotifications => 'New node discovered';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Notify when new repeaters or contacts are heard';

  @override
  String get appSettings_messaging => 'Messaging';

  @override
  String get appSettings_clearPathOnMaxRetry => 'Clear Path on Max Retry';

  @override
  String get appSettings_clearPathOnMaxRetrySubtitle =>
      'Reset contact path after 5 failed send attempts';

  @override
  String get appSettings_pathsWillBeCleared =>
      'Paths will be cleared after 5 failed retries';

  @override
  String get appSettings_pathsWillNotBeCleared =>
      'Paths will not be auto-cleared';

  @override
  String get appSettings_autoRouteRotation => 'Auto Route Rotation';

  @override
  String get appSettings_autoRouteRotationSubtitle =>
      'Cycle between best paths and flood mode';

  @override
  String get appSettings_autoRouteRotationEnabled =>
      'Auto route rotation enabled';

  @override
  String get appSettings_autoRouteRotationDisabled =>
      'Auto route rotation disabled';

  @override
  String get appSettings_maxRouteWeight => 'Max Route Weight';

  @override
  String get appSettings_maxRouteWeightSubtitle =>
      'Maximum weight a path can accumulate from successful deliveries';

  @override
  String get appSettings_initialRouteWeight => 'Initial Route Weight';

  @override
  String get appSettings_initialRouteWeightSubtitle =>
      'Starting weight for newly discovered paths';

  @override
  String get appSettings_routeWeightSuccessIncrement =>
      'Success Weight Increment';

  @override
  String get appSettings_routeWeightSuccessIncrementSubtitle =>
      'Weight added to a path after successful delivery';

  @override
  String get appSettings_routeWeightFailureDecrement =>
      'Failure Weight Decrement';

  @override
  String get appSettings_routeWeightFailureDecrementSubtitle =>
      'Weight removed from a path after failed delivery';

  @override
  String get appSettings_maxMessageRetries => 'Max Message Retries';

  @override
  String get appSettings_maxMessageRetriesSubtitle =>
      'Number of retry attempts before marking a message as failed';

  @override
  String path_routeWeight(String weight, String max) {
    return '$weight/$max';
  }

  @override
  String get appSettings_battery => 'Battery';

  @override
  String get appSettings_batteryChemistry => 'Battery Chemistry';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Set per device ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Connect to a device to choose';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3.0-4.2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2.6-3.65V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3.0-4.2V)';

  @override
  String get appSettings_keepScreenAwake => 'Keep screen awake';

  @override
  String get appSettings_keepScreenAwakeSubtitle =>
      'Prevent the display from sleeping while the app is open. Uses more battery.';

  @override
  String get appSettings_mapDisplay => 'Map Display';

  @override
  String get appSettings_showRepeaters => 'Show Repeaters';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Display repeater nodes on the map';

  @override
  String get appSettings_showChatNodes => 'Show Chat Nodes';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Display chat nodes on the map';

  @override
  String get appSettings_showOtherNodes => 'Show Other Nodes';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Display other node types on the map';

  @override
  String get appSettings_timeFilter => 'Time Filter';

  @override
  String get appSettings_timeFilterShowAll => 'Show all nodes';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Show nodes from last $hours hours';
  }

  @override
  String get appSettings_mapTimeFilter => 'Map Time Filter';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Show nodes discovered within:';

  @override
  String get appSettings_allTime => 'All time';

  @override
  String get appSettings_lastHour => 'Last hour';

  @override
  String get appSettings_last6Hours => 'Last 6 hours';

  @override
  String get appSettings_last24Hours => 'Last 24 hours';

  @override
  String get appSettings_lastWeek => 'Last week';

  @override
  String get appSettings_offlineMapCache => 'Offline Map Cache';

  @override
  String get appSettings_unitsTitle => 'Units';

  @override
  String get appSettings_unitsMetric => 'Metric (m / km)';

  @override
  String get appSettings_unitsImperial => 'Imperial (ft / mi)';

  @override
  String get appSettings_noAreaSelected => 'No area selected';

  @override
  String appSettings_areaSelectedZoom(int minZoom, int maxZoom) {
    return 'Area selected (zoom $minZoom-$maxZoom)';
  }

  @override
  String get appSettings_debugCard => 'Debug';

  @override
  String get appSettings_appDebugLogging => 'App Debug Logging';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Log app debug messages for troubleshooting';

  @override
  String get appSettings_appDebugLoggingEnabled => 'App debug logging enabled';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'App debug logging disabled';

  @override
  String get contacts_title => 'Contacts';

  @override
  String get contacts_noContacts => 'No contacts yet';

  @override
  String get contacts_contactsWillAppear =>
      'Contacts will appear when devices advertise';

  @override
  String get contacts_unread => 'Unread';

  @override
  String get contacts_searchContactsNoNumber => 'Search Contacts...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Search $number$str Contacts...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Search $number$str Favorites...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Search $number$str Users...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Search $number$str Repeaters...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Search $number$str Room servers...';
  }

  @override
  String contacts_searchSensors(int number, String str) {
    return 'Search $number$str Sensors...';
  }

  @override
  String get contacts_noUnreadContacts => 'No unread contacts';

  @override
  String get contacts_noContactsFound => 'No contacts or groups found';

  @override
  String get contacts_deleteContact => 'Delete Contact';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Remove $contactName from contacts?';
  }

  @override
  String get contacts_manageRepeater => 'Manage Repeater';

  @override
  String get contacts_manageSensor => 'Manage Sensor';

  @override
  String get contacts_manageRoom => 'Manage Room Server';

  @override
  String get contacts_roomLogin => 'Room Server Login';

  @override
  String get contacts_openChat => 'Open Chat';

  @override
  String get contacts_editGroup => 'Edit Group';

  @override
  String get contacts_deleteGroup => 'Delete Group';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Remove \"$groupName\"?';
  }

  @override
  String get contacts_newGroup => 'New Group';

  @override
  String get contacts_groupName => 'Group name';

  @override
  String get contacts_groupNameRequired => 'Group name is required';

  @override
  String get contacts_groupNameReserved => 'This group name is reserved';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Group \"$name\" already exists';
  }

  @override
  String get contacts_filterContacts => 'Filter contacts...';

  @override
  String get contacts_noContactsMatchFilter => 'No contacts match your filter';

  @override
  String get contacts_noMembers => 'No members';

  @override
  String get contacts_lastSeenNow => 'recently';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '~ $minutes min.';
  }

  @override
  String get contacts_lastSeenHourAgo => '~ 1 hour';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '~ $hours hours';
  }

  @override
  String get contacts_lastSeenDayAgo => '~ 1 day';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '~ $days days';
  }

  @override
  String get contact_info => 'Contact Info';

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
  String get contact_settings => 'Contact Settings';

  @override
  String get contact_telemetry => 'Telemetry';

  @override
  String get contact_lastSeen => 'Last seen';

  @override
  String get contact_clearChat => 'Clear Chat';

  @override
  String get contact_teleBase => 'Telemetry Base';

  @override
  String get contact_teleBaseSubtitle =>
      'Allow sharing battery level and basic telemetry';

  @override
  String get contact_teleLoc => 'Telemetry Location';

  @override
  String get contact_teleLocSubtitle => 'Allow sharing location data';

  @override
  String get contact_teleEnv => 'Telemetry Environment';

  @override
  String get contact_teleEnvSubtitle => 'Allow sharing environment sensor data';

  @override
  String get contact_remoteCli => 'Remote CLI';

  @override
  String get contact_remoteCliSubtitle =>
      'Let this contact run CLI commands on your radio';

  @override
  String get contact_cliConsole => 'CLI console';

  @override
  String get channels_title => 'Channels';

  @override
  String get channels_noChannelsConfigured => 'No channels configured';

  @override
  String get channels_addPublicChannel => 'Add Public Channel';

  @override
  String get channels_searchChannels => 'Search channels...';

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
  String get channels_noChannelsFound => 'No channels found';

  @override
  String channels_channelIndex(int index) {
    return 'Channel $index';
  }

  @override
  String get channels_public => 'Public';

  @override
  String channels_via(String path) {
    return 'via $path';
  }

  @override
  String get channels_private => 'Private';

  @override
  String get channels_editChannel => 'Edit channel';

  @override
  String get channels_muteChannel => 'Mute channel';

  @override
  String get channels_unmuteChannel => 'Unmute channel';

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
  String get channels_deleteChannel => 'Delete channel';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Delete \"$name\"? This cannot be undone.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Failed to delete channel \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Channel \"$name\" deleted';
  }

  @override
  String get channels_addChannel => 'Add Channel';

  @override
  String get channels_channelIndexLabel => 'Channel Index';

  @override
  String get channels_channelName => 'Channel Name';

  @override
  String get channels_usePublicChannel => 'Use Public Channel';

  @override
  String get channels_standardPublicPsk => 'Standard public PSK';

  @override
  String get channels_pskHex => 'PSK (Hex)';

  @override
  String get channels_generateRandomPsk => 'Generate random PSK';

  @override
  String get channels_enterChannelName => 'Please enter a channel name';

  @override
  String get channels_pskMustBe32Hex => 'PSK must be 32 hex characters';

  @override
  String channels_channelAdded(String name) {
    return 'Channel \"$name\" added';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Edit Channel $index';
  }

  @override
  String get channels_cyr2latCompression => 'Cyr2Lat compression';

  @override
  String get channels_cyr2latCompressionDscr =>
      'Replaces some Cyrillic characters with Latin characters when sending.';

  @override
  String get channels_cyr2latSettingsHeading => 'Cyr2Lat Setup';

  @override
  String get channels_cyr2latSettingsSubheading => 'List of replacements';

  @override
  String get channels_cyr2latSettingsDscr =>
      'Edit the JSON configuration of character replacement';

  @override
  String get channels_cyr2latSettingsDialogHint => 'JSON replacement map';

  @override
  String channels_cyr2latSettingsDialogWrongJSON(Object error) {
    return 'Invalid JSON: $error';
  }

  @override
  String channels_channelUpdated(String name) {
    return 'Channel \"$name\" updated';
  }

  @override
  String get settings_cyr2latProfileAdd => 'Add Cyr2Lat Profile';

  @override
  String get settings_cyr2latProfileName => 'Profile Name';

  @override
  String get settings_cyr2latProfileNameEmpty => 'Profile name cannot be empty';

  @override
  String get settings_cyr2latProfileAdded => 'Profile added successfully';

  @override
  String get settings_cyr2latProfileUpdated => 'Profile updated successfully';

  @override
  String get settings_cyr2latProfileEdit => 'Edit Cyr2Lat Profile';

  @override
  String get settings_cyr2latProfileDelete => 'Delete Cyr2Lat Profile';

  @override
  String get settings_cyr2latProfileDeleted => 'Profile deleted successfully';

  @override
  String settings_cyr2latProfileDeleteDscr(String name) {
    return 'Are you sure you want to delete the profile \"$name\"?';
  }

  @override
  String get channels_publicChannelAdded => 'Public channel added';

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
  String get channels_sortBy => 'Sort by';

  @override
  String get channels_sortManual => 'Manual';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Latest messages';

  @override
  String get channels_sortUnread => 'Unread';

  @override
  String get channels_createPrivateChannel => 'Create a Private Channel';

  @override
  String get channels_createPrivateChannelDesc => 'Secured with a secret key.';

  @override
  String get channels_joinPrivateChannel => 'Join a Private Channel';

  @override
  String get channels_joinPrivateChannelDesc => 'Manually enter a secret key.';

  @override
  String get channels_joinPublicChannel => 'Join the Public Channel';

  @override
  String get channels_joinPublicChannelDesc => 'Anyone can join this channel.';

  @override
  String get channels_joinHashtagChannel => 'Join a Hashtag Channel';

  @override
  String get channels_joinHashtagChannelDesc =>
      'Anyone can join hashtag channels.';

  @override
  String get channels_scanQrCode => 'Scan a QR Code';

  @override
  String get channels_scanQrCodeComingSoon => 'Coming soon';

  @override
  String get channels_enterHashtag => 'Enter hashtag';

  @override
  String get channels_hashtagHint => 'e.g. #team';

  @override
  String get chat_noMessages => 'No messages yet';

  @override
  String get chat_sendMessage => 'Send message';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Send a message to $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Send a message to get started';

  @override
  String get chat_originalMessageNotFound => 'Original message not found';

  @override
  String chat_replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String get chat_location => 'Location';

  @override
  String get chat_typeMessage => 'Type a message...';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Message too long (max $maxBytes bytes).';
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
  String get chat_messageCopied => 'Message copied';

  @override
  String get chat_messageDeleted => 'Message deleted';

  @override
  String get chat_retryingMessage => 'Retrying message';

  @override
  String get chat_sendingAgain => 'Sending again';

  @override
  String get message_sendAgain => 'Send Again';

  @override
  String chat_retryCount(int current, int max) {
    return 'Retry $current/$max';
  }

  @override
  String get chat_sendGif => 'Send GIF';

  @override
  String get chat_reply => 'Reply';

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
  String get chat_addReaction => 'Add Reaction';

  @override
  String get chat_me => 'Me';

  @override
  String get emojiCategorySmileys => 'Smileys';

  @override
  String get emojiCategoryGestures => 'Gestures';

  @override
  String get emojiCategoryHearts => 'Hearts';

  @override
  String get emojiCategoryObjects => 'Objects';

  @override
  String get gifPicker_title => 'Choose a GIF';

  @override
  String get gifPicker_searchHint => 'Search GIFs...';

  @override
  String get gifPicker_poweredBy => 'Powered by GIPHY';

  @override
  String get gifPicker_noGifsFound => 'No GIFs found';

  @override
  String get gifPicker_failedLoad => 'Failed to load GIFs';

  @override
  String get gifPicker_failedSearch => 'Failed to search GIFs';

  @override
  String get gifPicker_noInternet => 'No internet connection';

  @override
  String get debugLog_appTitle => 'App Debug Log';

  @override
  String get debugLog_bleTitle => 'BLE Debug Log';

  @override
  String get debugLog_copyLog => 'Copy log';

  @override
  String get debugLog_clearLog => 'Clear log';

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
  String get debugLog_copied => 'Debug log copied';

  @override
  String get debugLog_bleCopied => 'BLE log copied';

  @override
  String get debugLog_noEntries => 'No debug logs yet';

  @override
  String get debugLog_enableInSettings =>
      'Enable app debug logging in settings';

  @override
  String get debugLog_frames => 'Frames';

  @override
  String get debugLog_rawLogRx => 'Raw Log-RX';

  @override
  String get debugLog_noBleActivity => 'No BLE activity yet';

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
    return 'Frame Length: $count bytes';
  }

  @override
  String debugFrame_command(String value) {
    return 'Command: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Text Message Frame:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Destination PubKey: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Timestamp: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Flags: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Text Type: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypePlain => 'Plain';

  @override
  String debugFrame_text(String text) {
    return '- Text: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Hex Dump:';

  @override
  String get chat_pathManagement => 'Path Management';

  @override
  String get chat_ShowAllPaths => 'Show all paths';

  @override
  String get chat_routingMode => 'Routing mode';

  @override
  String get chat_autoUseSavedPath => 'Auto (use saved path)';

  @override
  String get chat_forceFloodMode => 'Force Flood Mode';

  @override
  String get chat_recentAckPaths => 'Recent ACK Paths (tap to use):';

  @override
  String get chat_pathHistoryFull =>
      'Path history is full. Remove entries to add new ones.';

  @override
  String get chat_hopSingular => 'hop';

  @override
  String get chat_hopPlural => 'hops';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hops',
      one: 'hop',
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
  String get chat_successes => 'successes';

  @override
  String get chat_score => 'Score';

  @override
  String get chat_removePath => 'Remove path';

  @override
  String get chat_noPathHistoryYet =>
      'No path history yet.\nSend a message to discover paths.';

  @override
  String get chat_pathActions => 'Path Actions:';

  @override
  String get chat_setCustomPath => 'Set Custom Path';

  @override
  String get chat_setCustomPathSubtitle => 'Manually specify routing path';

  @override
  String get chat_clearPath => 'Clear Path';

  @override
  String get chat_clearPathSubtitle => 'Force rediscovery on next send';

  @override
  String get chat_pathCleared =>
      'Path cleared. Next message will rediscover route.';

  @override
  String get chat_floodModeSubtitle => 'Use routing toggle in app bar';

  @override
  String get chat_floodModeEnabled =>
      'Flood mode enabled. Toggle back via routing icon in app bar.';

  @override
  String get chat_fullPath => 'Full Path';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Path details not available yet. Try sending a message to refresh.';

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
  String get chat_pathSavedLocally => 'Saved locally. Connect to sync.';

  @override
  String get chat_pathDeviceConfirmed => 'Device confirmed.';

  @override
  String get chat_pathDeviceNotConfirmed => 'Device not confirmed yet.';

  @override
  String get chat_type => 'Type';

  @override
  String get chat_path => 'Path';

  @override
  String get chat_publicKey => 'Public Key';

  @override
  String get chat_floodForced => 'Flood (forced)';

  @override
  String get chat_directForced => 'Direct (forced)';

  @override
  String chat_hopsForced(int count) {
    return '$count hops (forced)';
  }

  @override
  String get chat_floodAuto => 'Flood (auto)';

  @override
  String get chat_direct => 'Direct';

  @override
  String get chat_poiShared => 'POI Shared';

  @override
  String chat_unread(int count) {
    return 'Unread: $count';
  }

  @override
  String get chat_markAsUnread => 'Mark as Unread';

  @override
  String get chat_newMessages => 'New messages';

  @override
  String get chat_openLink => 'Open Link?';

  @override
  String get chat_openLinkConfirmation =>
      'Do you want to open this link in your browser?';

  @override
  String get chat_open => 'Open';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Could not open link: $url';
  }

  @override
  String get chat_invalidLink => 'Invalid link format';

  @override
  String get map_title => 'Node Map';

  @override
  String get map_lineOfSight => 'Line of Sight';

  @override
  String get map_losScreenTitle => 'Line of Sight';

  @override
  String get map_noNodesWithLocation => 'No nodes with location data';

  @override
  String get map_nodesNeedGps =>
      'Nodes need to share their GPS coordinates\nto appear on the map';

  @override
  String map_nodesCount(int count) {
    return 'Nodes: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Pins: $count';
  }

  @override
  String get map_chat => 'Chat';

  @override
  String get map_repeater => 'Repeater';

  @override
  String get map_room => 'Room';

  @override
  String get map_sensor => 'Sensor';

  @override
  String get map_pinDm => 'Pin (DM)';

  @override
  String get map_pinPrivate => 'Pin (Private)';

  @override
  String get map_pinPublic => 'Pin (Public)';

  @override
  String get map_lastSeen => 'Last Seen';

  @override
  String get map_disconnectConfirm =>
      'Are you sure you want to disconnect from this device?';

  @override
  String get map_from => 'From';

  @override
  String get map_source => 'Source';

  @override
  String get map_flags => 'Flags';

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
  String get map_shareMarkerHere => 'Share marker here';

  @override
  String get map_setAsMyLocation => 'Set as my location';

  @override
  String get map_pinLabel => 'Pin label';

  @override
  String get map_label => 'Label';

  @override
  String get map_pointOfInterest => 'Point of interest';

  @override
  String get map_sendToContact => 'Send to contact';

  @override
  String get map_sendToChannel => 'Send to channel';

  @override
  String get map_noChannelsAvailable => 'No channels available';

  @override
  String get map_publicLocationShare => 'Public location share';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'You are about to share a location in $channelLabel. This channel is public and anyone with the PSK can see it.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Connect to a device to share markers';

  @override
  String get map_filterNodes => 'Filter Nodes';

  @override
  String get map_nodeTypes => 'Node Types';

  @override
  String get map_chatNodes => 'Chat Nodes';

  @override
  String get map_repeaters => 'Repeaters';

  @override
  String get map_otherNodes => 'Other Nodes';

  @override
  String get map_showOverlaps => 'Repeater Key Overlaps';

  @override
  String get map_alwaysShowNames => 'Always show names';

  @override
  String get map_keyPrefix => 'Key Prefix';

  @override
  String get map_filterByKeyPrefix => 'Filter by key prefix';

  @override
  String get map_publicKeyPrefix => 'Public key prefix';

  @override
  String get map_markers => 'Markers';

  @override
  String get map_showSharedMarkers => 'Show shared markers';

  @override
  String get map_showGuessedLocations => 'Show guessed node locations';

  @override
  String get map_showDiscoveryContacts => 'Show Discovery Contacts';

  @override
  String get map_guessedLocation => 'Guessed location';

  @override
  String get map_lastSeenTime => 'Last Seen Time';

  @override
  String get map_sharedPin => 'Shared pin';

  @override
  String get map_sharedAt => 'Shared';

  @override
  String get map_joinRoom => 'Join Room';

  @override
  String get map_manageRepeater => 'Manage Repeater';

  @override
  String get map_tapToAdd => 'Tap on nodes to add them to the path.';

  @override
  String get map_runTrace => 'Run path trace';

  @override
  String get map_runTraceWithReturnPath => 'Return back on the same path.';

  @override
  String get map_removeLast => 'Remove Last';

  @override
  String get map_pathTraceCancelled => 'Path trace cancelled.';

  @override
  String get mapCache_title => 'Offline Map Cache';

  @override
  String get mapCache_selectAreaFirst => 'Select an area to cache first';

  @override
  String get mapCache_noTilesToDownload => 'No tiles to download for this area';

  @override
  String get mapCache_downloadTilesTitle => 'Download tiles';

  @override
  String mapCache_downloadTilesPrompt(int count) {
    return 'Download $count tiles for offline use?';
  }

  @override
  String get mapCache_downloadAction => 'Download';

  @override
  String mapCache_cachedTiles(int count) {
    return 'Cached $count tiles';
  }

  @override
  String mapCache_cachedTilesWithFailed(int downloaded, int failed) {
    return 'Cached $downloaded tiles ($failed failed)';
  }

  @override
  String get mapCache_clearOfflineCacheTitle => 'Clear offline cache';

  @override
  String get mapCache_clearOfflineCachePrompt => 'Remove all cached map tiles?';

  @override
  String get mapCache_offlineCacheCleared => 'Offline cache cleared';

  @override
  String get mapCache_noAreaSelected => 'No area selected';

  @override
  String get mapCache_cacheArea => 'Cache Area';

  @override
  String get mapCache_useCurrentView => 'Use Current View';

  @override
  String get mapCache_zoomRange => 'Zoom Range';

  @override
  String mapCache_estimatedTiles(int count) {
    return 'Estimated tiles: $count';
  }

  @override
  String mapCache_downloadedTiles(int completed, int total) {
    return 'Downloaded $completed / $total';
  }

  @override
  String get mapCache_downloadTilesButton => 'Download Tiles';

  @override
  String get mapCache_clearCacheButton => 'Clear Cache';

  @override
  String mapCache_failedDownloads(int count) {
    return 'Failed downloads: $count';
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
  String get time_justNow => 'Just now';

  @override
  String time_minutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String time_hoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String time_daysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get time_hour => 'hour';

  @override
  String get time_hours => 'hours';

  @override
  String get time_day => 'day';

  @override
  String get time_days => 'days';

  @override
  String get time_week => 'week';

  @override
  String get time_weeks => 'weeks';

  @override
  String get time_month => 'month';

  @override
  String get time_months => 'months';

  @override
  String get time_minutes => 'minutes';

  @override
  String get time_allTime => 'All Time';

  @override
  String get dialog_disconnect => 'Disconnect';

  @override
  String get dialog_disconnectConfirm =>
      'Are you sure you want to disconnect from this device?';

  @override
  String get login_repeaterLogin => 'Repeater Login';

  @override
  String get login_roomLogin => 'Room Server Login';

  @override
  String get login_password => 'Password';

  @override
  String get login_enterPassword => 'Enter password';

  @override
  String get login_savePassword => 'Save password';

  @override
  String get login_savePasswordSubtitle =>
      'Password will be stored securely on this device';

  @override
  String get login_repeaterDescription =>
      'Enter the repeater password for guest or admin access.';

  @override
  String get login_roomDescription =>
      'Enter the room password for guest or admin access.';

  @override
  String get login_routing => 'Routing';

  @override
  String get login_routingMode => 'Routing mode';

  @override
  String get login_autoUseSavedPath => 'Auto (use saved path)';

  @override
  String get login_forceFloodMode => 'Force Flood Mode';

  @override
  String get login_managePaths => 'Manage Paths';

  @override
  String get login_login => 'Login';

  @override
  String login_attempt(int current, int max) {
    return 'Attempt $current/$max';
  }

  @override
  String login_failed(String error) {
    return 'Login failed: $error';
  }

  @override
  String get login_failedMessage =>
      'Login failed. Either the password is incorrect or the repeater is unreachable.';

  @override
  String get common_reload => 'Reload';

  @override
  String get common_clear => 'Clear';

  @override
  String path_currentPath(String path) {
    return 'Current path: $path';
  }

  @override
  String path_usingHopsPath(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hops',
      one: 'hop',
    );
    return 'Using $count $_temp0 path';
  }

  @override
  String get path_enterCustomPath => 'Enter Custom Path';

  @override
  String get path_currentPathLabel => 'Current path';

  @override
  String get path_suggestedRoute => 'Suggested route (shortest heard)';

  @override
  String get path_searchRepeaters => 'Search repeaters';

  @override
  String get path_hexPrefixInstructions =>
      'Enter each hop\'s hex prefix, separated by commas.';

  @override
  String get path_hexPrefixExample =>
      'Tap nodes below, or enter each hop\'s hex prefix, comma-separated.';

  @override
  String get path_labelHexPrefixes => 'Path (hex prefixes)';

  @override
  String get path_helperMaxHops => 'Max 64 hops.';

  @override
  String get path_selectFromContacts => 'Or select from contacts:';

  @override
  String get path_noRepeatersFound => 'No repeaters or room servers found.';

  @override
  String get path_customPathsRequire =>
      'Custom paths require intermediate hops that can relay messages.';

  @override
  String path_invalidHexPrefixes(String prefixes) {
    return 'Invalid hex prefixes: $prefixes';
  }

  @override
  String get path_tooLong => 'Path too long. Maximum 64 hops allowed.';

  @override
  String get path_setPath => 'Set Path';

  @override
  String get repeater_management => 'Repeater Management';

  @override
  String get room_management => 'Room Server Management';

  @override
  String get repeater_guest => 'Repeater Information';

  @override
  String get room_guest => 'Room Server Information';

  @override
  String get repeater_managementTools => 'Management Tools';

  @override
  String get repeater_guestTools => 'Guest Tools';

  @override
  String get repeater_status => 'Status';

  @override
  String get repeater_statusSubtitle =>
      'View repeater status, stats, and neighbors';

  @override
  String get repeater_telemetry => 'Telemetry';

  @override
  String get repeater_telemetrySubtitle =>
      'View telemetry of sensors and system stats';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Send commands to the repeater';

  @override
  String get repeater_neighbors => 'Neighbors';

  @override
  String get repeater_neighborsSubtitle => 'View zero hop neighbors.';

  @override
  String get repeater_settings => 'Settings';

  @override
  String get repeater_settingsSubtitle => 'Configure repeater parameters';

  @override
  String get repeater_clockSyncAfterLogin => 'Clock sync after login';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Automatically send \"clock sync\" after a successful login';

  @override
  String get repeater_statusTitle => 'Repeater Status';

  @override
  String get repeater_routingMode => 'Routing mode';

  @override
  String get repeater_autoUseSavedPath => 'Auto (use saved path)';

  @override
  String get repeater_forceFloodMode => 'Force Flood Mode';

  @override
  String get repeater_pathManagement => 'Path management';

  @override
  String get repeater_refresh => 'Refresh';

  @override
  String get repeater_statusRequestTimeout => 'Status request timed out.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Error loading status: $error';
  }

  @override
  String get repeater_systemInformation => 'System Information';

  @override
  String get repeater_battery => 'Battery';

  @override
  String get repeater_clockAtLogin => 'Clock (at login)';

  @override
  String get repeater_uptime => 'Uptime';

  @override
  String get repeater_queueLength => 'Queue Length';

  @override
  String get repeater_debugFlags => 'Debug Flags';

  @override
  String get repeater_radioStatistics => 'Radio Statistics';

  @override
  String get repeater_lastRssi => 'Last RSSI';

  @override
  String get repeater_lastSnr => 'Last SNR';

  @override
  String get repeater_noiseFloor => 'Noise Floor';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_chanUtil => 'Channel Utilization';

  @override
  String get repeater_packetStatistics => 'Packet Statistics';

  @override
  String get repeater_sent => 'Sent';

  @override
  String get repeater_received => 'Received';

  @override
  String get repeater_duplicates => 'Duplicates';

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
    return 'Total: $total, Flood: $flood, Direct: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Total: $total, Flood: $flood, Direct: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Flood: $flood, Direct: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Total: $total';
  }

  @override
  String get repeater_settingsTitle => 'Repeater Settings';

  @override
  String get repeater_basicSettings => 'Basic Settings';

  @override
  String get repeater_repeaterName => 'Repeater Name';

  @override
  String get repeater_repeaterNameHelper => 'Display name for this repeater';

  @override
  String get repeater_adminPassword => 'Admin Password';

  @override
  String get repeater_adminPasswordHelper => 'Full access password';

  @override
  String get repeater_guestPassword => 'Guest Password';

  @override
  String get repeater_guestPasswordHelper => 'Read-only access password';

  @override
  String get repeater_radioSettings => 'Radio Settings';

  @override
  String get repeater_frequencyMhz => 'Frequency (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Power';

  @override
  String get repeater_txPowerHelper => '1-30 dBm';

  @override
  String get repeater_bandwidth => 'Bandwidth';

  @override
  String get repeater_spreadingFactor => 'Spreading Factor';

  @override
  String get repeater_codingRate => 'Coding Rate';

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
  String get repeater_locationSettings => 'Location Settings';

  @override
  String get repeater_latitude => 'Latitude';

  @override
  String get repeater_latitudeHelper => 'Decimal degrees (e.g., 37.7749)';

  @override
  String get repeater_longitude => 'Longitude';

  @override
  String get repeater_longitudeHelper => 'Decimal degrees (e.g., -122.4194)';

  @override
  String get repeater_features => 'Features';

  @override
  String get repeater_packetForwarding => 'Packet Forwarding';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Enable repeater to forward packets';

  @override
  String get repeater_guestAccess => 'Guest Access';

  @override
  String get repeater_guestAccessSubtitle => 'Allow read-only guest access';

  @override
  String get repeater_privacyMode => 'Privacy Mode';

  @override
  String get repeater_privacyModeSubtitle =>
      'Hide name/location in advertisements';

  @override
  String get repeater_advertisementSettings => 'Advertisement Settings';

  @override
  String get repeater_localAdvertInterval => 'Local Advertisement Interval';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get repeater_floodAdvertInterval => 'Flood Advertisement Interval';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours hours';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Encrypted Advertisement Interval';

  @override
  String get repeater_dangerZone => 'Danger Zone';

  @override
  String get repeater_rebootRepeater => 'Reboot Repeater';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Restart the repeater device';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Are you sure you want to reboot this repeater?';

  @override
  String get repeater_regenerateIdentityKey => 'Regenerate Identity Key';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Generate new public/private key pair';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'This will generate a new identity for the repeater. Continue?';

  @override
  String get repeater_eraseFileSystem => 'Erase File System';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Format the repeater file system';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'WARNING: This will erase all data on the repeater. This cannot be undone!';

  @override
  String get repeater_eraseSerialOnly =>
      'Erase is only available over serial console.';

  @override
  String repeater_commandSent(String command) {
    return 'Command sent: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Error sending command: $error';
  }

  @override
  String get repeater_confirm => 'Confirm';

  @override
  String get repeater_settingsSaved => 'Settings saved successfully';

  @override
  String get repeater_rxGain => 'Boosted RX gain';

  @override
  String get repeater_rxGainHelper =>
      'Higher sensitivity, more current draw (SX1262/SX1268 only)';

  @override
  String get repeater_refreshRxGain => 'Refresh boosted RX gain';

  @override
  String get repeater_multiAcks => 'Multi-ACKs';

  @override
  String get repeater_multiAcksSubtitle =>
      'Acknowledge messages over multiple paths for better delivery';

  @override
  String get repeater_refreshMultiAcks => 'Refresh multi-ACKs';

  @override
  String get repeater_networkHealth => 'Network health';

  @override
  String get repeater_loopDetect => 'Loop detection';

  @override
  String get repeater_loopDetectHelper =>
      'Drop flood packets that look like routing loops';

  @override
  String get repeater_loopDetectOff => 'Off';

  @override
  String get repeater_loopDetectMinimal => 'Minimal';

  @override
  String get repeater_loopDetectModerate => 'Moderate';

  @override
  String get repeater_loopDetectStrict => 'Strict';

  @override
  String get repeater_dutyCycle => 'Duty cycle';

  @override
  String get repeater_dutyCycleHelper => 'Maximum percentage of airtime';

  @override
  String repeater_dutyCyclePercent(int percent) {
    return '$percent%';
  }

  @override
  String get repeater_ownerInfo => 'Operator info';

  @override
  String get repeater_ownerInfoHelper => 'Public metadata for this repeater';

  @override
  String get repeater_refreshOwnerInfo => 'Refresh operator info';

  @override
  String get repeater_floodMax => 'Flood max hops';

  @override
  String get repeater_floodMaxHelper =>
      'Maximum hops a flood packet may travel (0-64)';

  @override
  String get repeater_advancedSettings => 'Advanced';

  @override
  String get repeater_advancedSettingsSubtitle =>
      'Tuning knobs for experienced operators';

  @override
  String get repeater_pathHashMode => 'Path hash mode';

  @override
  String get repeater_pathHashModeHelper =>
      'Bytes used to encode this repeater\'s ID in flood path/loop-detect tags. 0=1 byte (256 IDs, up to 64 hops), 1=2 bytes (65K IDs, up to 32 hops), 2=3 bytes (16M IDs, up to 21 hops). v1.13 and older firmware drops multi-byte paths. Only raise once your network is on v1.14+.';

  @override
  String get repeater_txDelay => 'Flood TX delay';

  @override
  String get repeater_txDelayHelper =>
      'Retransmit spacing for flood traffic, as a multiplier of the packet\'s airtime (0-2, default 0.5). Higher = fewer collisions but slower delivery.';

  @override
  String get repeater_directTxDelay => 'Direct TX delay';

  @override
  String get repeater_directTxDelayHelper =>
      'Retransmit spacing for direct (non-flood) traffic, as a multiplier of the packet\'s airtime (0-2, default 0.3).';

  @override
  String get repeater_intThresh => 'Interference threshold';

  @override
  String get repeater_intThreshHelper =>
      'Threshold passed to the radio\'s noise-floor calibration so it rejects interference above this level. 0 disables. Only raise if you see RX errors in a noisy band.';

  @override
  String get repeater_agcResetInterval => 'AGC reset interval';

  @override
  String get repeater_agcResetIntervalHelper =>
      'How often to reset the radio\'s automatic gain control to recover from a stuck gain state. Seconds, snapped down to a multiple of 4. 0 disables periodic resets.';

  @override
  String get repeater_actionsTitle => 'Actions';

  @override
  String get repeater_sendAdvert => 'Send flood advert';

  @override
  String get repeater_sendAdvertSubtitle =>
      'Broadcast a flood advert through the network';

  @override
  String get repeater_sendAdvertZeroHop => 'Send zero-hop advert';

  @override
  String get repeater_sendAdvertZeroHopSubtitle =>
      'Broadcast a one-hop advert (no relays)';

  @override
  String get repeater_clockSync => 'Sync clock now';

  @override
  String get repeater_clockSyncSubtitle =>
      'Push your phone\'s time to the repeater';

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
      'Settings saved. Reboot the repeater to apply';

  @override
  String repeater_settingsPartialFailure(String failures) {
    return 'Some settings failed: $failures';
  }

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Error saving settings: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Refresh Basic Settings';

  @override
  String get repeater_refreshRadioSettings => 'Refresh Radio Settings';

  @override
  String get repeater_refreshTxPower => 'Refresh TX power';

  @override
  String get repeater_refreshPacketForwarding => 'Refresh Packet Forwarding';

  @override
  String get repeater_refreshGuestAccess => 'Refresh Guest Access';

  @override
  String get repeater_refreshPrivacyMode => 'Refresh Privacy Mode';

  @override
  String repeater_refreshed(String label) {
    return '$label refreshed';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Error refreshing $label';
  }

  @override
  String get repeater_cliTitle => 'Repeater CLI';

  @override
  String get repeater_debugNextCommand => 'Debug Next Command';

  @override
  String get repeater_commandHelp => 'Command Help';

  @override
  String get repeater_clearHistory => 'Clear History';

  @override
  String get repeater_noCommandsSent => 'No commands sent yet';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Type a command below or use quick commands';

  @override
  String get repeater_enterCommandHint => 'Enter command...';

  @override
  String get repeater_previousCommand => 'Previous command';

  @override
  String get repeater_nextCommand => 'Next command';

  @override
  String get repeater_enterCommandFirst => 'Enter a command first';

  @override
  String get repeater_cliCommandFrameTitle => 'CLI Command Frame';

  @override
  String repeater_cliCommandError(String error) {
    return 'Error: $error';
  }

  @override
  String repeater_cliCommandTimeout(String seconds) {
    return 'Command timed out after $seconds seconds';
  }

  @override
  String get repeater_cliQuickGetName => 'Get Name';

  @override
  String get repeater_cliQuickGetRadio => 'Get Radio';

  @override
  String get repeater_cliQuickGetTx => 'Get TX';

  @override
  String get repeater_cliQuickNeighbors => 'Neighbors';

  @override
  String get repeater_cliQuickVersion => 'Version';

  @override
  String get repeater_cliQuickAdvertise => 'Advertise';

  @override
  String get repeater_cliQuickClock => 'Clock';

  @override
  String get repeater_cliQuickClockSync => 'Clock Sync';

  @override
  String get repeater_cliQuickDiscovery => 'Discover Neighbors';

  @override
  String get repeater_cliHelpAdvert => 'Sends an advertisement packet';

  @override
  String get repeater_cliHelpReboot =>
      'Reboots the device. (note, you\'ll prob get \'Timeout\' which is normal)';

  @override
  String get repeater_cliHelpClock =>
      'Displays current time per device\'s clock.';

  @override
  String get repeater_cliHelpPassword =>
      'Sets a new admin password for the device.';

  @override
  String get repeater_cliHelpVersion =>
      'Shows the device version and firmware build date.';

  @override
  String get repeater_cliHelpClearStats =>
      'Resets various stats counters to zero.';

  @override
  String get repeater_cliHelpSetAf => 'Sets the air-time-factor.';

  @override
  String get repeater_cliHelpSetTx =>
      'Sets LoRa transmit power in dBm. (reboot to apply)';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Enables or disables the repeater role for this node.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Room server) If \'on\', then login in blank password will be allowed, but cannot Post to room. (just read only)';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Sets the maximum number of hops of inbound flood packet (if >= max, packet is not forwarded)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Sets the Interference Threshold (in DB). Default is 14. Set to 0 to disable channel interference detection.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Sets the interval to reset the Auto Gain Controller. Set to 0 to disable.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Enables or disables the \'double ACKs\' feature.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Sets the timer interval in minutes to send a local (zero-hop) advertisement packet. Set to 0 to disable.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Sets the timer interval in hours to send a flood advertisement packet. Set to 0 to disable.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Sets/updates the guest password. (for repeaters, guest logins can send the \"Get Stats\" request)';

  @override
  String get repeater_cliHelpSetName => 'Sets the advertisement name.';

  @override
  String get repeater_cliHelpSetLat =>
      'Sets the advertisement map latitude. (decimal degrees)';

  @override
  String get repeater_cliHelpSetLon =>
      'Sets the advertisement map longitude. (decimal degrees)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Sets completely new radio params, and saves to preferences. Requires a \"reboot\" command to apply.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Sets (experimental) base (must be > 1 for effect) for applying slight delay to received packets, based on signal strength/score. Set to 0 to disable.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Sets a factor multiplied with time-on-air for a flood-mode packet and with a randomized slot system, to delay its forwarding. (to decrease likelihood of collisions)';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Same as txdelay, but for applying a random delay to the forwarding of direct-mode packets.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Enable/Disable bridge.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Set delay before retransmitting packets.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Choose wether the bridge will retransmit received packets or transmitted packets.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Set serial link baudrate for rs232 bridges.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Set bridge secret for espnow bridges.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Sets custom factor to adjust reported battery voltage (only supported on select boards).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Sets temporary radio params for the given number of minutes, reverting to original radio params afterward. (does NOT save to preferences).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Modifies the ACL. Removes matching entry (by pubkey prefix) if \"permissions\" is zero. Adds new entry if pubkey-hex is full length and is not currently in ACL. Updates entry by matching pubkey prefix. Permission bits vary per firmware role, but low 2 bits are: 0 (Guest), 1 (Read only), 2 (Read write), 3 (Admin)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Gets bridge type none, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Starts packet logging to file system.';

  @override
  String get repeater_cliHelpLogStop => 'Stops packet logging to file system.';

  @override
  String get repeater_cliHelpLogErase =>
      'Erases the packet logs from file system.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Shows a list of other repeater nodes heard via zero-hop adverts. Each line is id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Removes first matching entry (by pubkey prefix (hex)), from neighbors list.';

  @override
  String get repeater_cliHelpRegion =>
      '(serial only) Lists all defined regions and current flood permissions.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'NOTE: this is a special multi-command invocation. Each subsequent command is a region name (indented with spaces to indicate parent hierarchy, with one space at minimum). Terminated by sending a blank line/command.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Searches for region with given name prefix (or \"*\" for the global scope). Replies with \"-> region-name (parent-name) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Adds or updates a region definition with given name.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Removes a region definition with given name. (must match exactly, and have no child regions)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Sets the \'F\'lood permission for the given region. (\'*\' for the global/legacy scope)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Removes the \'F\'lood permission for the given region. (NOTE: at this stage NOT advised to use this on the global/legacy scope!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Replies with the current \'home\' region. (Note applied anywhere yet, reserved for future)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Sets the \'home\' region.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Persists the region list/map to storage.';

  @override
  String get repeater_cliHelpGps =>
      'Gives status of gps. When gps is off, it replies only off, if on it replies with on, status, fix, sat count';

  @override
  String get repeater_cliHelpGpsOnOff => 'Toggles gps power state.';

  @override
  String get repeater_cliHelpGpsSync => 'Syncs node time with gps clock.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Sets node\'s position to gps coordinates and save preferences.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Gives location advert configuration of the node:\n- none: don\'t include location in adverts\n- share: share gps location (from SensorManager)\n- prefs: advert the location stored in preferences';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Sets location advert configuration.';

  @override
  String get repeater_commandsListTitle => 'Commands List';

  @override
  String get repeater_commandsListNote =>
      'NOTE: for the various \"set ...\" commands, there is also a \"get ...\" command.';

  @override
  String get repeater_general => 'General';

  @override
  String get repeater_settingsCategory => 'Settings';

  @override
  String get repeater_bridge => 'Bridge';

  @override
  String get repeater_logging => 'Logging';

  @override
  String get repeater_neighborsRepeaterOnly => 'Neighbors (Repeater only)';

  @override
  String get repeater_regionManagementRepeaterOnly =>
      'Region Management (Repeater only)';

  @override
  String get repeater_regionNote =>
      'Region commands have been introduced to manage region definitions and permissions.';

  @override
  String get repeater_gpsManagement => 'GPS Management';

  @override
  String get repeater_gpsNote =>
      'gps command has been introduced to manage location related topics.';

  @override
  String get repeater_getCategory => 'Get Values';

  @override
  String get repeater_powerMgmt => 'Power Management';

  @override
  String get repeater_sensors => 'Sensors';

  @override
  String get repeater_cliHelpPowerOff =>
      'Powers the device off. (no response expected)';

  @override
  String get repeater_cliHelpClkReboot =>
      'Resets the clock to a known epoch and reboots the device.';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Sends a zero-hop advertisement (immediate neighbors only).';

  @override
  String get repeater_cliHelpStartOta =>
      'Starts an over-the-air firmware update on supported boards.';

  @override
  String get repeater_cliHelpTime =>
      'Sets the device clock to the given Unix epoch seconds. Clock cannot move backwards.';

  @override
  String get repeater_cliHelpBoard =>
      'Shows the board manufacturer / hardware identifier.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Sends a node-discovery request to nearby neighbors. (Repeater only)';

  @override
  String get repeater_cliHelpPowersaving =>
      'Shows whether powersaving mode is on or off.';

  @override
  String get repeater_cliHelpPowersavingOnOff =>
      'Enables or disables powersaving mode (where supported).';

  @override
  String get repeater_cliHelpErase =>
      '(Serial only) Formats the device file system. Wipes all settings and contacts.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Sets the maximum allowed transmit duty cycle as a percentage (1-100). Internally adjusts the airtime factor.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      '(Serial only) Replaces the device identity private key. Reboot required to apply. Generates a new public key.';

  @override
  String get repeater_cliHelpSetRadioRxGain =>
      '(SX126x only) Toggles boosted RX gain for improved sensitivity at higher current draw.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Sets the owner contact info string included in adverts. Use \'|\' for newlines.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Sets the path-hash mode. 0 = legacy, 1 = standard, 2 = strict. Affects how routing paths are matched.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Sets the routing loop-detection sensitivity: off, minimal, moderate, or strict.';

  @override
  String get repeater_cliHelpSetFreq =>
      '(Serial only) Quickly sets just the frequency. Reboot required. Prefer \"set radio\" for full radio params.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      '(ESPNow bridge only) Sets the WiFi channel (1-14) used by the bridge.';

  @override
  String get repeater_cliHelpGetName => 'Shows the configured node name.';

  @override
  String get repeater_cliHelpGetRole =>
      'Shows the firmware role (Repeater, Room Server, etc.).';

  @override
  String get repeater_cliHelpGetPublicKey => 'Shows the device public key.';

  @override
  String get repeater_cliHelpGetPrvKey =>
      '(Serial only) Shows the device private key. Treat as a secret.';

  @override
  String get repeater_cliHelpGetRepeat =>
      'Shows whether packet forwarding (repeater role) is on or off.';

  @override
  String get repeater_cliHelpGetTx => 'Shows the current TX power in dBm.';

  @override
  String get repeater_cliHelpGetFreq =>
      'Shows the configured radio frequency in MHz.';

  @override
  String get repeater_cliHelpGetRadio =>
      'Shows full radio params: freq, bandwidth, spreading factor, coding rate.';

  @override
  String get repeater_cliHelpGetRadioRxGain =>
      '(SX126x only) Shows the RX boosted gain state.';

  @override
  String get repeater_cliHelpGetAf => 'Shows the current airtime factor.';

  @override
  String get repeater_cliHelpGetDutyCycle =>
      'Shows the current allowed duty cycle as a percentage.';

  @override
  String get repeater_cliHelpGetIntThresh =>
      'Shows the channel interference threshold in dB.';

  @override
  String get repeater_cliHelpGetAgcResetInterval =>
      'Shows the AGC reset interval in seconds.';

  @override
  String get repeater_cliHelpGetMultiAcks =>
      'Shows whether double-ACK mode is on (1) or off (0).';

  @override
  String get repeater_cliHelpGetAllowReadOnly =>
      'Shows whether guest read-only access is allowed.';

  @override
  String get repeater_cliHelpGetAdvertInterval =>
      'Shows the local advertisement interval in minutes.';

  @override
  String get repeater_cliHelpGetFloodAdvertInterval =>
      'Shows the flood advertisement interval in hours.';

  @override
  String get repeater_cliHelpGetGuestPassword =>
      'Shows the configured guest password.';

  @override
  String get repeater_cliHelpGetLat => 'Shows the configured latitude.';

  @override
  String get repeater_cliHelpGetLon => 'Shows the configured longitude.';

  @override
  String get repeater_cliHelpGetRxDelay => 'Shows the rxdelay base value.';

  @override
  String get repeater_cliHelpGetTxDelay =>
      'Shows the flood-mode txdelay factor.';

  @override
  String get repeater_cliHelpGetDirectTxDelay =>
      'Shows the direct-mode txdelay factor.';

  @override
  String get repeater_cliHelpGetFloodMax =>
      'Shows the maximum flood hop count.';

  @override
  String get repeater_cliHelpGetOwnerInfo =>
      'Shows the owner contact info string.';

  @override
  String get repeater_cliHelpGetPathHashMode =>
      'Shows the path-hash mode (0/1/2).';

  @override
  String get repeater_cliHelpGetLoopDetect =>
      'Shows the loop-detection sensitivity.';

  @override
  String get repeater_cliHelpGetAcl =>
      '(Serial only) Lists the access-control entries on a repeater.';

  @override
  String get repeater_cliHelpGetBridgeEnabled =>
      'Shows whether the bridge is enabled.';

  @override
  String get repeater_cliHelpGetBridgeDelay => 'Shows the bridge delay in ms.';

  @override
  String get repeater_cliHelpGetBridgeSource =>
      'Shows whether the bridge logs RX or TX packets.';

  @override
  String get repeater_cliHelpGetBridgeBaud =>
      '(RS232 bridge only) Shows the bridge baud rate.';

  @override
  String get repeater_cliHelpGetBridgeChannel =>
      '(ESPNow bridge only) Shows the bridge WiFi channel.';

  @override
  String get repeater_cliHelpGetBridgeSecret =>
      '(ESPNow bridge only) Shows the bridge shared secret.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      '(NRF52 only) Shows the bootloader version.';

  @override
  String get repeater_cliHelpGetAdcMultiplier =>
      'Shows the ADC multiplier (battery-voltage scaling).';

  @override
  String get repeater_cliHelpGetPwrMgtSupport =>
      'Reports whether the board has power-management support.';

  @override
  String get repeater_cliHelpGetPwrMgtSource =>
      'Shows the current power source: external or battery.';

  @override
  String get repeater_cliHelpGetPwrMgtBootReason =>
      'Shows the most recent reset and shutdown reasons.';

  @override
  String get repeater_cliHelpGetPwrMgtBootMv =>
      'Shows the boot-time battery voltage in mV.';

  @override
  String get repeater_cliHelpSensorGet =>
      'Reads a custom sensor setting by key.';

  @override
  String get repeater_cliHelpSensorSet => 'Writes a custom sensor setting.';

  @override
  String get repeater_cliHelpSensorList =>
      'Lists all custom sensor settings, paginated from optional start index.';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Shows the current default region scope.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Sets the default region scope. Use \"<null>\" to clear.';

  @override
  String get repeater_cliHelpRegionListAllowed =>
      'Lists regions that allow flood traffic.';

  @override
  String get repeater_cliHelpRegionListDenied =>
      'Lists regions that deny flood traffic.';

  @override
  String get repeater_cliHelpStatsPackets =>
      '(Serial only) Shows packet-level statistics.';

  @override
  String get repeater_cliHelpStatsRadio =>
      '(Serial only) Shows radio statistics.';

  @override
  String get repeater_cliHelpStatsCore =>
      '(Serial only) Shows core firmware statistics.';

  @override
  String get telemetry_receivedData => 'Received Telemetry Data';

  @override
  String get telemetry_requestTimeout => 'Telemetry request timed out.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Error loading telemetry: $error';
  }

  @override
  String get telemetry_noData => 'No telemetry data available.';

  @override
  String telemetry_channelTitle(int channel) {
    return 'Channel $channel';
  }

  @override
  String get telemetry_batteryLabel => 'Battery';

  @override
  String get telemetry_voltageLabel => 'Voltage';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU Temperature';

  @override
  String get telemetry_temperatureLabel => 'Temperature';

  @override
  String get telemetry_currentLabel => 'Current';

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
  String get telemetry_digitalInputLabel => 'Digital Input';

  @override
  String get telemetry_digitalOutputLabel => 'Digital Output';

  @override
  String get telemetry_analogInputLabel => 'Analog Input';

  @override
  String get telemetry_analogOutputLabel => 'Analog Output';

  @override
  String get telemetry_genericLabel => 'Generic Sensor';

  @override
  String get telemetry_luminosityLabel => 'Luminosity';

  @override
  String get telemetry_presenceLabel => 'Presence';

  @override
  String get telemetry_humidityLabel => 'Humidity';

  @override
  String get telemetry_accelerometerLabel => 'Accelerometer';

  @override
  String get telemetry_pressureLabel => 'Pressure';

  @override
  String get telemetry_altitudeLabel => 'Altitude';

  @override
  String get telemetry_frequencyLabel => 'Frequency';

  @override
  String get telemetry_percentageLabel => 'Percentage';

  @override
  String get telemetry_concentrationLabel => 'Concentration';

  @override
  String get telemetry_powerLabel => 'Power';

  @override
  String get telemetry_distanceLabel => 'Distance';

  @override
  String get telemetry_energyLabel => 'Energy';

  @override
  String get telemetry_directionLabel => 'Direction';

  @override
  String get telemetry_timeLabel => 'Time';

  @override
  String get telemetry_gyrometerLabel => 'Gyrometer';

  @override
  String get telemetry_colourLabel => 'Colour';

  @override
  String get telemetry_gpsLabel => 'GPS';

  @override
  String get telemetry_switchLabel => 'Switch';

  @override
  String get telemetry_polylineLabel => 'Polyline';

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
  String get telemetry_autoFetchQuantity => 'Requests quantity';

  @override
  String get telemetry_error => 'Unable to retrieve data';

  @override
  String get neighbors_receivedData => 'Received Neighbors Data';

  @override
  String get neighbors_requestTimedOut => 'Neighbors request timed out.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Error loading neighbors: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Repeaters Neighbors';

  @override
  String get neighbors_noData => 'No neighbors data available.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Unknown $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Heard: $time ago';
  }

  @override
  String get channelPath_title => 'Packet Path';

  @override
  String get channelPath_viewMap => 'View map';

  @override
  String get channelPath_otherObservedPaths => 'Other Observed Paths';

  @override
  String get channelPath_repeaterHops => 'Repeater Hops';

  @override
  String get channelPath_noHopDetails =>
      'Hop details are not provided for this packet.';

  @override
  String get channelPath_messageDetails => 'Message Details';

  @override
  String get channelPath_senderLabel => 'Sender';

  @override
  String get channelPath_timeLabel => 'Time';

  @override
  String get channelPath_repeatsLabel => 'Repeats';

  @override
  String channelPath_pathLabel(int index) {
    return 'Path $index';
  }

  @override
  String get channelPath_observedLabel => 'Observed';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Observed path $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'No location data';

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
  String get channelPath_unknownPath => 'Unknown';

  @override
  String get channelPath_floodPath => 'Flood';

  @override
  String get channelPath_directPath => 'Direct';

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 of $total hops';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed of $total hops';
  }

  @override
  String get channelPath_mapTitle => 'Path Map';

  @override
  String get channelPath_noRepeaterLocations =>
      'No repeater locations available for this path.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Path $index (Primary)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Path';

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
  String get channelPath_observedPathHeader => 'Observed Path';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'No hop details available for this packet.';

  @override
  String get channelPath_unknownRepeater => 'Unknown Repeater';

  @override
  String get community_title => 'Community';

  @override
  String get community_create => 'Create Community';

  @override
  String get community_createDesc =>
      'Create a new community and share via QR code.';

  @override
  String get community_join => 'Join';

  @override
  String get community_joinTitle => 'Join Community';

  @override
  String community_joinConfirmation(String name) {
    return 'Do you want to join the community \"$name\"?';
  }

  @override
  String get community_scanQr => 'Scan Community QR';

  @override
  String get community_scanInstructions =>
      'Point the camera at a community QR code';

  @override
  String get community_showQr => 'Show QR Code';

  @override
  String get community_publicChannel => 'Community Public';

  @override
  String get community_hashtagChannel => 'Community Hashtag';

  @override
  String get community_name => 'Community Name';

  @override
  String get community_enterName => 'Enter community name';

  @override
  String community_created(String name) {
    return 'Community \"$name\" created';
  }

  @override
  String community_joined(String name) {
    return 'Joined community \"$name\"';
  }

  @override
  String get community_qrTitle => 'Share Community';

  @override
  String community_qrInstructions(String name) {
    return 'Scan this QR code to join \"$name\"';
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
      'Community hashtag channels are only joinable by members of the community';

  @override
  String get community_invalidQrCode => 'Invalid community QR code';

  @override
  String get community_alreadyMember => 'Already a Member';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'You are already a member of \"$name\".';
  }

  @override
  String get community_addPublicChannel => 'Add Community Public Channel';

  @override
  String get community_addPublicChannelHint =>
      'Automatically add the public channel for this community';

  @override
  String get community_noCommunities => 'No communities joined yet';

  @override
  String get community_scanOrCreate =>
      'Scan a QR code or create a community to get started';

  @override
  String get community_manageCommunities => 'Manage Communities';

  @override
  String get community_delete => 'Leave Community';

  @override
  String community_deleteConfirm(String name) {
    return 'Leave \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'This will also delete $count channel(s) and their messages.';
  }

  @override
  String community_deleted(String name) {
    return 'Left community \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Regenerate Secret';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Regenerate the secret key for \"$name\"? All members will need to scan the new QR code to continue communicating.';
  }

  @override
  String get community_regenerate => 'Regenerate';

  @override
  String community_secretRegenerated(String name) {
    return 'Secret regenerated for \"$name\"';
  }

  @override
  String get community_updateSecret => 'Update Secret';

  @override
  String community_secretUpdated(String name) {
    return 'Secret updated for \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Scan the new QR code to update the secret for \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Add Community Hashtag';

  @override
  String get community_addHashtagChannelDesc =>
      'Add a hashtag channel for this community';

  @override
  String get community_selectCommunity => 'Select Community';

  @override
  String get community_regularHashtag => 'Regular Hashtag';

  @override
  String get community_regularHashtagDesc => 'Public hashtag (anyone can join)';

  @override
  String get community_communityHashtag => 'Community Hashtag';

  @override
  String get community_communityHashtagDesc => 'Private to community members';

  @override
  String community_forCommunity(String name) {
    return 'For $name';
  }

  @override
  String get listFilter_tooltip => 'Filter and sort';

  @override
  String get listFilter_sortBy => 'Sort by';

  @override
  String get listFilter_latestMessages => 'Latest messages';

  @override
  String get listFilter_heardRecently => 'Heard recently';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filters';

  @override
  String get listFilter_all => 'All';

  @override
  String get listFilter_favorites => 'Favorites';

  @override
  String get listFilter_addToFavorites => 'Add to favorites';

  @override
  String get listFilter_removeFromFavorites => 'Remove from favorites';

  @override
  String get listFilter_users => 'Users';

  @override
  String get listFilter_repeaters => 'Repeaters';

  @override
  String get listFilter_roomServers => 'Room servers';

  @override
  String get listFilter_sensors => 'Sensors';

  @override
  String get listFilter_unreadOnly => 'Unread only';

  @override
  String get listFilter_newGroup => 'New group';

  @override
  String get pathTrace_you => 'You';

  @override
  String get pathTrace_failed => 'Path trace failed.';

  @override
  String get pathTrace_notAvailable => 'Path trace not available.';

  @override
  String get pathTrace_refreshTooltip => 'Refresh Path Trace.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'One or more of the hops is missing a location!';

  @override
  String get pathTrace_clearTooltip => 'Clear path.';

  @override
  String get losSelectStartEnd => 'Select start and end nodes for LOS.';

  @override
  String losRunFailed(String error) {
    return 'Line-of-sight check failed: $error';
  }

  @override
  String get losClearAllPoints => 'Clear all points';

  @override
  String get losRunToViewElevationProfile =>
      'Run LOS to view elevation profile';

  @override
  String get losMenuTitle => 'LOS Menu';

  @override
  String get losMenuSubtitle => 'Tap nodes or long-press map for custom points';

  @override
  String get losShowDisplayNodes => 'Show display nodes';

  @override
  String get losCustomPoints => 'Custom points';

  @override
  String losCustomPointLabel(int index) {
    return 'Custom $index';
  }

  @override
  String get losPointA => 'Point A';

  @override
  String get losPointB => 'Point B';

  @override
  String losAntennaA(String value, String unit) {
    return 'Antenna A: $value $unit';
  }

  @override
  String losAntennaB(String value, String unit) {
    return 'Antenna B: $value $unit';
  }

  @override
  String get losRun => 'Run LOS';

  @override
  String get losNoElevationData => 'No elevation data';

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
    return '$distance $distanceUnit, blocked by $obstruction $heightUnit';
  }

  @override
  String get losStatusChecking => 'LOS: checking...';

  @override
  String get losStatusNoData => 'LOS: no data';

  @override
  String losStatusSummary(int clear, int total, int blocked, int unknown) {
    return 'LOS: $clear/$total clear, $blocked blocked, $unknown unknown';
  }

  @override
  String get losErrorElevationUnavailable =>
      'Elevation data unavailable for one or more samples.';

  @override
  String get losErrorInvalidInput =>
      'Invalid points/elevation data for LOS calculation.';

  @override
  String get losRenameCustomPoint => 'Rename custom point';

  @override
  String get losPointName => 'Point name';

  @override
  String get losShowPanelTooltip => 'Show LOS panel';

  @override
  String get losHidePanelTooltip => 'Hide LOS panel';

  @override
  String get losElevationAttribution =>
      'Elevation data: Open-Meteo (CC BY 4.0)';

  @override
  String get losLegendRadioHorizon => 'Radio horizon';

  @override
  String get losLegendLosBeam => 'LOS beam';

  @override
  String get losLegendTerrain => 'Terrain';

  @override
  String get losBlockedSpotsTitle => 'Blocked spots';

  @override
  String get losBlockedSpotsHint =>
      'Tap a blocked spot to highlight it on the map.';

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
  String get losSelectedObstructionTitle => 'Selected obstruction';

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
  String get losFrequencyLabel => 'Frequency';

  @override
  String get losFrequencyInfoTooltip => 'View calculation details';

  @override
  String get losFrequencyDialogTitle => 'Radio horizon calculation';

  @override
  String losFrequencyDialogDescription(
    double baselineK,
    double baselineFreq,
    double frequencyMHz,
    double kFactor,
  ) {
    return 'Starting from k=$baselineK at $baselineFreq MHz, the calculation adjusts the k-factor for the current $frequencyMHz MHz band, which defines the curved radio horizon cap.';
  }

  @override
  String get contacts_pathTrace => 'Path Trace';

  @override
  String get contacts_ping => 'Ping';

  @override
  String get contacts_repeaterPathTrace => 'Path trace to repeater';

  @override
  String get contacts_repeaterPing => 'Ping repeater';

  @override
  String contacts_repeaterPathTraceVia(String prefix) {
    return 'Path trace via $prefix';
  }

  @override
  String get contacts_roomPathTrace => 'Path trace to room server';

  @override
  String get contacts_roomPing => 'Ping room server';

  @override
  String get contacts_chatTraceRoute => 'Path trace route';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Trace route to $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Clipboard is empty.';

  @override
  String get contacts_invalidAdvertFormat => 'Invalid contact data';

  @override
  String get contacts_contactImported => 'Contact has been imported.';

  @override
  String get contacts_contactImportFailed => 'Failed to import contact.';

  @override
  String get contacts_zeroHopAdvert => 'Zero Hop Advert';

  @override
  String get contacts_floodAdvert => 'Flood Advert';

  @override
  String get contacts_copyAdvertToClipboard => 'Copy Advert to Clipboard';

  @override
  String get contacts_addContactFromClipboard => 'Add Contact from Clipboard';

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
  String get contacts_ShareContact => 'Copy contact to Clipboard';

  @override
  String get contacts_ShareContactZeroHop => 'Share contact by advert';

  @override
  String get contacts_zeroHopContactAdvertSent => 'Sent contact by advert.';

  @override
  String get contacts_zeroHopContactAdvertFailed => 'Failed to send contact.';

  @override
  String get contacts_contactAdvertCopied => 'Advert copied to Clipboard.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Copying advert to Clipboard failed.';

  @override
  String get notification_activityTitle => 'MeshCore Activity';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'messages',
      one: 'message',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'channel messages',
      one: 'channel message',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'new nodes',
      one: 'new node',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'New $contactType discovered';
  }

  @override
  String get notification_receivedNewMessage => 'Received new message';

  @override
  String get settings_gpxExportRepeaters =>
      'Export repeaters / room server to GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exports repeaters / roomserver with a location to GPX file.';

  @override
  String get settings_gpxExportContacts => 'Export companions to GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Exports companions with a location to GPX file.';

  @override
  String get settings_gpxExportAll => 'Export all contacts to GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Exports all contacts with a location to GPX file.';

  @override
  String get settings_gpxExportSuccess => 'Successfully exported GPX file.';

  @override
  String get settings_gpxExportNoContacts => 'No contacts to export.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Not supported on your device/OS';

  @override
  String get settings_gpxExportError => 'There was an error when exporting.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Repeater & room server locations';

  @override
  String get settings_gpxExportChat => 'Companion locations';

  @override
  String get settings_gpxExportAllContacts => 'All contacts locations';

  @override
  String get settings_gpxExportShareText =>
      'Map data exported from meshcore-open';

  @override
  String get settings_gpxExportShareSubject =>
      'meshcore-open GPX map data export';

  @override
  String get snrIndicator_nearByRepeaters => 'Nearby Repeaters';

  @override
  String get snrIndicator_noNeighbors =>
      'No neighbors heard currently. Messages still broadcast and route.';

  @override
  String get snrIndicator_lastSeen => 'Last seen';

  @override
  String get contactsSettings_title => 'Contacts settings';

  @override
  String get contactsSettings_autoAddTitle => 'Automatic Discovery';

  @override
  String get contactsSettings_otherTitle => 'Other contact related settings';

  @override
  String get contactsSettings_autoAddUsersTitle => 'Auto-add users';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Allow the companion to automatically add discovered users.';

  @override
  String get contactsSettings_autoAddRepeatersTitle => 'Auto-add repeaters';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Allow the companion to automatically add discovered repeaters.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Auto-add room servers';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Allow the companion to automatically add discovered room servers.';

  @override
  String get contactsSettings_autoAddSensorsTitle => 'Auto-add sensors';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Allow the companion to automatically add discovered sensors.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Overwrite Oldest';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'When the contact list is full, the oldest non-favorited contact will be replaced.';

  @override
  String get discoveredContacts_Title => 'Discovered Contacts';

  @override
  String get discoveredContacts_noMatching => 'No matching contacts';

  @override
  String get discoveredContacts_searchHint => 'Search discovered contacts';

  @override
  String get discoveredContacts_contactAdded => 'Contact added';

  @override
  String get discoveredContacts_addContact => 'Add Contact';

  @override
  String get discoveredContacts_copyContact => 'Copy Contact to clipboard';

  @override
  String get discoveredContacts_deleteContact => 'Delete Discovered Contact';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Delete All Discovered Contacts';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Are you sure you want to delete all discovered contacts?';

  @override
  String get chat_sendCooldown => 'Please wait a moment before sending again.';

  @override
  String get appSettings_jumpToOldestUnread => 'Jump to oldest unread';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'When opening a chat with unread messages, scroll to the first unread instead of the latest.';

  @override
  String get appSettings_languageHu => 'Hungarian';

  @override
  String get appSettings_languageJa => 'Japanese';

  @override
  String get appSettings_languageKo => 'Korean';

  @override
  String get radioStats_tooltip => 'Radio & mesh stats';

  @override
  String get radioStats_screenTitle => 'Radio stats';

  @override
  String get radioStats_notConnected =>
      'Connect to a device to view radio statistics.';

  @override
  String get radioStats_firmwareTooOld =>
      'Radio statistics require companion firmware v8 or newer.';

  @override
  String get radioStats_waiting => 'Waiting for data…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Noise floor: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Last RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Last SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'TX airtime (total): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'RX airtime (total): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Noise floor (dBm) over recent samples.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Noise floor: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Fetching radio stats…';

  @override
  String get radioStats_settingsTile => 'Radio stats';

  @override
  String get radioStats_settingsSubtitle =>
      'Noise floor, RSSI, SNR, and airtime';

  @override
  String get translation_title => 'Translation';

  @override
  String get translation_enableTitle => 'Enable translation';

  @override
  String get translation_enableSubtitle =>
      'Translate incoming messages and allow pre-send translation.';

  @override
  String get translation_composerTitle => 'Translate before sending';

  @override
  String get translation_composerSubtitle =>
      'Controls the default state of the composer translation icon.';

  @override
  String get translation_autoIncomingTitle =>
      'Auto-translate incoming messages';

  @override
  String get translation_autoIncomingSubtitle =>
      'Translates Messages for notification and for chat or channel automatically.';

  @override
  String get translation_translateMessage => 'Translate message';

  @override
  String get translation_targetLanguage => 'Target language';

  @override
  String get translation_useAppLanguage => 'Use app language';

  @override
  String get translation_downloadedModelLabel => 'Downloaded model';

  @override
  String get translation_presetModelLabel => 'Preset Hugging Face model';

  @override
  String get translation_manualUrlLabel => 'Manual model URL';

  @override
  String get translation_downloadModel => 'Download model';

  @override
  String get translation_downloading => 'Downloading...';

  @override
  String get translation_working => 'Working...';

  @override
  String get translation_stop => 'Stop';

  @override
  String get translation_mergingChunks =>
      'Merging downloaded chunks into final file...';

  @override
  String get translation_downloadedModels => 'Downloaded models';

  @override
  String get translation_deleteModel => 'Delete model';

  @override
  String get translation_modelDownloaded => 'Translation model downloaded.';

  @override
  String get translation_downloadStopped => 'Download stopped.';

  @override
  String translation_downloadFailed(String error) {
    return 'Download failed: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Enter a model URL first.';

  @override
  String get scanner_linuxPairingShowPin => 'Show PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Hide PIN';

  @override
  String get scanner_linuxPairingPinTitle => 'Bluetooth Pairing PIN';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Enter PIN for $deviceName (leave blank if none).';
  }

  @override
  String get translation_messageTranslation => 'Message translation';

  @override
  String get translation_translateBeforeSending => 'Translate before sending';

  @override
  String get translation_composerEnabledHint =>
      'Messages will be translated before send.';

  @override
  String get translation_composerDisabledHint =>
      'Send messages in the original typed language.';

  @override
  String translation_translateTo(String language) {
    return 'Translate to $language';
  }

  @override
  String get translation_translationOptions => 'Translation options';

  @override
  String get translation_systemLanguage => 'System language';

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
