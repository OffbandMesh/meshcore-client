import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bg.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sl.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bg'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hu'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('sk'),
    Locale('sl'),
    Locale('sv'),
    Locale('uk'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Offband MeshCore'**
  String get appTitle;

  /// No description provided for @nav_contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get nav_contacts;

  /// No description provided for @nav_channels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get nav_channels;

  /// No description provided for @nav_map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get nav_map;

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get common_ok;

  /// No description provided for @common_connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get common_connect;

  /// No description provided for @common_unknownDevice.
  ///
  /// In en, this message translates to:
  /// **'Unknown Device'**
  String get common_unknownDevice;

  /// No description provided for @common_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_save;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @common_deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete All'**
  String get common_deleteAll;

  /// No description provided for @common_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_close;

  /// No description provided for @common_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get common_done;

  /// No description provided for @common_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get common_edit;

  /// No description provided for @common_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get common_add;

  /// No description provided for @common_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get common_settings;

  /// No description provided for @common_disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get common_disconnect;

  /// No description provided for @common_connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get common_connected;

  /// No description provided for @common_disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get common_disconnected;

  /// No description provided for @common_create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get common_create;

  /// No description provided for @common_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get common_continue;

  /// No description provided for @common_share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get common_share;

  /// No description provided for @common_copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get common_copy;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// No description provided for @common_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get common_stop;

  /// No description provided for @common_hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get common_hide;

  /// No description provided for @common_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get common_remove;

  /// No description provided for @common_enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get common_enable;

  /// No description provided for @common_disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get common_disable;

  /// No description provided for @common_reboot.
  ///
  /// In en, this message translates to:
  /// **'Reboot'**
  String get common_reboot;

  /// No description provided for @common_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get common_loading;

  /// No description provided for @common_notAvailable.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get common_notAvailable;

  /// No description provided for @common_voltageValue.
  ///
  /// In en, this message translates to:
  /// **'{volts} V'**
  String common_voltageValue(String volts);

  /// No description provided for @common_percentValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String common_percentValue(int percent);

  /// No description provided for @common_autoRefresh.
  ///
  /// In en, this message translates to:
  /// **'Autorefresh'**
  String get common_autoRefresh;

  /// No description provided for @common_interval.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get common_interval;

  /// No description provided for @scanner_title.
  ///
  /// In en, this message translates to:
  /// **'Offband MeshCore'**
  String get scanner_title;

  /// No description provided for @connectionChoiceUsbLabel.
  ///
  /// In en, this message translates to:
  /// **'USB'**
  String get connectionChoiceUsbLabel;

  /// No description provided for @connectionChoiceBluetoothLabel.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get connectionChoiceBluetoothLabel;

  /// No description provided for @connectionChoiceTcpLabel.
  ///
  /// In en, this message translates to:
  /// **'TCP'**
  String get connectionChoiceTcpLabel;

  /// No description provided for @tcpScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect over TCP'**
  String get tcpScreenTitle;

  /// No description provided for @tcpHostLabel.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get tcpHostLabel;

  /// No description provided for @tcpHostHint.
  ///
  /// In en, this message translates to:
  /// **'192.168.40.10 / example.com'**
  String get tcpHostHint;

  /// No description provided for @tcpPortLabel.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get tcpPortLabel;

  /// No description provided for @tcpPortHint.
  ///
  /// In en, this message translates to:
  /// **'5000'**
  String get tcpPortHint;

  /// No description provided for @tcpStatus_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Enter endpoint and connect'**
  String get tcpStatus_notConnected;

  /// No description provided for @tcpStatus_connectingTo.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {endpoint}...'**
  String tcpStatus_connectingTo(String endpoint);

  /// No description provided for @tcpErrorHostRequired.
  ///
  /// In en, this message translates to:
  /// **'Host is required.'**
  String get tcpErrorHostRequired;

  /// No description provided for @tcpErrorPortInvalid.
  ///
  /// In en, this message translates to:
  /// **'Port must be between 1 and 65535.'**
  String get tcpErrorPortInvalid;

  /// No description provided for @tcpErrorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'TCP transport is not supported on this platform.'**
  String get tcpErrorUnsupported;

  /// No description provided for @tcpErrorTimedOut.
  ///
  /// In en, this message translates to:
  /// **'TCP connection timed out.'**
  String get tcpErrorTimedOut;

  /// No description provided for @tcpConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'TCP connection failed: {error}'**
  String tcpConnectionFailed(String error);

  /// No description provided for @usbScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect over USB'**
  String get usbScreenTitle;

  /// No description provided for @usbScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a detected serial device and connect directly to your MeshCore node.'**
  String get usbScreenSubtitle;

  /// No description provided for @usbScreenStatus.
  ///
  /// In en, this message translates to:
  /// **'Select a USB device'**
  String get usbScreenStatus;

  /// No description provided for @usbScreenNote.
  ///
  /// In en, this message translates to:
  /// **'USB serial is active on supported Android devices and desktop platforms.'**
  String get usbScreenNote;

  /// No description provided for @usbScreenEmptyState.
  ///
  /// In en, this message translates to:
  /// **'No USB devices found. Plug one in and refresh.'**
  String get usbScreenEmptyState;

  /// No description provided for @usbErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'USB permission was denied.'**
  String get usbErrorPermissionDenied;

  /// No description provided for @usbErrorDeviceMissing.
  ///
  /// In en, this message translates to:
  /// **'The selected USB device is no longer available.'**
  String get usbErrorDeviceMissing;

  /// No description provided for @usbErrorInvalidPort.
  ///
  /// In en, this message translates to:
  /// **'Select a valid USB device.'**
  String get usbErrorInvalidPort;

  /// No description provided for @usbErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'Another USB connection request is already in progress.'**
  String get usbErrorBusy;

  /// No description provided for @usbErrorNotConnected.
  ///
  /// In en, this message translates to:
  /// **'No USB device is connected.'**
  String get usbErrorNotConnected;

  /// No description provided for @usbErrorOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to open the selected USB device.'**
  String get usbErrorOpenFailed;

  /// No description provided for @usbErrorConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to connect to the selected USB device.'**
  String get usbErrorConnectFailed;

  /// No description provided for @usbErrorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'USB serial is not supported on this platform.'**
  String get usbErrorUnsupported;

  /// No description provided for @usbErrorAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'A USB connection is already active.'**
  String get usbErrorAlreadyActive;

  /// No description provided for @usbErrorNoDeviceSelected.
  ///
  /// In en, this message translates to:
  /// **'No USB device was selected.'**
  String get usbErrorNoDeviceSelected;

  /// No description provided for @usbErrorPortClosed.
  ///
  /// In en, this message translates to:
  /// **'The USB connection is not open.'**
  String get usbErrorPortClosed;

  /// No description provided for @usbErrorConnectTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Make sure the device has USB Companion firmware.'**
  String get usbErrorConnectTimedOut;

  /// No description provided for @usbFallbackDeviceName.
  ///
  /// In en, this message translates to:
  /// **'Web Serial Device'**
  String get usbFallbackDeviceName;

  /// No description provided for @usbStatus_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Select a USB device'**
  String get usbStatus_notConnected;

  /// No description provided for @usbStatus_connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to USB device...'**
  String get usbStatus_connecting;

  /// No description provided for @usbStatus_searching.
  ///
  /// In en, this message translates to:
  /// **'Searching for USB devices...'**
  String get usbStatus_searching;

  /// No description provided for @usbConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'USB connection failed: {error}'**
  String usbConnectionFailed(String error);

  /// No description provided for @scanner_scanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning for devices...'**
  String get scanner_scanning;

  /// No description provided for @scanner_connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get scanner_connecting;

  /// No description provided for @scanner_disconnecting.
  ///
  /// In en, this message translates to:
  /// **'Disconnecting...'**
  String get scanner_disconnecting;

  /// No description provided for @scanner_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get scanner_notConnected;

  /// No description provided for @scanner_reconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting to {deviceName} (attempt {attempt} of {maxAttempts})'**
  String scanner_reconnecting(String deviceName, int attempt, int maxAttempts);

  /// No description provided for @scanner_reconnectGaveUp.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach {deviceName}'**
  String scanner_reconnectGaveUp(String deviceName);

  /// No description provided for @usbPort_lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen: {name}'**
  String usbPort_lastSeen(String name);

  /// No description provided for @usbPort_rename.
  ///
  /// In en, this message translates to:
  /// **'Name {port}'**
  String usbPort_rename(String port);

  /// No description provided for @usbPort_nameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, RAK4630 on my desk'**
  String get usbPort_nameHint;

  /// No description provided for @tcpHistory_title.
  ///
  /// In en, this message translates to:
  /// **'Recent addresses'**
  String get tcpHistory_title;

  /// No description provided for @tcpHistory_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove {address}'**
  String tcpHistory_remove(String address);

  /// No description provided for @lastRadio_title.
  ///
  /// In en, this message translates to:
  /// **'Last connected radio'**
  String get lastRadio_title;

  /// No description provided for @lastRadio_reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get lastRadio_reconnect;

  /// No description provided for @lastRadio_forget.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get lastRadio_forget;

  /// No description provided for @lastRadio_autoReconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect automatically when the app opens'**
  String get lastRadio_autoReconnect;

  /// No description provided for @lastRadio_portMissing.
  ///
  /// In en, this message translates to:
  /// **'{port} isn\'t plugged in'**
  String lastRadio_portMissing(String port);

  /// No description provided for @lastRadio_portMissingOnOpen.
  ///
  /// In en, this message translates to:
  /// **'{port} isn\'t plugged in. Choose a port.'**
  String lastRadio_portMissingOnOpen(String port);

  /// No description provided for @connectBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy with another connection. Try again in a moment.'**
  String get connectBusy;

  /// No description provided for @scanner_connectedTo.
  ///
  /// In en, this message translates to:
  /// **'Connected to {deviceName}'**
  String scanner_connectedTo(String deviceName);

  /// No description provided for @scanner_searchingDevices.
  ///
  /// In en, this message translates to:
  /// **'Searching for MeshCore devices...'**
  String get scanner_searchingDevices;

  /// No description provided for @scanner_tapToScan.
  ///
  /// In en, this message translates to:
  /// **'Tap Scan to find MeshCore devices'**
  String get scanner_tapToScan;

  /// Leading badge on a scanner tile for a device the OS has a BLE connection to but that is not advertising, shown instead of a signal strength bar (#570).
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get scanner_connectedBadge;

  /// Collapsed group header for OS-connected BLE devices that do not look like radios (#570).
  ///
  /// In en, this message translates to:
  /// **'Connected to this phone ({count})'**
  String scanner_connectedToPhone(int count);

  /// Sub-label under the connected-to-phone group explaining why these appear (#570).
  ///
  /// In en, this message translates to:
  /// **'Devices already connected to this phone. Tap one only if it is a MeshCore radio.'**
  String get scanner_connectedToPhoneHint;

  /// No description provided for @scanner_connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed: {error}'**
  String scanner_connectionFailed(String error);

  /// No description provided for @scanner_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get scanner_stop;

  /// No description provided for @scanner_scan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scanner_scan;

  /// No description provided for @scanner_bluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off'**
  String get scanner_bluetoothOff;

  /// No description provided for @scanner_bluetoothOffMessage.
  ///
  /// In en, this message translates to:
  /// **'Please turn on Bluetooth to scan for devices'**
  String get scanner_bluetoothOffMessage;

  /// Shown when a Bluetooth scan is refused because system Location is off (Android 11 and below) (#1033).
  ///
  /// In en, this message translates to:
  /// **'Location is off, so Android won\'t let the app scan for Bluetooth radios. Turn on Location in your phone\'s quick settings, then tap Scan again.'**
  String get scanner_scanFailedLocationOff;

  /// Shown for any other failure to start a Bluetooth scan; the raw error goes to the log only (#1033).
  ///
  /// In en, this message translates to:
  /// **'Could not start the Bluetooth scan. Tap Scan to try again. If it keeps failing, turn Bluetooth off and on.'**
  String get scanner_scanFailedGeneric;

  /// Human-readable text for an Android GATT 133 connect failure after the bounded retry also failed (#698).
  ///
  /// In en, this message translates to:
  /// **'The radio refused the connection (a common transient Bluetooth error). It was already retried; wait a few seconds and try again.'**
  String get scanner_connectFailedTransient;

  /// Human-readable text for a connect timeout (#698).
  ///
  /// In en, this message translates to:
  /// **'The connection timed out. Check that the radio is powered, in range, and not already connected to another device.'**
  String get scanner_connectFailedTimeout;

  /// Human-readable fallback for any other connect failure; the raw exception goes to the log only (#522/#698).
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the radio. Details are in the App Debug Log.'**
  String get scanner_connectFailedGeneric;

  /// Persistent banner title when a BLE disconnect was never confirmed by the OS, so the radio may stay latched and stop advertising (#697).
  ///
  /// In en, this message translates to:
  /// **'Radio may still be held by this device'**
  String get scanner_bleReleaseWarning;

  /// Persistent banner body naming the recovery for an unconfirmed BLE release (#697).
  ///
  /// In en, this message translates to:
  /// **'The disconnect was not confirmed. If the radio does not reappear, toggle Bluetooth off and on, or force-stop the app.'**
  String get scanner_bleReleaseWarningMessage;

  /// No description provided for @scanner_chromeRequired.
  ///
  /// In en, this message translates to:
  /// **'Chrome Browser Required'**
  String get scanner_chromeRequired;

  /// No description provided for @scanner_chromeRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This web application requires Google Chrome or a Chromium-based browser for Bluetooth support.'**
  String get scanner_chromeRequiredMessage;

  /// No description provided for @scanner_enableBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Enable Bluetooth'**
  String get scanner_enableBluetooth;

  /// No description provided for @device_quickSwitch.
  ///
  /// In en, this message translates to:
  /// **'Quick switch'**
  String get device_quickSwitch;

  /// No description provided for @device_meshcore.
  ///
  /// In en, this message translates to:
  /// **'MeshCore'**
  String get device_meshcore;

  /// No description provided for @deviceCli_title.
  ///
  /// In en, this message translates to:
  /// **'Device CLI'**
  String get deviceCli_title;

  /// Title of the CLI console when it targets a remote companion contact (#999); the contact's name is the subtitle.
  ///
  /// In en, this message translates to:
  /// **'Remote CLI'**
  String get deviceCli_remoteTitle;

  /// No description provided for @deviceCli_entrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Run commands on the connected radio'**
  String get deviceCli_entrySubtitle;

  /// Console row when a `set name` command is blocked client-side; {chars} is the offending characters, space-separated.
  ///
  /// In en, this message translates to:
  /// **'Not sent - name can\'t contain: {chars}'**
  String deviceCli_nameRejected(String chars);

  /// No description provided for @deviceCli_commandHint.
  ///
  /// In en, this message translates to:
  /// **'command...'**
  String get deviceCli_commandHint;

  /// No description provided for @deviceCli_emptyHint.
  ///
  /// In en, this message translates to:
  /// **'Commands run on the connected device'**
  String get deviceCli_emptyHint;

  /// No description provided for @deviceCli_noReply.
  ///
  /// In en, this message translates to:
  /// **'{command}: no reply in {seconds} s'**
  String deviceCli_noReply(String command, String seconds);

  /// Console row when a remote-CLI command to a companion times out (#891). A companion that has not granted remote CLI simply never replies, so this explains the silence and that the command was sent once, not retried.
  ///
  /// In en, this message translates to:
  /// **'{command}: no reply in {seconds} s. This radio may not allow remote CLI from you, or is unreachable. Not retried.'**
  String deviceCli_remoteNoReply(String command, String seconds);

  /// Console row when the connected radio refuses to send a remote-CLI command because its firmware predates TXT_TYPE_CLI_COMMAND (#999). Nothing was transmitted.
  ///
  /// In en, this message translates to:
  /// **'{command}: not sent. Your radio\'s firmware doesn\'t support remote CLI.'**
  String deviceCli_remoteUnsupported(String command);

  /// Console row when the client refuses to send a local CLI command because the connected radio does not support the device CLI (#1158). Nothing was transmitted.
  ///
  /// In en, this message translates to:
  /// **'{command}: not sent. Your radio\'s firmware doesn\'t support the device CLI.'**
  String deviceCli_localUnsupported(String command);

  /// No description provided for @deviceCli_sendFailed.
  ///
  /// In en, this message translates to:
  /// **'Send failed: {error}'**
  String deviceCli_sendFailed(String error);

  /// No description provided for @deviceCli_truncatedByDevice.
  ///
  /// In en, this message translates to:
  /// **'reply truncated by the device'**
  String get deviceCli_truncatedByDevice;

  /// No description provided for @deviceCli_secretLongPressToCopy.
  ///
  /// In en, this message translates to:
  /// **'secret, long-press to copy'**
  String get deviceCli_secretLongPressToCopy;

  /// No description provided for @deviceCli_secretCopied.
  ///
  /// In en, this message translates to:
  /// **'Secret copied to clipboard'**
  String get deviceCli_secretCopied;

  /// No description provided for @deviceCli_latencyMs.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms'**
  String deviceCli_latencyMs(int ms);

  /// No description provided for @settings_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// No description provided for @settings_deviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Device Info'**
  String get settings_deviceInfo;

  /// No description provided for @settings_appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get settings_appSettings;

  /// No description provided for @settings_appSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance, translation, and map preferences'**
  String get settings_appSettingsSubtitle;

  /// Settings category title for notification and message-handling preferences
  ///
  /// In en, this message translates to:
  /// **'Message Settings'**
  String get settings_messageSettings;

  /// Settings category subtitle for the message settings pane
  ///
  /// In en, this message translates to:
  /// **'Notifications and message handling'**
  String get settings_messageSettingsSubtitle;

  /// No description provided for @settings_nodeSettings.
  ///
  /// In en, this message translates to:
  /// **'Node Settings'**
  String get settings_nodeSettings;

  /// No description provided for @settings_nodeName.
  ///
  /// In en, this message translates to:
  /// **'Node Name'**
  String get settings_nodeName;

  /// No description provided for @settings_nodeNameNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settings_nodeNameNotSet;

  /// No description provided for @settings_nodeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter node name'**
  String get settings_nodeNameHint;

  /// No description provided for @settings_nodeNameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated'**
  String get settings_nodeNameUpdated;

  /// Shown when a device name contains characters the firmware rejects; {chars} is the offending characters, space-separated.
  ///
  /// In en, this message translates to:
  /// **'Name can\'t contain: {chars}'**
  String settings_nodeNameInvalidChars(String chars);

  /// No description provided for @settings_syncQueuedMessages.
  ///
  /// In en, this message translates to:
  /// **'Sync queued messages now'**
  String get settings_syncQueuedMessages;

  /// No description provided for @settings_syncQueuedMessagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Force-pull messages the radio is holding, diagnostic for #51 (radio reports a count but the app shows none). Logs the flow for diagnostics.'**
  String get settings_syncQueuedMessagesSubtitle;

  /// No description provided for @settings_syncQueuedMessagesRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested queued-message drain (force)'**
  String get settings_syncQueuedMessagesRequested;

  /// No description provided for @settings_radioSettings.
  ///
  /// In en, this message translates to:
  /// **'Radio Settings'**
  String get settings_radioSettings;

  /// No description provided for @settings_radioSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Frequency, power, spreading factor'**
  String get settings_radioSettingsSubtitle;

  /// No description provided for @settings_radioSettingsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Radio settings updated'**
  String get settings_radioSettingsUpdated;

  /// No description provided for @settings_location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settings_location;

  /// No description provided for @settings_locationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'GPS coordinates'**
  String get settings_locationSubtitle;

  /// No description provided for @settings_locationUpdated.
  ///
  /// In en, this message translates to:
  /// **'Location and GPS settings updated'**
  String get settings_locationUpdated;

  /// No description provided for @settings_locationBothRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter both latitude and longitude.'**
  String get settings_locationBothRequired;

  /// No description provided for @settings_locationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid latitude or longitude.'**
  String get settings_locationInvalid;

  /// No description provided for @settings_locationGPSEnable.
  ///
  /// In en, this message translates to:
  /// **'GPS Enable'**
  String get settings_locationGPSEnable;

  /// No description provided for @settings_locationGPSEnableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enables GPS to automatically update location.'**
  String get settings_locationGPSEnableSubtitle;

  /// No description provided for @settings_locationIntervalSec.
  ///
  /// In en, this message translates to:
  /// **'Interval for GPS (Seconds)'**
  String get settings_locationIntervalSec;

  /// No description provided for @settings_gpsStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'GPS status'**
  String get settings_gpsStatusTitle;

  /// No description provided for @settings_gpsStatusRefresh.
  ///
  /// In en, this message translates to:
  /// **'Query GPS'**
  String get settings_gpsStatusRefresh;

  /// No description provided for @settings_gpsStatusLiveFix.
  ///
  /// In en, this message translates to:
  /// **'Live GPS fix'**
  String get settings_gpsStatusLiveFix;

  /// No description provided for @settings_gpsStatusNoFix.
  ///
  /// In en, this message translates to:
  /// **'No fix: using stored/last position'**
  String get settings_gpsStatusNoFix;

  /// No description provided for @settings_gpsStatusCoords.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get settings_gpsStatusCoords;

  /// No description provided for @settings_gpsStatusSats.
  ///
  /// In en, this message translates to:
  /// **'Satellites'**
  String get settings_gpsStatusSats;

  /// No description provided for @settings_gpsStatusAltitude.
  ///
  /// In en, this message translates to:
  /// **'Altitude'**
  String get settings_gpsStatusAltitude;

  /// No description provided for @settings_gpsStatusTime.
  ///
  /// In en, this message translates to:
  /// **'Fix time'**
  String get settings_gpsStatusTime;

  /// No description provided for @settings_gpsStatusTapRefresh.
  ///
  /// In en, this message translates to:
  /// **'Tap Query GPS to read the current GPS state'**
  String get settings_gpsStatusTapRefresh;

  /// No description provided for @settings_gpsStatusNoResponse.
  ///
  /// In en, this message translates to:
  /// **'No response: device may need the GPS-query firmware build'**
  String get settings_gpsStatusNoResponse;

  /// No description provided for @settings_locationIntervalInvalid.
  ///
  /// In en, this message translates to:
  /// **'Interval must be at least 60 seconds, and less than 86400 seconds.'**
  String get settings_locationIntervalInvalid;

  /// No description provided for @settings_latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get settings_latitude;

  /// No description provided for @settings_longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get settings_longitude;

  /// No description provided for @settings_locationCategorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'GPS, coordinates, and reporting'**
  String get settings_locationCategorySubtitle;

  /// No description provided for @settings_locationCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get settings_locationCoordinates;

  /// No description provided for @settings_locationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settings_locationNotSet;

  /// No description provided for @settings_locationReportInterval.
  ///
  /// In en, this message translates to:
  /// **'Position reporting interval'**
  String get settings_locationReportInterval;

  /// No description provided for @settings_locationEveryMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Every minute} other{Every {minutes} minutes}}'**
  String settings_locationEveryMinutes(int minutes);

  /// No description provided for @settings_locationEverySeconds.
  ///
  /// In en, this message translates to:
  /// **'Every {seconds} seconds'**
  String settings_locationEverySeconds(int seconds);

  /// No description provided for @settings_gpsModeLabel.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get settings_gpsModeLabel;

  /// No description provided for @settings_gpsModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settings_gpsModeOff;

  /// No description provided for @settings_gpsModeOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settings_gpsModeOn;

  /// No description provided for @settings_gpsModePowerSave.
  ///
  /// In en, this message translates to:
  /// **'Power save'**
  String get settings_gpsModePowerSave;

  /// No description provided for @settings_gpsActivityOff.
  ///
  /// In en, this message translates to:
  /// **'GPS is off'**
  String get settings_gpsActivityOff;

  /// No description provided for @settings_gpsActivityOn.
  ///
  /// In en, this message translates to:
  /// **'GPS is on'**
  String get settings_gpsActivityOn;

  /// No description provided for @settings_gpsActivitySearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for a fix'**
  String get settings_gpsActivitySearching;

  /// No description provided for @settings_gpsActivitySleeping.
  ///
  /// In en, this message translates to:
  /// **'Sleeping between fixes'**
  String get settings_gpsActivitySleeping;

  /// No description provided for @settings_gpsActivityBackedOff.
  ///
  /// In en, this message translates to:
  /// **'Backed off'**
  String get settings_gpsActivityBackedOff;

  /// No description provided for @settings_gpsOffDetail.
  ///
  /// In en, this message translates to:
  /// **'Showing the last stored position'**
  String get settings_gpsOffDetail;

  /// No description provided for @settings_gpsNextTryMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Next try in 1 min} other{Next try in {minutes} min}}'**
  String settings_gpsNextTryMinutes(int minutes);

  /// No description provided for @settings_gpsNextTrySeconds.
  ///
  /// In en, this message translates to:
  /// **'Next try in {seconds} s'**
  String settings_gpsNextTrySeconds(int seconds);

  /// No description provided for @settings_gpsLastFixMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =0{Last fix just now} =1{Last fix 1 min ago} other{Last fix {minutes} min ago}}'**
  String settings_gpsLastFixMinutes(int minutes);

  /// No description provided for @settings_gpsSatellites.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 satellite} other{{count} satellites}}'**
  String settings_gpsSatellites(int count);

  /// No description provided for @settings_gpsQuery.
  ///
  /// In en, this message translates to:
  /// **'Query'**
  String get settings_gpsQuery;

  /// No description provided for @settings_gpsReading.
  ///
  /// In en, this message translates to:
  /// **'Reading GPS settings…'**
  String get settings_gpsReading;

  /// No description provided for @settings_gpsSleepTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep between fix attempts'**
  String get settings_gpsSleepTitle;

  /// No description provided for @settings_gpsSleepDefault.
  ///
  /// In en, this message translates to:
  /// **'Firmware default, minimum 5 minutes'**
  String get settings_gpsSleepDefault;

  /// No description provided for @settings_gpsSleepFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Seconds between attempts'**
  String get settings_gpsSleepFieldLabel;

  /// No description provided for @settings_gpsSleepFieldHint.
  ///
  /// In en, this message translates to:
  /// **'0 for the firmware default. The radio raises anything under 300 to 300.'**
  String get settings_gpsSleepFieldHint;

  /// No description provided for @settings_gpsSleepInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of seconds, 0 or more.'**
  String get settings_gpsSleepInvalid;

  /// No description provided for @settings_buttonActions.
  ///
  /// In en, this message translates to:
  /// **'Button actions'**
  String get settings_buttonActions;

  /// No description provided for @settings_buttonActionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Assign what the button does'**
  String get settings_buttonActionsSubtitle;

  /// No description provided for @settings_badgeScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get settings_badgeScreen;

  /// No description provided for @settings_badgeScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Text size, screen off, time zone'**
  String get settings_badgeScreenSubtitle;

  /// No description provided for @settings_indicators.
  ///
  /// In en, this message translates to:
  /// **'Display and LED'**
  String get settings_indicators;

  /// No description provided for @settings_indicatorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display mode, rotation, status LED'**
  String get settings_indicatorsSubtitle;

  /// No description provided for @settings_badgeBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get settings_badgeBattery;

  /// No description provided for @settings_badgeBatterySubtitle.
  ///
  /// In en, this message translates to:
  /// **'100% at {mv} mV'**
  String settings_badgeBatterySubtitle(int mv);

  /// No description provided for @settings_badgeBatteryReading.
  ///
  /// In en, this message translates to:
  /// **'Reading from the radio'**
  String get settings_badgeBatteryReading;

  /// No description provided for @settings_buzzerTones.
  ///
  /// In en, this message translates to:
  /// **'Buzzer and tones'**
  String get settings_buzzerTones;

  /// No description provided for @settings_buzzerTonesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When this radio beeps'**
  String get settings_buzzerTonesSubtitle;

  /// No description provided for @settings_contactSettings.
  ///
  /// In en, this message translates to:
  /// **'Contact Settings'**
  String get settings_contactSettings;

  /// No description provided for @settings_contactSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Settings for how contacts are added.'**
  String get settings_contactSettingsSubtitle;

  /// No description provided for @settings_privacyMode.
  ///
  /// In en, this message translates to:
  /// **'Privacy Mode'**
  String get settings_privacyMode;

  /// No description provided for @settings_privacyModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide name/location in advertisements'**
  String get settings_privacyModeSubtitle;

  /// No description provided for @settings_privacyModeToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle privacy mode to hide your name and location in advertisements.'**
  String get settings_privacyModeToggle;

  /// No description provided for @settings_privacyModeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Privacy mode enabled'**
  String get settings_privacyModeEnabled;

  /// No description provided for @settings_privacyModeDisabled.
  ///
  /// In en, this message translates to:
  /// **'Privacy mode disabled'**
  String get settings_privacyModeDisabled;

  /// No description provided for @settings_privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Settings'**
  String get settings_privacy;

  /// No description provided for @settings_privacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Control what information is shared.'**
  String get settings_privacySubtitle;

  /// No description provided for @settings_privacySettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose what information your device shares with others.'**
  String get settings_privacySettingsDescription;

  /// No description provided for @settings_denyAll.
  ///
  /// In en, this message translates to:
  /// **'Deny all'**
  String get settings_denyAll;

  /// No description provided for @settings_allowByContact.
  ///
  /// In en, this message translates to:
  /// **'Allow by contact flags'**
  String get settings_allowByContact;

  /// No description provided for @settings_allowAll.
  ///
  /// In en, this message translates to:
  /// **'Allow all'**
  String get settings_allowAll;

  /// No description provided for @settings_telemetryBaseMode.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Base Mode'**
  String get settings_telemetryBaseMode;

  /// No description provided for @settings_telemetryLocationMode.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Location Mode'**
  String get settings_telemetryLocationMode;

  /// No description provided for @settings_telemetryEnvironmentMode.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Environment Mode'**
  String get settings_telemetryEnvironmentMode;

  /// No description provided for @settings_advertLocation.
  ///
  /// In en, this message translates to:
  /// **'Advert Location'**
  String get settings_advertLocation;

  /// No description provided for @settings_advertLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Include location in advert.'**
  String get settings_advertLocationSubtitle;

  /// No description provided for @settings_multiAck.
  ///
  /// In en, this message translates to:
  /// **'Multi-ACKs'**
  String get settings_multiAck;

  /// No description provided for @settings_telemetryModeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Telemetry mode updated'**
  String get settings_telemetryModeUpdated;

  /// No description provided for @settings_actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get settings_actions;

  /// No description provided for @settings_deleteAllPaths.
  ///
  /// In en, this message translates to:
  /// **'Delete All Paths'**
  String get settings_deleteAllPaths;

  /// No description provided for @settings_deleteAllPathsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all path data from contacts.'**
  String get settings_deleteAllPathsSubtitle;

  /// No description provided for @settings_sendAdvertisement.
  ///
  /// In en, this message translates to:
  /// **'Send Advertisement'**
  String get settings_sendAdvertisement;

  /// No description provided for @settings_sendAdvertisementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Broadcast presence now'**
  String get settings_sendAdvertisementSubtitle;

  /// No description provided for @settings_advertisementSent.
  ///
  /// In en, this message translates to:
  /// **'Advertisement sent'**
  String get settings_advertisementSent;

  /// No description provided for @settings_syncTime.
  ///
  /// In en, this message translates to:
  /// **'Sync Time'**
  String get settings_syncTime;

  /// No description provided for @settings_syncTimeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set device clock to phone time'**
  String get settings_syncTimeSubtitle;

  /// No description provided for @settings_timeSynchronized.
  ///
  /// In en, this message translates to:
  /// **'Time synchronized'**
  String get settings_timeSynchronized;

  /// No description provided for @settings_refreshContacts.
  ///
  /// In en, this message translates to:
  /// **'Refresh Contacts'**
  String get settings_refreshContacts;

  /// No description provided for @settings_refreshContactsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reload contact list from device'**
  String get settings_refreshContactsSubtitle;

  /// No description provided for @settings_rebootDevice.
  ///
  /// In en, this message translates to:
  /// **'Reboot Device'**
  String get settings_rebootDevice;

  /// No description provided for @settings_rebootDeviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restart the MeshCore device'**
  String get settings_rebootDeviceSubtitle;

  /// No description provided for @settings_rebootDeviceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reboot the device? You will be disconnected.'**
  String get settings_rebootDeviceConfirm;

  /// No description provided for @settings_factoryReset.
  ///
  /// In en, this message translates to:
  /// **'Factory Reset'**
  String get settings_factoryReset;

  /// No description provided for @settings_factoryResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Erase the radio and give it a new identity'**
  String get settings_factoryResetSubtitle;

  /// No description provided for @settings_factoryResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'This erases everything on the radio: its identity, contacts, channels and settings. It can\'t be undone.'**
  String get settings_factoryResetConfirm;

  /// No description provided for @settings_factoryResetDeleteAppData.
  ///
  /// In en, this message translates to:
  /// **'Also delete this radio\'s data stored in the app'**
  String get settings_factoryResetDeleteAppData;

  /// No description provided for @settings_factoryResetNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Factory reset not sent: no radio is connected.'**
  String get settings_factoryResetNotConnected;

  /// Settings action: deletes the connected radio's channel and direct message history stored in the app (#1163).
  ///
  /// In en, this message translates to:
  /// **'Delete message history'**
  String get settings_deleteMessageHistory;

  /// No description provided for @settings_deleteMessageHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start fresh: remove this radio\'s channel and direct messages from the app'**
  String get settings_deleteMessageHistorySubtitle;

  /// No description provided for @settings_deleteMessageHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'This deletes every channel message and direct message this app has stored for this radio. Contacts, channels and settings stay. It can\'t be undone.'**
  String get settings_deleteMessageHistoryConfirm;

  /// No description provided for @settings_deleteMessageHistoryDone.
  ///
  /// In en, this message translates to:
  /// **'Message history deleted for this radio.'**
  String get settings_deleteMessageHistoryDone;

  /// No description provided for @settings_deleteMessageHistoryNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Message history not deleted: no radio is connected.'**
  String get settings_deleteMessageHistoryNotConnected;

  /// No description provided for @settings_deleteMessageHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Some or all of this radio\'s message history could not be deleted. The app log has the details.'**
  String get settings_deleteMessageHistoryFailed;

  /// No description provided for @chat_clearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear message history?'**
  String get chat_clearHistoryTitle;

  /// No description provided for @chat_clearChannelHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete every message stored in {channel} for this radio? It can\'t be undone.'**
  String chat_clearChannelHistoryConfirm(String channel);

  /// No description provided for @chat_clearContactHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete every message stored with {name} for this radio? It can\'t be undone.'**
  String chat_clearContactHistoryConfirm(String name);

  /// No description provided for @factoryResetSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Factory reset sent'**
  String get factoryResetSentTitle;

  /// No description provided for @factoryResetSentBody.
  ///
  /// In en, this message translates to:
  /// **'The radio is erasing itself and will restart with a new identity.'**
  String get factoryResetSentBody;

  /// No description provided for @factoryResetSentBleBody.
  ///
  /// In en, this message translates to:
  /// **'The radio is erasing itself and will restart with a new identity. Its Bluetooth pairing is erased too: remove the old pairing for this radio in your phone or computer\'s Bluetooth settings, then reconnect.'**
  String get factoryResetSentBleBody;

  /// No description provided for @factoryResetDeleteFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Factory reset sent, app cleanup failed'**
  String get factoryResetDeleteFailedTitle;

  /// No description provided for @factoryResetDeleteFailedBody.
  ///
  /// In en, this message translates to:
  /// **'The reset was sent, but deleting this radio\'s data from the app failed.'**
  String get factoryResetDeleteFailedBody;

  /// No description provided for @settings_blePin.
  ///
  /// In en, this message translates to:
  /// **'BLE pairing PIN'**
  String get settings_blePin;

  /// No description provided for @settings_blePinDefault.
  ///
  /// In en, this message translates to:
  /// **'Firmware default'**
  String get settings_blePinDefault;

  /// No description provided for @settings_blePinHelp.
  ///
  /// In en, this message translates to:
  /// **'6 digits (100000-999999). New phones and PCs must enter it when pairing. Reset to default to return to the firmware\'s built-in behavior.'**
  String get settings_blePinHelp;

  /// No description provided for @settings_blePinInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 6-digit PIN between 100000 and 999999'**
  String get settings_blePinInvalid;

  /// No description provided for @settings_blePinSaved.
  ///
  /// In en, this message translates to:
  /// **'PIN set to {pin}. Already-paired devices may need to forget the radio and pair again.'**
  String settings_blePinSaved(String pin);

  /// No description provided for @settings_blePinResetDone.
  ///
  /// In en, this message translates to:
  /// **'PIN reset to the firmware default. Already-paired devices may need to forget the radio and pair again.'**
  String get settings_blePinResetDone;

  /// No description provided for @settings_blePinSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The PIN was not changed: sending to the radio failed ({error})'**
  String settings_blePinSendFailed(String error);

  /// No description provided for @settings_blePinResetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get settings_blePinResetAction;

  /// No description provided for @settings_debug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get settings_debug;

  /// No description provided for @settings_experimental.
  ///
  /// In en, this message translates to:
  /// **'Experimental'**
  String get settings_experimental;

  /// No description provided for @settings_experimentalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced and in-development features'**
  String get settings_experimentalSubtitle;

  /// No description provided for @settings_experimentalDescription.
  ///
  /// In en, this message translates to:
  /// **'These features are experimental and may change or be removed at any time. They default to off.'**
  String get settings_experimentalDescription;

  /// No description provided for @settings_coreScopeObserverCount.
  ///
  /// In en, this message translates to:
  /// **'CoreScope observer counts'**
  String get settings_coreScopeObserverCount;

  /// No description provided for @settings_coreScopeObserverCountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'On outgoing channel messages, show how many CoreScope observers heard the packet, alongside radio-heard repeats. Needs internet.'**
  String get settings_coreScopeObserverCountSubtitle;

  /// No description provided for @settings_coreScopeObserverCountUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Requires a firmware build with packet-hash support (v22+).'**
  String get settings_coreScopeObserverCountUnsupported;

  /// Name of a conference; the switch adds its channels to the radio (#1466). A proper name, keep as is.
  ///
  /// In en, this message translates to:
  /// **'Queen City Con'**
  String get settings_qccTitle;

  /// No description provided for @settings_qccSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds the conference channels this radio doesn\'t have. Turning it off keeps them.'**
  String get settings_qccSubtitle;

  /// Result after turning the conference switch on, when every channel was added.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Joined 1 channel} other{Joined {count} channels}}'**
  String settings_qccJoinedChannels(int count);

  /// First part of a combined result, e.g. 'Joined 3 · 2 already here'. The parts are joined with ' · '.
  ///
  /// In en, this message translates to:
  /// **'Joined {count}'**
  String settings_qccJoined(int count);

  /// Conference channels the radio already had.
  ///
  /// In en, this message translates to:
  /// **'{count} already here'**
  String settings_qccAlreadyHere(int count);

  /// Conference channels with no free channel slot on the radio. Shown as a warning.
  ///
  /// In en, this message translates to:
  /// **'{count} didn\'t fit'**
  String settings_qccDidntFit(int count);

  /// No description provided for @settings_qccAlreadyJoined.
  ///
  /// In en, this message translates to:
  /// **'Already joined'**
  String get settings_qccAlreadyJoined;

  /// Result after turning the conference switch off: nothing was removed, and channels are left one at a time from the Channels screen.
  ///
  /// In en, this message translates to:
  /// **'Channels kept · leave them from Channels'**
  String get settings_qccChannelsKept;

  /// No description provided for @settings_experimentalDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable experimental features'**
  String get settings_experimentalDisable;

  /// No description provided for @settings_experimentalDisableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turns off all experimental features and hides this section. Unlock again with 7 taps on the Build row.'**
  String get settings_experimentalDisableSubtitle;

  /// iOS version of the Disable row's subtitle. iOS has no 7-tap unlock; the section is shown from a switch in App Settings.
  ///
  /// In en, this message translates to:
  /// **'Turns off all experimental features and hides this section. Show it again in App Settings.'**
  String get settings_experimentalDisableSubtitleIos;

  /// iOS only: App Settings switch that shows the Experimental section in Settings.
  ///
  /// In en, this message translates to:
  /// **'Show Experimental settings'**
  String get appSettings_showExperimental;

  /// No description provided for @appSettings_showExperimentalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Features still being tested'**
  String get appSettings_showExperimentalSubtitle;

  /// No description provided for @settings_experimentalUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Experimental features unlocked'**
  String get settings_experimentalUnlocked;

  /// No description provided for @settings_experimentalAlreadyUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Experimental features are already unlocked'**
  String get settings_experimentalAlreadyUnlocked;

  /// No description provided for @settings_experimentalCountdown.
  ///
  /// In en, this message translates to:
  /// **'{count} more taps to unlock experimental features'**
  String settings_experimentalCountdown(int count);

  /// No description provided for @settings_companionDebugLog.
  ///
  /// In en, this message translates to:
  /// **'Companion Debug Log'**
  String get settings_companionDebugLog;

  /// No description provided for @settings_companionDebugLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'BLE/TCP/USB commands, responses, and raw data'**
  String get settings_companionDebugLogSubtitle;

  /// No description provided for @settings_appDebugLog.
  ///
  /// In en, this message translates to:
  /// **'App Debug Log'**
  String get settings_appDebugLog;

  /// No description provided for @settings_appDebugLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Application debug messages'**
  String get settings_appDebugLogSubtitle;

  /// No description provided for @settings_about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settings_about;

  /// No description provided for @settings_aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Offband MeshCore v{version}'**
  String settings_aboutVersion(String version);

  /// No description provided for @settings_aboutLegalese.
  ///
  /// In en, this message translates to:
  /// **'© 2026 Offband. Based on MeshCore Open by zjs81, MIT licensed.'**
  String get settings_aboutLegalese;

  /// No description provided for @settings_aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Offband MeshCore is an open-source client for MeshCore LoRa mesh networking devices.'**
  String get settings_aboutDescription;

  /// No description provided for @settings_aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'View licenses'**
  String get settings_aboutLicenses;

  /// No description provided for @settings_aboutWebsite.
  ///
  /// In en, this message translates to:
  /// **'Offband website'**
  String get settings_aboutWebsite;

  /// No description provided for @settings_aboutPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Google Play'**
  String get settings_aboutPlayStore;

  /// No description provided for @settings_aboutDonate.
  ///
  /// In en, this message translates to:
  /// **'Donate or sponsor'**
  String get settings_aboutDonate;

  /// No description provided for @sponsorPrompt_title.
  ///
  /// In en, this message translates to:
  /// **'Support Offband'**
  String get sponsorPrompt_title;

  /// No description provided for @sponsorPrompt_body.
  ///
  /// In en, this message translates to:
  /// **'Offband MeshCore is free, open source, and built by an independent developer. If it\'s useful to you, sponsoring helps keep it maintained and improving. Thank you for using it.'**
  String get sponsorPrompt_body;

  /// No description provided for @sponsorPrompt_sponsor.
  ///
  /// In en, this message translates to:
  /// **'Sponsor'**
  String get sponsorPrompt_sponsor;

  /// No description provided for @sponsorPrompt_anytime.
  ///
  /// In en, this message translates to:
  /// **'You can support Offband anytime from About in Settings, or at offband.org/donate.'**
  String get sponsorPrompt_anytime;

  /// No description provided for @sponsorPrompt_notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get sponsorPrompt_notNow;

  /// No description provided for @sponsorPrompt_never.
  ///
  /// In en, this message translates to:
  /// **'Never Show Again'**
  String get sponsorPrompt_never;

  /// No description provided for @iosOnMac_title.
  ///
  /// In en, this message translates to:
  /// **'iPad app on a Mac'**
  String get iosOnMac_title;

  /// No description provided for @iosOnMac_body.
  ///
  /// In en, this message translates to:
  /// **'This is the iPhone and iPad version of Offband MeshCore. It\'s made for touch screens, so on a Mac some things may look or work differently.'**
  String get iosOnMac_body;

  /// No description provided for @settings_aboutLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get settings_aboutLinkFailed;

  /// No description provided for @settings_aboutOpenMeteoAttribution.
  ///
  /// In en, this message translates to:
  /// **'LOS elevation data: Open-Meteo (CC BY 4.0)'**
  String get settings_aboutOpenMeteoAttribution;

  /// No description provided for @settings_aboutPresetsAttribution.
  ///
  /// In en, this message translates to:
  /// **'Regional radio presets: MeshCore\'s suggested settings, maintained by Liam Cottle (api.meshcore.nz), with Offband additions.'**
  String get settings_aboutPresetsAttribution;

  /// No description provided for @settings_infoName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settings_infoName;

  /// No description provided for @settings_infoId.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get settings_infoId;

  /// No description provided for @settings_infoStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get settings_infoStatus;

  /// No description provided for @settings_infoFirmware.
  ///
  /// In en, this message translates to:
  /// **'Firmware'**
  String get settings_infoFirmware;

  /// No description provided for @settings_infoModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get settings_infoModel;

  /// No description provided for @settings_infoOffbandCaps.
  ///
  /// In en, this message translates to:
  /// **'Offband capabilities'**
  String get settings_infoOffbandCaps;

  /// No description provided for @settings_infoBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get settings_infoBattery;

  /// No description provided for @settings_infoPublicKey.
  ///
  /// In en, this message translates to:
  /// **'Public Key'**
  String get settings_infoPublicKey;

  /// No description provided for @settings_infoBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get settings_infoBuild;

  /// No description provided for @settings_infoDataScope.
  ///
  /// In en, this message translates to:
  /// **'Data scope'**
  String get settings_infoDataScope;

  /// No description provided for @settings_infoDataScopeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Messages, contacts, and channels are stored per radio under this key'**
  String get settings_infoDataScopeSubtitle;

  /// No description provided for @settings_publicKeyCopied.
  ///
  /// In en, this message translates to:
  /// **'Public key copied'**
  String get settings_publicKeyCopied;

  /// No description provided for @settings_infoContactsCount.
  ///
  /// In en, this message translates to:
  /// **'Contacts Count'**
  String get settings_infoContactsCount;

  /// No description provided for @settings_infoChannelCount.
  ///
  /// In en, this message translates to:
  /// **'Channel Count'**
  String get settings_infoChannelCount;

  /// No description provided for @settings_presets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get settings_presets;

  /// No description provided for @settings_presetSourceMeshCore.
  ///
  /// In en, this message translates to:
  /// **'MeshCore'**
  String get settings_presetSourceMeshCore;

  /// No description provided for @settings_presetSourceOffband.
  ///
  /// In en, this message translates to:
  /// **'Offband'**
  String get settings_presetSourceOffband;

  /// No description provided for @settings_presetsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Update presets'**
  String get settings_presetsRefresh;

  /// No description provided for @settings_presetsUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating presets...'**
  String get settings_presetsUpdating;

  /// No description provided for @settings_presetsUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update presets. Showing the saved list.'**
  String get settings_presetsUpdateFailed;

  /// No description provided for @settings_presetsUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Presets updated {date}'**
  String settings_presetsUpdatedAt(String date);

  /// No description provided for @settings_presetsBundled.
  ///
  /// In en, this message translates to:
  /// **'Presets included with this version of the app'**
  String get settings_presetsBundled;

  /// No description provided for @settings_frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency (MHz)'**
  String get settings_frequency;

  /// No description provided for @settings_frequencyHelper.
  ///
  /// In en, this message translates to:
  /// **'300.0 - 2500.0'**
  String get settings_frequencyHelper;

  /// No description provided for @settings_frequencyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid frequency (300-2500 MHz)'**
  String get settings_frequencyInvalid;

  /// No description provided for @settings_bandwidth.
  ///
  /// In en, this message translates to:
  /// **'Bandwidth'**
  String get settings_bandwidth;

  /// No description provided for @settings_spreadingFactor.
  ///
  /// In en, this message translates to:
  /// **'Spreading Factor'**
  String get settings_spreadingFactor;

  /// No description provided for @settings_codingRate.
  ///
  /// In en, this message translates to:
  /// **'Coding Rate'**
  String get settings_codingRate;

  /// No description provided for @settings_txPower.
  ///
  /// In en, this message translates to:
  /// **'TX Power (dBm)'**
  String get settings_txPower;

  /// No description provided for @settings_txPowerHelper.
  ///
  /// In en, this message translates to:
  /// **'0 - 22'**
  String get settings_txPowerHelper;

  /// No description provided for @settings_txPowerInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid TX power (0-22 dBm)'**
  String get settings_txPowerInvalid;

  /// No description provided for @settings_clientRepeat.
  ///
  /// In en, this message translates to:
  /// **'Off-Grid Repeat'**
  String get settings_clientRepeat;

  /// No description provided for @settings_clientRepeatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow this device to repeat mesh packets for others'**
  String get settings_clientRepeatSubtitle;

  /// No description provided for @settings_femLna.
  ///
  /// In en, this message translates to:
  /// **'Receive amplifier (FEM LNA)'**
  String get settings_femLna;

  /// No description provided for @settings_femLnaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Boosts receive sensitivity. Leave on unless you are troubleshooting a strong nearby signal.'**
  String get settings_femLnaSubtitle;

  /// No description provided for @settings_clientRepeatFreqWarning.
  ///
  /// In en, this message translates to:
  /// **'Off-grid repeat requires 433, 869, or 918 MHz frequency'**
  String get settings_clientRepeatFreqWarning;

  /// No description provided for @settings_error.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String settings_error(String message);

  /// No description provided for @appSettings_title.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings_title;

  /// No description provided for @appSettings_appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appSettings_appearance;

  /// No description provided for @appSettings_theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appSettings_theme;

  /// No description provided for @appSettings_themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get appSettings_themeSystem;

  /// No description provided for @appSettings_themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appSettings_themeLight;

  /// No description provided for @appSettings_themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appSettings_themeDark;

  /// No description provided for @appSettings_clock.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get appSettings_clock;

  /// No description provided for @appSettings_clockSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get appSettings_clockSystem;

  /// No description provided for @appSettings_clock12h.
  ///
  /// In en, this message translates to:
  /// **'12-hour'**
  String get appSettings_clock12h;

  /// No description provided for @appSettings_clock24h.
  ///
  /// In en, this message translates to:
  /// **'24-hour'**
  String get appSettings_clock24h;

  /// No description provided for @appSettings_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get appSettings_language;

  /// No description provided for @appSettings_languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get appSettings_languageSystem;

  /// No description provided for @appSettings_languageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get appSettings_languageEn;

  /// No description provided for @appSettings_languageFr.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get appSettings_languageFr;

  /// No description provided for @appSettings_languageEs.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get appSettings_languageEs;

  /// No description provided for @appSettings_languageDe.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get appSettings_languageDe;

  /// No description provided for @appSettings_languagePl.
  ///
  /// In en, this message translates to:
  /// **'Polski'**
  String get appSettings_languagePl;

  /// No description provided for @appSettings_languageSl.
  ///
  /// In en, this message translates to:
  /// **'Slovenščina'**
  String get appSettings_languageSl;

  /// No description provided for @appSettings_languagePt.
  ///
  /// In en, this message translates to:
  /// **'Português'**
  String get appSettings_languagePt;

  /// No description provided for @appSettings_languageIt.
  ///
  /// In en, this message translates to:
  /// **'Italiano'**
  String get appSettings_languageIt;

  /// No description provided for @appSettings_languageZh.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get appSettings_languageZh;

  /// No description provided for @appSettings_languageSv.
  ///
  /// In en, this message translates to:
  /// **'Svenska'**
  String get appSettings_languageSv;

  /// No description provided for @appSettings_languageNl.
  ///
  /// In en, this message translates to:
  /// **'Nederlands'**
  String get appSettings_languageNl;

  /// No description provided for @appSettings_languageSk.
  ///
  /// In en, this message translates to:
  /// **'Slovenčina'**
  String get appSettings_languageSk;

  /// No description provided for @appSettings_languageBg.
  ///
  /// In en, this message translates to:
  /// **'Български'**
  String get appSettings_languageBg;

  /// No description provided for @appSettings_languageRu.
  ///
  /// In en, this message translates to:
  /// **'Русский'**
  String get appSettings_languageRu;

  /// No description provided for @appSettings_languageUk.
  ///
  /// In en, this message translates to:
  /// **'Українська'**
  String get appSettings_languageUk;

  /// No description provided for @appSettings_enableMessageTracing.
  ///
  /// In en, this message translates to:
  /// **'Enable Message Tracing'**
  String get appSettings_enableMessageTracing;

  /// No description provided for @appSettings_enableMessageTracingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show detailed routing and timing metadata for messages'**
  String get appSettings_enableMessageTracingSubtitle;

  /// No description provided for @appSettings_notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get appSettings_notifications;

  /// No description provided for @appSettings_enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get appSettings_enableNotifications;

  /// No description provided for @appSettings_enableNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receive notifications for messages and adverts'**
  String get appSettings_enableNotificationsSubtitle;

  /// No description provided for @appSettings_notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission denied'**
  String get appSettings_notificationPermissionDenied;

  /// No description provided for @appSettings_notificationsEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications enabled'**
  String get appSettings_notificationsEnabled;

  /// No description provided for @appSettings_notificationsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Notifications disabled'**
  String get appSettings_notificationsDisabled;

  /// No description provided for @appSettings_messageNotifications.
  ///
  /// In en, this message translates to:
  /// **'Message Notifications'**
  String get appSettings_messageNotifications;

  /// No description provided for @appSettings_messageNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show notification when receiving new messages'**
  String get appSettings_messageNotificationsSubtitle;

  /// No description provided for @appSettings_channelMessageNotifications.
  ///
  /// In en, this message translates to:
  /// **'Channel Message Notifications'**
  String get appSettings_channelMessageNotifications;

  /// No description provided for @appSettings_channelMessageNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show notification when receiving channel messages'**
  String get appSettings_channelMessageNotificationsSubtitle;

  /// No description provided for @appSettings_advertisementNotifications.
  ///
  /// In en, this message translates to:
  /// **'New node discovered'**
  String get appSettings_advertisementNotifications;

  /// No description provided for @appSettings_advertisementNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify when new repeaters or contacts are heard'**
  String get appSettings_advertisementNotificationsSubtitle;

  /// No description provided for @appSettings_messaging.
  ///
  /// In en, this message translates to:
  /// **'Messaging'**
  String get appSettings_messaging;

  /// No description provided for @appSettings_clearPathOnMaxRetry.
  ///
  /// In en, this message translates to:
  /// **'Clear Path on Max Retry'**
  String get appSettings_clearPathOnMaxRetry;

  /// No description provided for @appSettings_clearPathOnMaxRetrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reset contact path after 5 failed send attempts'**
  String get appSettings_clearPathOnMaxRetrySubtitle;

  /// No description provided for @appSettings_pathsWillBeCleared.
  ///
  /// In en, this message translates to:
  /// **'Paths will be cleared after 5 failed retries'**
  String get appSettings_pathsWillBeCleared;

  /// No description provided for @appSettings_pathsWillNotBeCleared.
  ///
  /// In en, this message translates to:
  /// **'Paths will not be auto-cleared'**
  String get appSettings_pathsWillNotBeCleared;

  /// No description provided for @appSettings_autoRouteRotation.
  ///
  /// In en, this message translates to:
  /// **'Auto Route Rotation'**
  String get appSettings_autoRouteRotation;

  /// No description provided for @appSettings_autoRouteRotationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle between best paths and flood mode'**
  String get appSettings_autoRouteRotationSubtitle;

  /// No description provided for @appSettings_autoRouteRotationEnabled.
  ///
  /// In en, this message translates to:
  /// **'Auto route rotation enabled'**
  String get appSettings_autoRouteRotationEnabled;

  /// No description provided for @appSettings_autoRouteRotationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Auto route rotation disabled'**
  String get appSettings_autoRouteRotationDisabled;

  /// No description provided for @appSettings_maxRouteWeight.
  ///
  /// In en, this message translates to:
  /// **'Max Route Weight'**
  String get appSettings_maxRouteWeight;

  /// No description provided for @appSettings_maxRouteWeightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Maximum weight a path can accumulate from successful deliveries'**
  String get appSettings_maxRouteWeightSubtitle;

  /// No description provided for @appSettings_initialRouteWeight.
  ///
  /// In en, this message translates to:
  /// **'Initial Route Weight'**
  String get appSettings_initialRouteWeight;

  /// No description provided for @appSettings_initialRouteWeightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Starting weight for newly discovered paths'**
  String get appSettings_initialRouteWeightSubtitle;

  /// No description provided for @appSettings_routeWeightSuccessIncrement.
  ///
  /// In en, this message translates to:
  /// **'Success Weight Increment'**
  String get appSettings_routeWeightSuccessIncrement;

  /// No description provided for @appSettings_routeWeightSuccessIncrementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weight added to a path after successful delivery'**
  String get appSettings_routeWeightSuccessIncrementSubtitle;

  /// No description provided for @appSettings_routeWeightFailureDecrement.
  ///
  /// In en, this message translates to:
  /// **'Failure Weight Decrement'**
  String get appSettings_routeWeightFailureDecrement;

  /// No description provided for @appSettings_routeWeightFailureDecrementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weight removed from a path after failed delivery'**
  String get appSettings_routeWeightFailureDecrementSubtitle;

  /// No description provided for @appSettings_maxMessageRetries.
  ///
  /// In en, this message translates to:
  /// **'Max Message Retries'**
  String get appSettings_maxMessageRetries;

  /// No description provided for @appSettings_maxMessageRetriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Number of retry attempts before marking a message as failed'**
  String get appSettings_maxMessageRetriesSubtitle;

  /// No description provided for @path_routeWeight.
  ///
  /// In en, this message translates to:
  /// **'{weight}/{max}'**
  String path_routeWeight(String weight, String max);

  /// No description provided for @appSettings_battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get appSettings_battery;

  /// No description provided for @appSettings_batteryChemistry.
  ///
  /// In en, this message translates to:
  /// **'Battery Chemistry'**
  String get appSettings_batteryChemistry;

  /// No description provided for @appSettings_batteryChemistryPerDevice.
  ///
  /// In en, this message translates to:
  /// **'Set per device ({deviceName})'**
  String appSettings_batteryChemistryPerDevice(String deviceName);

  /// No description provided for @appSettings_batteryChemistryConnectFirst.
  ///
  /// In en, this message translates to:
  /// **'Connect to a device to choose'**
  String get appSettings_batteryChemistryConnectFirst;

  /// No description provided for @appSettings_batteryNmc.
  ///
  /// In en, this message translates to:
  /// **'18650 NMC (3.0-4.2V)'**
  String get appSettings_batteryNmc;

  /// No description provided for @appSettings_batteryLifepo4.
  ///
  /// In en, this message translates to:
  /// **'LiFePO4 (2.6-3.65V)'**
  String get appSettings_batteryLifepo4;

  /// No description provided for @appSettings_batteryLipo.
  ///
  /// In en, this message translates to:
  /// **'LiPo (3.0-4.2V)'**
  String get appSettings_batteryLipo;

  /// No description provided for @appSettings_keepScreenAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep screen awake'**
  String get appSettings_keepScreenAwake;

  /// No description provided for @appSettings_keepScreenAwakeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prevent the display from sleeping while the app is open. Uses more battery.'**
  String get appSettings_keepScreenAwakeSubtitle;

  /// No description provided for @appSettings_mapDisplay.
  ///
  /// In en, this message translates to:
  /// **'Map Display'**
  String get appSettings_mapDisplay;

  /// No description provided for @appSettings_showRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Show Repeaters'**
  String get appSettings_showRepeaters;

  /// No description provided for @appSettings_showRepeatersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display repeater nodes on the map'**
  String get appSettings_showRepeatersSubtitle;

  /// No description provided for @appSettings_showChatNodes.
  ///
  /// In en, this message translates to:
  /// **'Show Chat Nodes'**
  String get appSettings_showChatNodes;

  /// No description provided for @appSettings_showChatNodesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display chat nodes on the map'**
  String get appSettings_showChatNodesSubtitle;

  /// No description provided for @appSettings_showOtherNodes.
  ///
  /// In en, this message translates to:
  /// **'Show Other Nodes'**
  String get appSettings_showOtherNodes;

  /// No description provided for @appSettings_showOtherNodesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display other node types on the map'**
  String get appSettings_showOtherNodesSubtitle;

  /// No description provided for @appSettings_timeFilter.
  ///
  /// In en, this message translates to:
  /// **'Time Filter'**
  String get appSettings_timeFilter;

  /// No description provided for @appSettings_timeFilterShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all nodes'**
  String get appSettings_timeFilterShowAll;

  /// No description provided for @appSettings_timeFilterShowLast.
  ///
  /// In en, this message translates to:
  /// **'Show nodes from last {hours} hours'**
  String appSettings_timeFilterShowLast(int hours);

  /// No description provided for @appSettings_mapTimeFilter.
  ///
  /// In en, this message translates to:
  /// **'Map Time Filter'**
  String get appSettings_mapTimeFilter;

  /// No description provided for @appSettings_showNodesDiscoveredWithin.
  ///
  /// In en, this message translates to:
  /// **'Show nodes discovered within:'**
  String get appSettings_showNodesDiscoveredWithin;

  /// No description provided for @appSettings_allTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get appSettings_allTime;

  /// No description provided for @appSettings_lastHour.
  ///
  /// In en, this message translates to:
  /// **'Last hour'**
  String get appSettings_lastHour;

  /// No description provided for @appSettings_last6Hours.
  ///
  /// In en, this message translates to:
  /// **'Last 6 hours'**
  String get appSettings_last6Hours;

  /// No description provided for @appSettings_last24Hours.
  ///
  /// In en, this message translates to:
  /// **'Last 24 hours'**
  String get appSettings_last24Hours;

  /// No description provided for @appSettings_lastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get appSettings_lastWeek;

  /// No description provided for @appSettings_offlineMapCache.
  ///
  /// In en, this message translates to:
  /// **'Offline Map Cache'**
  String get appSettings_offlineMapCache;

  /// No description provided for @appSettings_unitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get appSettings_unitsTitle;

  /// No description provided for @appSettings_unitsMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric (m / km)'**
  String get appSettings_unitsMetric;

  /// No description provided for @appSettings_unitsImperial.
  ///
  /// In en, this message translates to:
  /// **'Imperial (ft / mi)'**
  String get appSettings_unitsImperial;

  /// No description provided for @appSettings_noAreaSelected.
  ///
  /// In en, this message translates to:
  /// **'No area selected'**
  String get appSettings_noAreaSelected;

  /// No description provided for @appSettings_areaSelectedZoom.
  ///
  /// In en, this message translates to:
  /// **'Area selected (zoom {minZoom}-{maxZoom})'**
  String appSettings_areaSelectedZoom(int minZoom, int maxZoom);

  /// No description provided for @appSettings_debugCard.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get appSettings_debugCard;

  /// No description provided for @appSettings_appDebugLogging.
  ///
  /// In en, this message translates to:
  /// **'App Debug Logging'**
  String get appSettings_appDebugLogging;

  /// No description provided for @appSettings_appDebugLoggingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log app debug messages for troubleshooting'**
  String get appSettings_appDebugLoggingSubtitle;

  /// No description provided for @appSettings_appDebugLoggingEnabled.
  ///
  /// In en, this message translates to:
  /// **'App debug logging enabled'**
  String get appSettings_appDebugLoggingEnabled;

  /// No description provided for @appSettings_appDebugLoggingDisabled.
  ///
  /// In en, this message translates to:
  /// **'App debug logging disabled'**
  String get appSettings_appDebugLoggingDisabled;

  /// No description provided for @contacts_title.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contacts_title;

  /// No description provided for @contacts_noContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet'**
  String get contacts_noContacts;

  /// No description provided for @contacts_contactsWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Contacts will appear when devices advertise'**
  String get contacts_contactsWillAppear;

  /// No description provided for @contacts_unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get contacts_unread;

  /// No description provided for @contacts_searchContactsNoNumber.
  ///
  /// In en, this message translates to:
  /// **'Search Contacts...'**
  String get contacts_searchContactsNoNumber;

  /// No description provided for @contacts_searchContacts.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Contacts...'**
  String contacts_searchContacts(int number, String str);

  /// No description provided for @contacts_searchFavorites.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Favorites...'**
  String contacts_searchFavorites(int number, String str);

  /// No description provided for @contacts_searchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Users...'**
  String contacts_searchUsers(int number, String str);

  /// No description provided for @contacts_searchRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Repeaters...'**
  String contacts_searchRepeaters(int number, String str);

  /// No description provided for @contacts_searchRoomServers.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Room servers...'**
  String contacts_searchRoomServers(int number, String str);

  /// No description provided for @contacts_searchSensors.
  ///
  /// In en, this message translates to:
  /// **'Search {number}{str} Sensors...'**
  String contacts_searchSensors(int number, String str);

  /// No description provided for @contacts_noUnreadContacts.
  ///
  /// In en, this message translates to:
  /// **'No unread contacts'**
  String get contacts_noUnreadContacts;

  /// No description provided for @contacts_noContactsFound.
  ///
  /// In en, this message translates to:
  /// **'No contacts or groups found'**
  String get contacts_noContactsFound;

  /// No description provided for @contacts_deleteContact.
  ///
  /// In en, this message translates to:
  /// **'Delete Contact'**
  String get contacts_deleteContact;

  /// No description provided for @contacts_removeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {contactName} from contacts?'**
  String contacts_removeConfirm(String contactName);

  /// No description provided for @contacts_manageRepeater.
  ///
  /// In en, this message translates to:
  /// **'Manage Repeater'**
  String get contacts_manageRepeater;

  /// No description provided for @contacts_manageSensor.
  ///
  /// In en, this message translates to:
  /// **'Manage Sensor'**
  String get contacts_manageSensor;

  /// No description provided for @contacts_manageRoom.
  ///
  /// In en, this message translates to:
  /// **'Manage Room Server'**
  String get contacts_manageRoom;

  /// No description provided for @contacts_roomLogin.
  ///
  /// In en, this message translates to:
  /// **'Room Server Login'**
  String get contacts_roomLogin;

  /// No description provided for @contacts_openChat.
  ///
  /// In en, this message translates to:
  /// **'Open Chat'**
  String get contacts_openChat;

  /// No description provided for @contacts_editGroup.
  ///
  /// In en, this message translates to:
  /// **'Edit Group'**
  String get contacts_editGroup;

  /// No description provided for @contacts_deleteGroup.
  ///
  /// In en, this message translates to:
  /// **'Delete Group'**
  String get contacts_deleteGroup;

  /// No description provided for @contacts_deleteGroupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{groupName}\"?'**
  String contacts_deleteGroupConfirm(String groupName);

  /// No description provided for @contacts_newGroup.
  ///
  /// In en, this message translates to:
  /// **'New Group'**
  String get contacts_newGroup;

  /// No description provided for @contacts_groupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get contacts_groupName;

  /// No description provided for @contacts_groupNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Group name is required'**
  String get contacts_groupNameRequired;

  /// No description provided for @contacts_groupNameReserved.
  ///
  /// In en, this message translates to:
  /// **'This group name is reserved'**
  String get contacts_groupNameReserved;

  /// No description provided for @contacts_groupAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Group \"{name}\" already exists'**
  String contacts_groupAlreadyExists(String name);

  /// No description provided for @contacts_filterContacts.
  ///
  /// In en, this message translates to:
  /// **'Filter contacts...'**
  String get contacts_filterContacts;

  /// No description provided for @contacts_noContactsMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'No contacts match your filter'**
  String get contacts_noContactsMatchFilter;

  /// No description provided for @contacts_noMembers.
  ///
  /// In en, this message translates to:
  /// **'No members'**
  String get contacts_noMembers;

  /// No description provided for @contacts_lastSeenNow.
  ///
  /// In en, this message translates to:
  /// **'recently'**
  String get contacts_lastSeenNow;

  /// No description provided for @contacts_lastSeenMinsAgo.
  ///
  /// In en, this message translates to:
  /// **'~ {minutes} min.'**
  String contacts_lastSeenMinsAgo(int minutes);

  /// No description provided for @contacts_lastSeenHourAgo.
  ///
  /// In en, this message translates to:
  /// **'~ 1 hour'**
  String get contacts_lastSeenHourAgo;

  /// No description provided for @contacts_lastSeenHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'~ {hours} hours'**
  String contacts_lastSeenHoursAgo(int hours);

  /// No description provided for @contacts_lastSeenDayAgo.
  ///
  /// In en, this message translates to:
  /// **'~ 1 day'**
  String get contacts_lastSeenDayAgo;

  /// No description provided for @contacts_lastSeenDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'~ {days} days'**
  String contacts_lastSeenDaysAgo(int days);

  /// No description provided for @contact_info.
  ///
  /// In en, this message translates to:
  /// **'Contact Info'**
  String get contact_info;

  /// No description provided for @contact_rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get contact_rename;

  /// No description provided for @contact_renameTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom name'**
  String get contact_renameTitle;

  /// No description provided for @contact_renameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name for this node'**
  String get contact_renameHint;

  /// No description provided for @contact_renameExplain.
  ///
  /// In en, this message translates to:
  /// **'Only you see this. The node keeps its own name, and adverts keep that up to date.'**
  String get contact_renameExplain;

  /// No description provided for @contact_renameClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get contact_renameClear;

  /// No description provided for @contact_renameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep it under {max} characters'**
  String contact_renameTooLong(int max);

  /// No description provided for @contact_nodeCallsItself.
  ///
  /// In en, this message translates to:
  /// **'Node name: {name}'**
  String contact_nodeCallsItself(String name);

  /// No description provided for @contact_settings.
  ///
  /// In en, this message translates to:
  /// **'Contact Settings'**
  String get contact_settings;

  /// No description provided for @contact_telemetry.
  ///
  /// In en, this message translates to:
  /// **'Telemetry'**
  String get contact_telemetry;

  /// No description provided for @contact_lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get contact_lastSeen;

  /// No description provided for @contact_clearChat.
  ///
  /// In en, this message translates to:
  /// **'Clear Chat'**
  String get contact_clearChat;

  /// No description provided for @contact_teleBase.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Base'**
  String get contact_teleBase;

  /// No description provided for @contact_teleBaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow sharing battery level and basic telemetry'**
  String get contact_teleBaseSubtitle;

  /// No description provided for @contact_teleLoc.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Location'**
  String get contact_teleLoc;

  /// No description provided for @contact_teleLocSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow sharing location data'**
  String get contact_teleLocSubtitle;

  /// No description provided for @contact_teleEnv.
  ///
  /// In en, this message translates to:
  /// **'Telemetry Environment'**
  String get contact_teleEnv;

  /// No description provided for @contact_teleEnvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow sharing environment sensor data'**
  String get contact_teleEnvSubtitle;

  /// No description provided for @contact_remoteCli.
  ///
  /// In en, this message translates to:
  /// **'Remote CLI'**
  String get contact_remoteCli;

  /// No description provided for @contact_remoteCliSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Let this contact run CLI commands on your radio'**
  String get contact_remoteCliSubtitle;

  /// Chat app-bar menu action on a companion contact that opens the remote CLI console targeting that contact (#999).
  ///
  /// In en, this message translates to:
  /// **'CLI console'**
  String get contact_cliConsole;

  /// No description provided for @channels_title.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get channels_title;

  /// No description provided for @channels_noChannelsConfigured.
  ///
  /// In en, this message translates to:
  /// **'No channels configured'**
  String get channels_noChannelsConfigured;

  /// No description provided for @channels_addPublicChannel.
  ///
  /// In en, this message translates to:
  /// **'Add Public Channel'**
  String get channels_addPublicChannel;

  /// No description provided for @channels_searchChannels.
  ///
  /// In en, this message translates to:
  /// **'Search channels...'**
  String get channels_searchChannels;

  /// No description provided for @channels_unconfirmedSlots.
  ///
  /// In en, this message translates to:
  /// **'The radio did not confirm channel slot(s) {slots}. Those channels are unknown until a sync succeeds.'**
  String channels_unconfirmedSlots(String slots);

  /// No description provided for @channels_retrySync.
  ///
  /// In en, this message translates to:
  /// **'Retry sync'**
  String get channels_retrySync;

  /// Re-reads every channel slot from the radio. App bar action on the Channels screen, and the button on a channel error (#1163).
  ///
  /// In en, this message translates to:
  /// **'Resync channels'**
  String get channels_resync;

  /// No description provided for @channels_erasedSlots.
  ///
  /// In en, this message translates to:
  /// **'The radio has lost the channels in slot(s) {slots}; it reported them as erased. Your channel list here has been kept and was not overwritten.'**
  String channels_erasedSlots(String slots);

  /// No description provided for @channels_restoreToRadio.
  ///
  /// In en, this message translates to:
  /// **'Restore to radio'**
  String get channels_restoreToRadio;

  /// No description provided for @channels_restoreToRadioConfirm.
  ///
  /// In en, this message translates to:
  /// **'Write {count} channel(s) back to the radio: {names}. Channels the radio still has are left as they are.'**
  String channels_restoreToRadioConfirm(int count, String names);

  /// No description provided for @channels_restoreToRadioDone.
  ///
  /// In en, this message translates to:
  /// **'The radio confirmed all {count} channel(s).'**
  String channels_restoreToRadioDone(int count);

  /// Restore to radio finished with some channels refused, unanswered, or without a free slot. Persistent (#1117).
  ///
  /// In en, this message translates to:
  /// **'The radio confirmed {confirmed} of {total} channel(s). Not restored: {names}.'**
  String channels_restoreToRadioPartial(int confirmed, int total, String names);

  /// No description provided for @channels_restoreToRadioFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore the channel list: nothing cached to restore, or the radio is not connected.'**
  String get channels_restoreToRadioFailed;

  /// No description provided for @channels_slotIdentityChanged.
  ///
  /// In en, this message translates to:
  /// **'Channel layout changed on the radio: {changes}'**
  String channels_slotIdentityChanged(String changes);

  /// No description provided for @common_dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get common_dismiss;

  /// No description provided for @channels_noChannelsFound.
  ///
  /// In en, this message translates to:
  /// **'No channels found'**
  String get channels_noChannelsFound;

  /// No description provided for @channels_channelIndex.
  ///
  /// In en, this message translates to:
  /// **'Channel {index}'**
  String channels_channelIndex(int index);

  /// No description provided for @channels_public.
  ///
  /// In en, this message translates to:
  /// **'Public'**
  String get channels_public;

  /// No description provided for @channels_via.
  ///
  /// In en, this message translates to:
  /// **'via {path}'**
  String channels_via(String path);

  /// No description provided for @channels_private.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get channels_private;

  /// No description provided for @channels_editChannel.
  ///
  /// In en, this message translates to:
  /// **'Edit channel'**
  String get channels_editChannel;

  /// No description provided for @channels_muteChannel.
  ///
  /// In en, this message translates to:
  /// **'Mute channel'**
  String get channels_muteChannel;

  /// No description provided for @channels_unmuteChannel.
  ///
  /// In en, this message translates to:
  /// **'Unmute channel'**
  String get channels_unmuteChannel;

  /// No description provided for @channels_notifications.
  ///
  /// In en, this message translates to:
  /// **'Phone notifications'**
  String get channels_notifications;

  /// No description provided for @channels_notifyAll.
  ///
  /// In en, this message translates to:
  /// **'All messages'**
  String get channels_notifyAll;

  /// No description provided for @channels_notifyMentionsOnly.
  ///
  /// In en, this message translates to:
  /// **'Mentions only'**
  String get channels_notifyMentionsOnly;

  /// No description provided for @channels_notifyOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get channels_notifyOff;

  /// No description provided for @channels_radioSound.
  ///
  /// In en, this message translates to:
  /// **'Radio sound'**
  String get channels_radioSound;

  /// No description provided for @channels_radioSoundUnset.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get channels_radioSoundUnset;

  /// No description provided for @channels_radioSoundFollows.
  ///
  /// In en, this message translates to:
  /// **'Follows the radio: {scope}'**
  String channels_radioSoundFollows(String scope);

  /// No description provided for @channels_radioSoundMutedByRadio.
  ///
  /// In en, this message translates to:
  /// **'Silent: the radio is set to None'**
  String get channels_radioSoundMutedByRadio;

  /// No description provided for @channels_radioSoundReading.
  ///
  /// In en, this message translates to:
  /// **'Reading from the radio'**
  String get channels_radioSoundReading;

  /// No description provided for @channels_deleteChannel.
  ///
  /// In en, this message translates to:
  /// **'Delete channel'**
  String get channels_deleteChannel;

  /// No description provided for @channels_deleteChannelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? This cannot be undone.'**
  String channels_deleteChannelConfirm(String name);

  /// No description provided for @channels_channelDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete channel \"{name}\"'**
  String channels_channelDeleteFailed(String name);

  /// No description provided for @channels_channelDeleted.
  ///
  /// In en, this message translates to:
  /// **'Channel \"{name}\" deleted'**
  String channels_channelDeleted(String name);

  /// No description provided for @channels_addChannel.
  ///
  /// In en, this message translates to:
  /// **'Add Channel'**
  String get channels_addChannel;

  /// No description provided for @channels_channelIndexLabel.
  ///
  /// In en, this message translates to:
  /// **'Channel Index'**
  String get channels_channelIndexLabel;

  /// No description provided for @channels_channelName.
  ///
  /// In en, this message translates to:
  /// **'Channel Name'**
  String get channels_channelName;

  /// No description provided for @channels_usePublicChannel.
  ///
  /// In en, this message translates to:
  /// **'Use Public Channel'**
  String get channels_usePublicChannel;

  /// No description provided for @channels_standardPublicPsk.
  ///
  /// In en, this message translates to:
  /// **'Standard public PSK'**
  String get channels_standardPublicPsk;

  /// No description provided for @channels_pskHex.
  ///
  /// In en, this message translates to:
  /// **'PSK (Hex)'**
  String get channels_pskHex;

  /// No description provided for @channels_generateRandomPsk.
  ///
  /// In en, this message translates to:
  /// **'Generate random PSK'**
  String get channels_generateRandomPsk;

  /// No description provided for @channels_enterChannelName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a channel name'**
  String get channels_enterChannelName;

  /// No description provided for @channels_pskMustBe32Hex.
  ///
  /// In en, this message translates to:
  /// **'PSK must be 32 hex characters'**
  String get channels_pskMustBe32Hex;

  /// No description provided for @channels_channelAdded.
  ///
  /// In en, this message translates to:
  /// **'Channel \"{name}\" added'**
  String channels_channelAdded(String name);

  /// No description provided for @channels_editChannelTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Channel {index}'**
  String channels_editChannelTitle(int index);

  /// No description provided for @channels_cyr2latCompression.
  ///
  /// In en, this message translates to:
  /// **'Cyr2Lat compression'**
  String get channels_cyr2latCompression;

  /// No description provided for @channels_cyr2latCompressionDscr.
  ///
  /// In en, this message translates to:
  /// **'Replaces some Cyrillic characters with Latin characters when sending.'**
  String get channels_cyr2latCompressionDscr;

  /// No description provided for @channels_cyr2latSettingsHeading.
  ///
  /// In en, this message translates to:
  /// **'Cyr2Lat Setup'**
  String get channels_cyr2latSettingsHeading;

  /// No description provided for @channels_cyr2latSettingsSubheading.
  ///
  /// In en, this message translates to:
  /// **'List of replacements'**
  String get channels_cyr2latSettingsSubheading;

  /// No description provided for @channels_cyr2latSettingsDscr.
  ///
  /// In en, this message translates to:
  /// **'Edit the JSON configuration of character replacement'**
  String get channels_cyr2latSettingsDscr;

  /// No description provided for @channels_cyr2latSettingsDialogHint.
  ///
  /// In en, this message translates to:
  /// **'JSON replacement map'**
  String get channels_cyr2latSettingsDialogHint;

  /// No description provided for @channels_cyr2latSettingsDialogWrongJSON.
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON: {error}'**
  String channels_cyr2latSettingsDialogWrongJSON(Object error);

  /// No description provided for @channels_channelUpdated.
  ///
  /// In en, this message translates to:
  /// **'Channel \"{name}\" updated'**
  String channels_channelUpdated(String name);

  /// No description provided for @settings_cyr2latProfileAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Cyr2Lat Profile'**
  String get settings_cyr2latProfileAdd;

  /// No description provided for @settings_cyr2latProfileName.
  ///
  /// In en, this message translates to:
  /// **'Profile Name'**
  String get settings_cyr2latProfileName;

  /// No description provided for @settings_cyr2latProfileNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Profile name cannot be empty'**
  String get settings_cyr2latProfileNameEmpty;

  /// No description provided for @settings_cyr2latProfileAdded.
  ///
  /// In en, this message translates to:
  /// **'Profile added successfully'**
  String get settings_cyr2latProfileAdded;

  /// No description provided for @settings_cyr2latProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get settings_cyr2latProfileUpdated;

  /// No description provided for @settings_cyr2latProfileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Cyr2Lat Profile'**
  String get settings_cyr2latProfileEdit;

  /// No description provided for @settings_cyr2latProfileDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Cyr2Lat Profile'**
  String get settings_cyr2latProfileDelete;

  /// No description provided for @settings_cyr2latProfileDeleted.
  ///
  /// In en, this message translates to:
  /// **'Profile deleted successfully'**
  String get settings_cyr2latProfileDeleted;

  /// No description provided for @settings_cyr2latProfileDeleteDscr.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the profile \"{name}\"?'**
  String settings_cyr2latProfileDeleteDscr(String name);

  /// No description provided for @channels_publicChannelAdded.
  ///
  /// In en, this message translates to:
  /// **'Public channel added'**
  String get channels_publicChannelAdded;

  /// No description provided for @channels_slotBusySyncing.
  ///
  /// In en, this message translates to:
  /// **'The radio is still updating its channel list. Try again in a moment.'**
  String get channels_slotBusySyncing;

  /// No description provided for @channels_slotsAllFull.
  ///
  /// In en, this message translates to:
  /// **'All {count} channel slots are in use. Delete a channel first.'**
  String channels_slotsAllFull(int count);

  /// No description provided for @channels_publicAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'The Public channel is already on this radio.'**
  String get channels_publicAlreadyAdded;

  /// Refusal when the user tries to delete the Public channel. Firmware #1896 keeps Public permanently in slot 0. Persistent (#1117).
  ///
  /// In en, this message translates to:
  /// **'Public can\'t be removed from the radio. It always stays in slot 0.'**
  String get channels_publicCannotBeRemoved;

  /// The radio refused a channel write because a different channel holds the slot (ERR_CODE_BAD_STATE, firmware #1864). Persistent (#1026).
  ///
  /// In en, this message translates to:
  /// **'The radio refused: another channel already uses that slot, and it was left unchanged. Try again now that the list has been re-read.'**
  String get channels_writeOccupied;

  /// The radio answered a channel write with an error other than slot-occupied. Persistent (#1026).
  ///
  /// In en, this message translates to:
  /// **'The radio refused the change, so the channel is as it was.'**
  String get channels_writeRejected;

  /// A channel write got no reply, and the automatic re-read of the radio's channels did not show the change (or could not finish), or the radio is not connected. Persistent, with a Resync button (#1026, #1163).
  ///
  /// In en, this message translates to:
  /// **'The radio did not confirm the change, and re-reading its channels did not show it either. Resync, then check the list before trying again.'**
  String get channels_writeNoReply;

  /// A channel key change is clear-then-add; the clear landed and the add did not, so the edited channel is gone from the radio. Persistent (#1026).
  ///
  /// In en, this message translates to:
  /// **'The old channel was removed, but the radio did not confirm the new one, so that slot is now empty. Add the channel again.'**
  String get channels_writeClearedNotAdded;

  /// The user chose to keep message history across a key change; the radio took the new key but the app could not move the stored messages. Persistent (#1128).
  ///
  /// In en, this message translates to:
  /// **'The channel was changed, but its message history could not be moved to it. The app log has the details.'**
  String get channels_writeHistoryNotMoved;

  /// Title of the question asked before a channel's key changes (a hashtag rename, or a new private key) (#1128).
  ///
  /// In en, this message translates to:
  /// **'Keep message history?'**
  String get channels_keyChangeHistoryTitle;

  /// Body of the keep-or-delete question for a channel key change (#1128).
  ///
  /// In en, this message translates to:
  /// **'This gives \"{name}\" a new key. Keep its message history under the new key, or delete it? Deleted history cannot be recovered.'**
  String channels_keyChangeHistoryBody(String name);

  /// Moves the channel's stored messages to its new key (#1128).
  ///
  /// In en, this message translates to:
  /// **'Keep message history'**
  String get channels_keyChangeKeepHistory;

  /// Deletes the channel's stored messages, as Delete Channel does (#1128).
  ///
  /// In en, this message translates to:
  /// **'Delete message history'**
  String get channels_keyChangeDeleteHistory;

  /// No description provided for @channels_sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get channels_sortBy;

  /// No description provided for @channels_sortManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get channels_sortManual;

  /// No description provided for @channels_sortAZ.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get channels_sortAZ;

  /// No description provided for @channels_sortLatestMessages.
  ///
  /// In en, this message translates to:
  /// **'Latest messages'**
  String get channels_sortLatestMessages;

  /// No description provided for @channels_sortUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get channels_sortUnread;

  /// No description provided for @channels_createPrivateChannel.
  ///
  /// In en, this message translates to:
  /// **'Create a Private Channel'**
  String get channels_createPrivateChannel;

  /// No description provided for @channels_createPrivateChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Secured with a secret key.'**
  String get channels_createPrivateChannelDesc;

  /// No description provided for @channels_joinPrivateChannel.
  ///
  /// In en, this message translates to:
  /// **'Join a Private Channel'**
  String get channels_joinPrivateChannel;

  /// No description provided for @channels_joinPrivateChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Manually enter a secret key.'**
  String get channels_joinPrivateChannelDesc;

  /// No description provided for @channels_joinPublicChannel.
  ///
  /// In en, this message translates to:
  /// **'Join the Public Channel'**
  String get channels_joinPublicChannel;

  /// No description provided for @channels_joinPublicChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Anyone can join this channel.'**
  String get channels_joinPublicChannelDesc;

  /// No description provided for @channels_joinHashtagChannel.
  ///
  /// In en, this message translates to:
  /// **'Join a Hashtag Channel'**
  String get channels_joinHashtagChannel;

  /// No description provided for @channels_joinHashtagChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Anyone can join hashtag channels.'**
  String get channels_joinHashtagChannelDesc;

  /// No description provided for @channels_scanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR Code'**
  String get channels_scanQrCode;

  /// No description provided for @channels_scanQrCodeComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get channels_scanQrCodeComingSoon;

  /// No description provided for @channels_enterHashtag.
  ///
  /// In en, this message translates to:
  /// **'Enter hashtag'**
  String get channels_enterHashtag;

  /// No description provided for @channels_hashtagHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. #team'**
  String get channels_hashtagHint;

  /// No description provided for @chat_noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chat_noMessages;

  /// No description provided for @chat_sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get chat_sendMessage;

  /// No description provided for @chat_sendMessageTo.
  ///
  /// In en, this message translates to:
  /// **'Send a message to {contactName}'**
  String chat_sendMessageTo(String contactName);

  /// No description provided for @chat_sendMessageToStart.
  ///
  /// In en, this message translates to:
  /// **'Send a message to get started'**
  String get chat_sendMessageToStart;

  /// No description provided for @chat_originalMessageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Original message not found'**
  String get chat_originalMessageNotFound;

  /// No description provided for @chat_replyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String chat_replyingTo(String name);

  /// No description provided for @chat_replyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply to {name}'**
  String chat_replyTo(String name);

  /// No description provided for @chat_location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get chat_location;

  /// No description provided for @chat_typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get chat_typeMessage;

  /// No description provided for @chat_messageTooLong.
  ///
  /// In en, this message translates to:
  /// **'Message too long (max {maxBytes} bytes).'**
  String chat_messageTooLong(int maxBytes);

  /// No description provided for @composerBudgetBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t send messages on this connection'**
  String get composerBudgetBlockedTitle;

  /// No description provided for @composerBudgetLimitedTitle.
  ///
  /// In en, this message translates to:
  /// **'Only {maxBytes} characters will fit'**
  String composerBudgetLimitedTitle(int maxBytes);

  /// No description provided for @composerBudgetBluetoothCause.
  ///
  /// In en, this message translates to:
  /// **'The Bluetooth link negotiated a very small packet size, which leaves no room for message text. Try reconnecting, or connect by USB or Wi-Fi instead.'**
  String get composerBudgetBluetoothCause;

  /// No description provided for @composerBudgetGenericCause.
  ///
  /// In en, this message translates to:
  /// **'The connection to the radio left no room for message text. Try reconnecting.'**
  String get composerBudgetGenericCause;

  /// No description provided for @chat_messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied'**
  String get chat_messageCopied;

  /// No description provided for @chat_messageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get chat_messageDeleted;

  /// No description provided for @chat_retryingMessage.
  ///
  /// In en, this message translates to:
  /// **'Retrying message'**
  String get chat_retryingMessage;

  /// No description provided for @chat_sendingAgain.
  ///
  /// In en, this message translates to:
  /// **'Sending again'**
  String get chat_sendingAgain;

  /// No description provided for @message_sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send Again'**
  String get message_sendAgain;

  /// No description provided for @chat_retryCount.
  ///
  /// In en, this message translates to:
  /// **'Retry {current}/{max}'**
  String chat_retryCount(int current, int max);

  /// No description provided for @chat_sendGif.
  ///
  /// In en, this message translates to:
  /// **'Send GIF'**
  String get chat_sendGif;

  /// No description provided for @chat_reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get chat_reply;

  /// No description provided for @chat_replyWithRoute.
  ///
  /// In en, this message translates to:
  /// **'Reply with route'**
  String get chat_replyWithRoute;

  /// No description provided for @chat_replyWithLocation.
  ///
  /// In en, this message translates to:
  /// **'Reply with location'**
  String get chat_replyWithLocation;

  /// No description provided for @chat_replyWithRouteAndLocation.
  ///
  /// In en, this message translates to:
  /// **'Reply with route and location'**
  String get chat_replyWithRouteAndLocation;

  /// No description provided for @chat_homeLocationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Set your home location to send this reply. You can change it later in App Settings.'**
  String get chat_homeLocationNeeded;

  /// No description provided for @chat_saveAndSend.
  ///
  /// In en, this message translates to:
  /// **'Save and send'**
  String get chat_saveAndSend;

  /// No description provided for @chat_replyTooLong.
  ///
  /// In en, this message translates to:
  /// **'This reply is too long to send on this radio.'**
  String get chat_replyTooLong;

  /// No description provided for @appSettings_locationReplies.
  ///
  /// In en, this message translates to:
  /// **'Location replies'**
  String get appSettings_locationReplies;

  /// No description provided for @appSettings_homeLocation.
  ///
  /// In en, this message translates to:
  /// **'Home location'**
  String get appSettings_homeLocation;

  /// No description provided for @appSettings_homeLocationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get appSettings_homeLocationNotSet;

  /// No description provided for @appSettings_homeLocationHint.
  ///
  /// In en, this message translates to:
  /// **'A town, grid square or landmark'**
  String get appSettings_homeLocationHint;

  /// No description provided for @appSettings_homeLocationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sent by Reply with location in channels'**
  String get appSettings_homeLocationSubtitle;

  /// No description provided for @chat_addReaction.
  ///
  /// In en, this message translates to:
  /// **'Add Reaction'**
  String get chat_addReaction;

  /// No description provided for @chat_me.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get chat_me;

  /// No description provided for @emojiCategorySmileys.
  ///
  /// In en, this message translates to:
  /// **'Smileys'**
  String get emojiCategorySmileys;

  /// No description provided for @emojiCategoryGestures.
  ///
  /// In en, this message translates to:
  /// **'Gestures'**
  String get emojiCategoryGestures;

  /// No description provided for @emojiCategoryHearts.
  ///
  /// In en, this message translates to:
  /// **'Hearts'**
  String get emojiCategoryHearts;

  /// No description provided for @emojiCategoryObjects.
  ///
  /// In en, this message translates to:
  /// **'Objects'**
  String get emojiCategoryObjects;

  /// No description provided for @gifPicker_title.
  ///
  /// In en, this message translates to:
  /// **'Choose a GIF'**
  String get gifPicker_title;

  /// No description provided for @gifPicker_searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search GIFs...'**
  String get gifPicker_searchHint;

  /// No description provided for @gifPicker_poweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by GIPHY'**
  String get gifPicker_poweredBy;

  /// No description provided for @gifPicker_noGifsFound.
  ///
  /// In en, this message translates to:
  /// **'No GIFs found'**
  String get gifPicker_noGifsFound;

  /// No description provided for @gifPicker_failedLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load GIFs'**
  String get gifPicker_failedLoad;

  /// No description provided for @gifPicker_failedSearch.
  ///
  /// In en, this message translates to:
  /// **'Failed to search GIFs'**
  String get gifPicker_failedSearch;

  /// No description provided for @gifPicker_noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get gifPicker_noInternet;

  /// No description provided for @debugLog_appTitle.
  ///
  /// In en, this message translates to:
  /// **'App Debug Log'**
  String get debugLog_appTitle;

  /// No description provided for @debugLog_bleTitle.
  ///
  /// In en, this message translates to:
  /// **'BLE Debug Log'**
  String get debugLog_bleTitle;

  /// No description provided for @debugLog_copyLog.
  ///
  /// In en, this message translates to:
  /// **'Copy log'**
  String get debugLog_copyLog;

  /// No description provided for @debugLog_clearLog.
  ///
  /// In en, this message translates to:
  /// **'Clear log'**
  String get debugLog_clearLog;

  /// No description provided for @debugLog_shareLog.
  ///
  /// In en, this message translates to:
  /// **'Share logs'**
  String get debugLog_shareLog;

  /// No description provided for @debugLog_saveLog.
  ///
  /// In en, this message translates to:
  /// **'Save logs'**
  String get debugLog_saveLog;

  /// No description provided for @debugLog_downloadLog.
  ///
  /// In en, this message translates to:
  /// **'Download logs'**
  String get debugLog_downloadLog;

  /// No description provided for @debugLog_shareSubject.
  ///
  /// In en, this message translates to:
  /// **'Offband MeshCore logs'**
  String get debugLog_shareSubject;

  /// No description provided for @debugLog_logSaved.
  ///
  /// In en, this message translates to:
  /// **'Log saved'**
  String get debugLog_logSaved;

  /// No description provided for @debugLog_logUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No log available to export'**
  String get debugLog_logUnavailable;

  /// No description provided for @debugLog_exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share the log. Please try again.'**
  String get debugLog_exportFailed;

  /// No description provided for @debugLog_copied.
  ///
  /// In en, this message translates to:
  /// **'Debug log copied'**
  String get debugLog_copied;

  /// No description provided for @debugLog_bleCopied.
  ///
  /// In en, this message translates to:
  /// **'BLE log copied'**
  String get debugLog_bleCopied;

  /// No description provided for @debugLog_noEntries.
  ///
  /// In en, this message translates to:
  /// **'No debug logs yet'**
  String get debugLog_noEntries;

  /// No description provided for @debugLog_enableInSettings.
  ///
  /// In en, this message translates to:
  /// **'Enable app debug logging in settings'**
  String get debugLog_enableInSettings;

  /// No description provided for @debugLog_frames.
  ///
  /// In en, this message translates to:
  /// **'Frames'**
  String get debugLog_frames;

  /// No description provided for @debugLog_rawLogRx.
  ///
  /// In en, this message translates to:
  /// **'Raw Log-RX'**
  String get debugLog_rawLogRx;

  /// No description provided for @debugLog_noBleActivity.
  ///
  /// In en, this message translates to:
  /// **'No BLE activity yet'**
  String get debugLog_noBleActivity;

  /// No description provided for @sendLogs_title.
  ///
  /// In en, this message translates to:
  /// **'Send logs to Offband'**
  String get sendLogs_title;

  /// No description provided for @sendLogs_consent.
  ///
  /// In en, this message translates to:
  /// **'This sends the app\'s logs to Offband so we can look into a problem. They include your messages and the radio traffic, with passwords and PINs removed. They are encrypted on this device, only Offband can read them, and they are deleted 30 days after we review them.'**
  String get sendLogs_consent;

  /// No description provided for @sendLogs_noteLabel.
  ///
  /// In en, this message translates to:
  /// **'What happened? (optional)'**
  String get sendLogs_noteLabel;

  /// No description provided for @sendLogs_nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name or screen name (optional)'**
  String get sendLogs_nameLabel;

  /// No description provided for @sendLogs_emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get sendLogs_emailLabel;

  /// No description provided for @sendLogs_emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like an email address. Fix it or leave it empty.'**
  String get sendLogs_emailInvalid;

  /// No description provided for @sendLogs_contactNote.
  ///
  /// In en, this message translates to:
  /// **'If you leave these empty, we can\'t reach you to give you an update. Anything you enter is encrypted with the logs and used only to follow up on this report.'**
  String get sendLogs_contactNote;

  /// No description provided for @sendLogs_preparing.
  ///
  /// In en, this message translates to:
  /// **'Gathering the logs'**
  String get sendLogs_preparing;

  /// No description provided for @sendLogs_size.
  ///
  /// In en, this message translates to:
  /// **'{size} to send'**
  String sendLogs_size(String size);

  /// No description provided for @sendLogs_send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendLogs_send;

  /// No description provided for @sendLogs_sending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get sendLogs_sending;

  /// No description provided for @sendLogs_sentBody.
  ///
  /// In en, this message translates to:
  /// **'Sent. If you report the problem, mention this code so we can find your logs.'**
  String get sendLogs_sentBody;

  /// No description provided for @sendLogs_copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get sendLogs_copyCode;

  /// No description provided for @sendLogs_codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get sendLogs_codeCopied;

  /// No description provided for @sendLogs_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get sendLogs_retry;

  /// No description provided for @sendLogs_failedNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Offband. Check the connection and try again.'**
  String get sendLogs_failedNetwork;

  /// No description provided for @sendLogs_failedTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The logs are too large to send. Clear the logs, make the problem happen again, then send.'**
  String get sendLogs_failedTooLarge;

  /// No description provided for @sendLogs_failedRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many sends from this network. Wait a minute and try again.'**
  String get sendLogs_failedRateLimited;

  /// No description provided for @sendLogs_failedRefused.
  ///
  /// In en, this message translates to:
  /// **'Offband refused the upload. Update the app and try again.'**
  String get sendLogs_failedRefused;

  /// No description provided for @sendLogs_failedServer.
  ///
  /// In en, this message translates to:
  /// **'Offband couldn\'t store the logs right now. Try again later.'**
  String get sendLogs_failedServer;

  /// No description provided for @sendLogs_failedPrepare.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t gather the logs.'**
  String get sendLogs_failedPrepare;

  /// No description provided for @sendLogs_noLogs.
  ///
  /// In en, this message translates to:
  /// **'There are no logs to send yet.'**
  String get sendLogs_noLogs;

  /// No description provided for @failureOffer_crashed.
  ///
  /// In en, this message translates to:
  /// **'Offband crashed last time.'**
  String get failureOffer_crashed;

  /// No description provided for @failureOffer_anr.
  ///
  /// In en, this message translates to:
  /// **'Offband stopped responding last time.'**
  String get failureOffer_anr;

  /// No description provided for @failureOffer_exited.
  ///
  /// In en, this message translates to:
  /// **'Offband closed unexpectedly last time.'**
  String get failureOffer_exited;

  /// No description provided for @failureOffer_body.
  ///
  /// In en, this message translates to:
  /// **'Send the logs to Offband so we can find out why?'**
  String get failureOffer_body;

  /// No description provided for @failureOffer_notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get failureOffer_notNow;

  /// No description provided for @failureOffer_dontAsk.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get failureOffer_dontAsk;

  /// No description provided for @failureOffer_autoSent.
  ///
  /// In en, this message translates to:
  /// **'Crash logs sent to Offband as {code}'**
  String failureOffer_autoSent(String code);

  /// No description provided for @failureOffer_settingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the setting. Please try again.'**
  String get failureOffer_settingSaveFailed;

  /// No description provided for @failureOffer_askSetting.
  ///
  /// In en, this message translates to:
  /// **'Offer to send logs after a crash'**
  String get failureOffer_askSetting;

  /// No description provided for @failureOffer_autoSetting.
  ///
  /// In en, this message translates to:
  /// **'Send crash logs automatically'**
  String get failureOffer_autoSetting;

  /// No description provided for @failureOffer_autoSettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off unless you turn it on. Logs are encrypted so only Offband can read them.'**
  String get failureOffer_autoSettingSubtitle;

  /// No description provided for @debugFrame_length.
  ///
  /// In en, this message translates to:
  /// **'Frame Length: {count} bytes'**
  String debugFrame_length(int count);

  /// No description provided for @debugFrame_command.
  ///
  /// In en, this message translates to:
  /// **'Command: 0x{value}'**
  String debugFrame_command(String value);

  /// No description provided for @debugFrame_textMessageHeader.
  ///
  /// In en, this message translates to:
  /// **'Text Message Frame:'**
  String get debugFrame_textMessageHeader;

  /// No description provided for @debugFrame_destinationPubKey.
  ///
  /// In en, this message translates to:
  /// **'- Destination PubKey: {pubKey}'**
  String debugFrame_destinationPubKey(String pubKey);

  /// No description provided for @debugFrame_timestamp.
  ///
  /// In en, this message translates to:
  /// **'- Timestamp: {timestamp}'**
  String debugFrame_timestamp(int timestamp);

  /// No description provided for @debugFrame_flags.
  ///
  /// In en, this message translates to:
  /// **'- Flags: 0x{value}'**
  String debugFrame_flags(String value);

  /// No description provided for @debugFrame_textType.
  ///
  /// In en, this message translates to:
  /// **'- Text Type: {type} ({label})'**
  String debugFrame_textType(int type, String label);

  /// No description provided for @debugFrame_textTypeCli.
  ///
  /// In en, this message translates to:
  /// **'CLI'**
  String get debugFrame_textTypeCli;

  /// No description provided for @debugFrame_textTypePlain.
  ///
  /// In en, this message translates to:
  /// **'Plain'**
  String get debugFrame_textTypePlain;

  /// No description provided for @debugFrame_text.
  ///
  /// In en, this message translates to:
  /// **'- Text: \"{text}\"'**
  String debugFrame_text(String text);

  /// No description provided for @debugFrame_hexDump.
  ///
  /// In en, this message translates to:
  /// **'Hex Dump:'**
  String get debugFrame_hexDump;

  /// No description provided for @chat_pathManagement.
  ///
  /// In en, this message translates to:
  /// **'Path Management'**
  String get chat_pathManagement;

  /// No description provided for @chat_ShowAllPaths.
  ///
  /// In en, this message translates to:
  /// **'Show all paths'**
  String get chat_ShowAllPaths;

  /// No description provided for @chat_routingMode.
  ///
  /// In en, this message translates to:
  /// **'Routing mode'**
  String get chat_routingMode;

  /// No description provided for @chat_autoUseSavedPath.
  ///
  /// In en, this message translates to:
  /// **'Auto (use saved path)'**
  String get chat_autoUseSavedPath;

  /// No description provided for @chat_forceFloodMode.
  ///
  /// In en, this message translates to:
  /// **'Force Flood Mode'**
  String get chat_forceFloodMode;

  /// No description provided for @chat_recentAckPaths.
  ///
  /// In en, this message translates to:
  /// **'Recent ACK Paths (tap to use):'**
  String get chat_recentAckPaths;

  /// No description provided for @chat_pathHistoryFull.
  ///
  /// In en, this message translates to:
  /// **'Path history is full. Remove entries to add new ones.'**
  String get chat_pathHistoryFull;

  /// No description provided for @chat_hopSingular.
  ///
  /// In en, this message translates to:
  /// **'hop'**
  String get chat_hopSingular;

  /// No description provided for @chat_hopPlural.
  ///
  /// In en, this message translates to:
  /// **'hops'**
  String get chat_hopPlural;

  /// No description provided for @chat_hopsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{hop} other{hops}}'**
  String chat_hopsCount(int count);

  /// No description provided for @channel_heardTooltip.
  ///
  /// In en, this message translates to:
  /// **'Heard {count, plural, =1{1 repeat} other{{count} repeats}}'**
  String channel_heardTooltip(int count);

  /// No description provided for @channel_coreScopeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Seen by {count, plural, =1{1 CoreScope observer} other{{count} CoreScope observers}}'**
  String channel_coreScopeTooltip(int count);

  /// No description provided for @channel_coreScopeRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh CoreScope observers'**
  String get channel_coreScopeRefresh;

  /// No description provided for @channel_coreScopeRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'CoreScope unreachable'**
  String get channel_coreScopeRefreshFailed;

  /// No description provided for @channel_coreScopeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not seen by CoreScope yet'**
  String get channel_coreScopeNotFound;

  /// No description provided for @channel_coreScopeCounts.
  ///
  /// In en, this message translates to:
  /// **'{observers, plural, =1{1 observer} other{{observers} observers}} · {observations} observations'**
  String channel_coreScopeCounts(int observers, int observations);

  /// No description provided for @channel_senderNameUnknown.
  ///
  /// In en, this message translates to:
  /// **'No node known by that name'**
  String get channel_senderNameUnknown;

  /// No description provided for @channel_senderNameUnknownHint.
  ///
  /// In en, this message translates to:
  /// **'Adding needs an advert from this node'**
  String get channel_senderNameUnknownHint;

  /// No description provided for @channel_senderAlreadyContact.
  ///
  /// In en, this message translates to:
  /// **'Already in contacts'**
  String get channel_senderAlreadyContact;

  /// No description provided for @channel_senderMultipleMatches.
  ///
  /// In en, this message translates to:
  /// **'{count} nodes use this name'**
  String channel_senderMultipleMatches(int count);

  /// No description provided for @channel_senderAddNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected to a radio, so this sender can\'t be added yet'**
  String get channel_senderAddNotConnected;

  /// No description provided for @channels_pskDerivedFromName.
  ///
  /// In en, this message translates to:
  /// **'Key derives from the channel name'**
  String get channels_pskDerivedFromName;

  /// No description provided for @channels_communityDerived.
  ///
  /// In en, this message translates to:
  /// **'Derived from the community secret; manage it through the community'**
  String get channels_communityDerived;

  /// No description provided for @channels_copyPsk.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get channels_copyPsk;

  /// No description provided for @channels_pskCopied.
  ///
  /// In en, this message translates to:
  /// **'Key copied'**
  String get channels_pskCopied;

  /// No description provided for @channels_hashtagMustKeepHash.
  ///
  /// In en, this message translates to:
  /// **'A hashtag channel\'s name must start with a single #. Add a new channel to use a different type.'**
  String get channels_hashtagMustKeepHash;

  /// No description provided for @channels_channelChangedReopen.
  ///
  /// In en, this message translates to:
  /// **'This channel changed on the radio while the dialog was open. Nothing was saved; reopen it and try again.'**
  String get channels_channelChangedReopen;

  /// No description provided for @channel_slotUnconfirmedSendBlocked.
  ///
  /// In en, this message translates to:
  /// **'Message not sent: the radio hasn\'t confirmed this channel slot yet. Retry the channel sync, then send again.'**
  String get channel_slotUnconfirmedSendBlocked;

  /// No description provided for @channel_senderAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add this sender: {error}'**
  String channel_senderAddFailed(String error);

  /// No description provided for @channel_senderCandidate.
  ///
  /// In en, this message translates to:
  /// **'{keyPrefix} · {type}'**
  String channel_senderCandidate(String keyPrefix, String type);

  /// No description provided for @chat_successes.
  ///
  /// In en, this message translates to:
  /// **'successes'**
  String get chat_successes;

  /// No description provided for @chat_score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get chat_score;

  /// No description provided for @chat_removePath.
  ///
  /// In en, this message translates to:
  /// **'Remove path'**
  String get chat_removePath;

  /// No description provided for @chat_noPathHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No path history yet.\nSend a message to discover paths.'**
  String get chat_noPathHistoryYet;

  /// No description provided for @chat_pathActions.
  ///
  /// In en, this message translates to:
  /// **'Path Actions:'**
  String get chat_pathActions;

  /// No description provided for @chat_setCustomPath.
  ///
  /// In en, this message translates to:
  /// **'Set Custom Path'**
  String get chat_setCustomPath;

  /// No description provided for @chat_setCustomPathSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manually specify routing path'**
  String get chat_setCustomPathSubtitle;

  /// No description provided for @chat_clearPath.
  ///
  /// In en, this message translates to:
  /// **'Clear Path'**
  String get chat_clearPath;

  /// No description provided for @chat_clearPathSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Force rediscovery on next send'**
  String get chat_clearPathSubtitle;

  /// No description provided for @chat_pathCleared.
  ///
  /// In en, this message translates to:
  /// **'Path cleared. Next message will rediscover route.'**
  String get chat_pathCleared;

  /// No description provided for @chat_floodModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use routing toggle in app bar'**
  String get chat_floodModeSubtitle;

  /// No description provided for @chat_floodModeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Flood mode enabled. Toggle back via routing icon in app bar.'**
  String get chat_floodModeEnabled;

  /// No description provided for @chat_fullPath.
  ///
  /// In en, this message translates to:
  /// **'Full Path'**
  String get chat_fullPath;

  /// No description provided for @chat_pathDetailsNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Path details not available yet. Try sending a message to refresh.'**
  String get chat_pathDetailsNotAvailable;

  /// No description provided for @chat_pathSetHops.
  ///
  /// In en, this message translates to:
  /// **'Path set: {hopCount} {hopCount, plural, =1{hop} other{hops}} - {status}'**
  String chat_pathSetHops(int hopCount, String status);

  /// No description provided for @chat_pathSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'Saved locally. Connect to sync.'**
  String get chat_pathSavedLocally;

  /// No description provided for @chat_pathDeviceConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Device confirmed.'**
  String get chat_pathDeviceConfirmed;

  /// No description provided for @chat_pathDeviceNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Device not confirmed yet.'**
  String get chat_pathDeviceNotConfirmed;

  /// No description provided for @chat_type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get chat_type;

  /// No description provided for @chat_path.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get chat_path;

  /// No description provided for @chat_publicKey.
  ///
  /// In en, this message translates to:
  /// **'Public Key'**
  String get chat_publicKey;

  /// No description provided for @chat_floodForced.
  ///
  /// In en, this message translates to:
  /// **'Flood (forced)'**
  String get chat_floodForced;

  /// No description provided for @chat_directForced.
  ///
  /// In en, this message translates to:
  /// **'Direct (forced)'**
  String get chat_directForced;

  /// No description provided for @chat_hopsForced.
  ///
  /// In en, this message translates to:
  /// **'{count} hops (forced)'**
  String chat_hopsForced(int count);

  /// No description provided for @chat_floodAuto.
  ///
  /// In en, this message translates to:
  /// **'Flood (auto)'**
  String get chat_floodAuto;

  /// No description provided for @chat_direct.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get chat_direct;

  /// No description provided for @chat_poiShared.
  ///
  /// In en, this message translates to:
  /// **'POI Shared'**
  String get chat_poiShared;

  /// No description provided for @chat_unread.
  ///
  /// In en, this message translates to:
  /// **'Unread: {count}'**
  String chat_unread(int count);

  /// No description provided for @chat_markAsUnread.
  ///
  /// In en, this message translates to:
  /// **'Mark as Unread'**
  String get chat_markAsUnread;

  /// No description provided for @chat_newMessages.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get chat_newMessages;

  /// No description provided for @chat_openLink.
  ///
  /// In en, this message translates to:
  /// **'Open Link?'**
  String get chat_openLink;

  /// No description provided for @chat_openLinkConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Do you want to open this link in your browser?'**
  String get chat_openLinkConfirmation;

  /// No description provided for @chat_open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get chat_open;

  /// No description provided for @chat_couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open link: {url}'**
  String chat_couldNotOpenLink(String url);

  /// No description provided for @chat_invalidLink.
  ///
  /// In en, this message translates to:
  /// **'Invalid link format'**
  String get chat_invalidLink;

  /// No description provided for @map_title.
  ///
  /// In en, this message translates to:
  /// **'Node Map'**
  String get map_title;

  /// No description provided for @map_lineOfSight.
  ///
  /// In en, this message translates to:
  /// **'Line of Sight'**
  String get map_lineOfSight;

  /// No description provided for @map_losScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Line of Sight'**
  String get map_losScreenTitle;

  /// No description provided for @map_noNodesWithLocation.
  ///
  /// In en, this message translates to:
  /// **'No nodes with location data'**
  String get map_noNodesWithLocation;

  /// No description provided for @map_nodesNeedGps.
  ///
  /// In en, this message translates to:
  /// **'Nodes need to share their GPS coordinates\nto appear on the map'**
  String get map_nodesNeedGps;

  /// No description provided for @map_nodesCount.
  ///
  /// In en, this message translates to:
  /// **'Nodes: {count}'**
  String map_nodesCount(int count);

  /// No description provided for @map_pinsCount.
  ///
  /// In en, this message translates to:
  /// **'Pins: {count}'**
  String map_pinsCount(int count);

  /// No description provided for @map_chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get map_chat;

  /// No description provided for @map_repeater.
  ///
  /// In en, this message translates to:
  /// **'Repeater'**
  String get map_repeater;

  /// No description provided for @map_room.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get map_room;

  /// No description provided for @map_sensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor'**
  String get map_sensor;

  /// No description provided for @map_pinDm.
  ///
  /// In en, this message translates to:
  /// **'Pin (DM)'**
  String get map_pinDm;

  /// No description provided for @map_pinPrivate.
  ///
  /// In en, this message translates to:
  /// **'Pin (Private)'**
  String get map_pinPrivate;

  /// No description provided for @map_pinPublic.
  ///
  /// In en, this message translates to:
  /// **'Pin (Public)'**
  String get map_pinPublic;

  /// No description provided for @map_lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last Seen'**
  String get map_lastSeen;

  /// No description provided for @map_disconnectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to disconnect from this device?'**
  String get map_disconnectConfirm;

  /// No description provided for @map_from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get map_from;

  /// No description provided for @map_source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get map_source;

  /// No description provided for @map_flags.
  ///
  /// In en, this message translates to:
  /// **'Flags'**
  String get map_flags;

  /// No description provided for @map_type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get map_type;

  /// No description provided for @map_path.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get map_path;

  /// No description provided for @map_location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get map_location;

  /// No description provided for @map_estLocation.
  ///
  /// In en, this message translates to:
  /// **'Est. Location'**
  String get map_estLocation;

  /// No description provided for @map_publicKey.
  ///
  /// In en, this message translates to:
  /// **'Public Key'**
  String get map_publicKey;

  /// No description provided for @map_publicKeyPrefixHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ab12'**
  String get map_publicKeyPrefixHint;

  /// No description provided for @map_shareMarkerHere.
  ///
  /// In en, this message translates to:
  /// **'Share marker here'**
  String get map_shareMarkerHere;

  /// No description provided for @map_setAsMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Set as my location'**
  String get map_setAsMyLocation;

  /// No description provided for @map_pinLabel.
  ///
  /// In en, this message translates to:
  /// **'Pin label'**
  String get map_pinLabel;

  /// No description provided for @map_label.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get map_label;

  /// No description provided for @map_pointOfInterest.
  ///
  /// In en, this message translates to:
  /// **'Point of interest'**
  String get map_pointOfInterest;

  /// No description provided for @map_sendToContact.
  ///
  /// In en, this message translates to:
  /// **'Send to contact'**
  String get map_sendToContact;

  /// No description provided for @map_sendToChannel.
  ///
  /// In en, this message translates to:
  /// **'Send to channel'**
  String get map_sendToChannel;

  /// No description provided for @map_noChannelsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No channels available'**
  String get map_noChannelsAvailable;

  /// No description provided for @map_publicLocationShare.
  ///
  /// In en, this message translates to:
  /// **'Public location share'**
  String get map_publicLocationShare;

  /// No description provided for @map_publicLocationShareConfirm.
  ///
  /// In en, this message translates to:
  /// **'You are about to share a location in {channelLabel}. This channel is public and anyone with the PSK can see it.'**
  String map_publicLocationShareConfirm(String channelLabel);

  /// No description provided for @map_connectToShareMarkers.
  ///
  /// In en, this message translates to:
  /// **'Connect to a device to share markers'**
  String get map_connectToShareMarkers;

  /// No description provided for @map_filterNodes.
  ///
  /// In en, this message translates to:
  /// **'Filter Nodes'**
  String get map_filterNodes;

  /// No description provided for @map_nodeTypes.
  ///
  /// In en, this message translates to:
  /// **'Node Types'**
  String get map_nodeTypes;

  /// No description provided for @map_chatNodes.
  ///
  /// In en, this message translates to:
  /// **'Chat Nodes'**
  String get map_chatNodes;

  /// No description provided for @map_repeaters.
  ///
  /// In en, this message translates to:
  /// **'Repeaters'**
  String get map_repeaters;

  /// No description provided for @map_otherNodes.
  ///
  /// In en, this message translates to:
  /// **'Other Nodes'**
  String get map_otherNodes;

  /// No description provided for @map_showOverlaps.
  ///
  /// In en, this message translates to:
  /// **'Repeater Key Overlaps'**
  String get map_showOverlaps;

  /// No description provided for @map_alwaysShowNames.
  ///
  /// In en, this message translates to:
  /// **'Always show names'**
  String get map_alwaysShowNames;

  /// No description provided for @map_keyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Key Prefix'**
  String get map_keyPrefix;

  /// No description provided for @map_filterByKeyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Filter by key prefix'**
  String get map_filterByKeyPrefix;

  /// No description provided for @map_publicKeyPrefix.
  ///
  /// In en, this message translates to:
  /// **'Public key prefix'**
  String get map_publicKeyPrefix;

  /// No description provided for @map_markers.
  ///
  /// In en, this message translates to:
  /// **'Markers'**
  String get map_markers;

  /// No description provided for @map_showSharedMarkers.
  ///
  /// In en, this message translates to:
  /// **'Show shared markers'**
  String get map_showSharedMarkers;

  /// No description provided for @map_showGuessedLocations.
  ///
  /// In en, this message translates to:
  /// **'Show guessed node locations'**
  String get map_showGuessedLocations;

  /// No description provided for @map_showDiscoveryContacts.
  ///
  /// In en, this message translates to:
  /// **'Show Discovery Contacts'**
  String get map_showDiscoveryContacts;

  /// No description provided for @map_guessedLocation.
  ///
  /// In en, this message translates to:
  /// **'Guessed location'**
  String get map_guessedLocation;

  /// No description provided for @map_lastSeenTime.
  ///
  /// In en, this message translates to:
  /// **'Last Seen Time'**
  String get map_lastSeenTime;

  /// No description provided for @map_sharedPin.
  ///
  /// In en, this message translates to:
  /// **'Shared pin'**
  String get map_sharedPin;

  /// No description provided for @map_sharedAt.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get map_sharedAt;

  /// No description provided for @map_joinRoom.
  ///
  /// In en, this message translates to:
  /// **'Join Room'**
  String get map_joinRoom;

  /// No description provided for @map_manageRepeater.
  ///
  /// In en, this message translates to:
  /// **'Manage Repeater'**
  String get map_manageRepeater;

  /// No description provided for @map_tapToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap on nodes to add them to the path.'**
  String get map_tapToAdd;

  /// No description provided for @map_runTrace.
  ///
  /// In en, this message translates to:
  /// **'Run path trace'**
  String get map_runTrace;

  /// No description provided for @map_runTraceWithReturnPath.
  ///
  /// In en, this message translates to:
  /// **'Return back on the same path.'**
  String get map_runTraceWithReturnPath;

  /// No description provided for @map_removeLast.
  ///
  /// In en, this message translates to:
  /// **'Remove Last'**
  String get map_removeLast;

  /// No description provided for @map_pathTraceCancelled.
  ///
  /// In en, this message translates to:
  /// **'Path trace cancelled.'**
  String get map_pathTraceCancelled;

  /// No description provided for @mapCache_title.
  ///
  /// In en, this message translates to:
  /// **'Offline Map Cache'**
  String get mapCache_title;

  /// No description provided for @mapCache_selectAreaFirst.
  ///
  /// In en, this message translates to:
  /// **'Select an area to cache first'**
  String get mapCache_selectAreaFirst;

  /// No description provided for @mapCache_noTilesToDownload.
  ///
  /// In en, this message translates to:
  /// **'No tiles to download for this area'**
  String get mapCache_noTilesToDownload;

  /// No description provided for @mapCache_downloadTilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Download tiles'**
  String get mapCache_downloadTilesTitle;

  /// No description provided for @mapCache_downloadTilesPrompt.
  ///
  /// In en, this message translates to:
  /// **'Download {count} tiles for offline use?'**
  String mapCache_downloadTilesPrompt(int count);

  /// No description provided for @mapCache_downloadAction.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get mapCache_downloadAction;

  /// No description provided for @mapCache_cachedTiles.
  ///
  /// In en, this message translates to:
  /// **'Cached {count} tiles'**
  String mapCache_cachedTiles(int count);

  /// No description provided for @mapCache_cachedTilesWithFailed.
  ///
  /// In en, this message translates to:
  /// **'Cached {downloaded} tiles ({failed} failed)'**
  String mapCache_cachedTilesWithFailed(int downloaded, int failed);

  /// No description provided for @mapCache_clearOfflineCacheTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear offline cache'**
  String get mapCache_clearOfflineCacheTitle;

  /// No description provided for @mapCache_clearOfflineCachePrompt.
  ///
  /// In en, this message translates to:
  /// **'Remove all cached map tiles?'**
  String get mapCache_clearOfflineCachePrompt;

  /// No description provided for @mapCache_offlineCacheCleared.
  ///
  /// In en, this message translates to:
  /// **'Offline cache cleared'**
  String get mapCache_offlineCacheCleared;

  /// No description provided for @mapCache_noAreaSelected.
  ///
  /// In en, this message translates to:
  /// **'No area selected'**
  String get mapCache_noAreaSelected;

  /// No description provided for @mapCache_cacheArea.
  ///
  /// In en, this message translates to:
  /// **'Cache Area'**
  String get mapCache_cacheArea;

  /// No description provided for @mapCache_useCurrentView.
  ///
  /// In en, this message translates to:
  /// **'Use Current View'**
  String get mapCache_useCurrentView;

  /// No description provided for @mapCache_zoomRange.
  ///
  /// In en, this message translates to:
  /// **'Zoom Range'**
  String get mapCache_zoomRange;

  /// No description provided for @mapCache_estimatedTiles.
  ///
  /// In en, this message translates to:
  /// **'Estimated tiles: {count}'**
  String mapCache_estimatedTiles(int count);

  /// No description provided for @mapCache_downloadedTiles.
  ///
  /// In en, this message translates to:
  /// **'Downloaded {completed} / {total}'**
  String mapCache_downloadedTiles(int completed, int total);

  /// No description provided for @mapCache_downloadTilesButton.
  ///
  /// In en, this message translates to:
  /// **'Download Tiles'**
  String get mapCache_downloadTilesButton;

  /// No description provided for @mapCache_clearCacheButton.
  ///
  /// In en, this message translates to:
  /// **'Clear Cache'**
  String get mapCache_clearCacheButton;

  /// No description provided for @mapCache_failedDownloads.
  ///
  /// In en, this message translates to:
  /// **'Failed downloads: {count}'**
  String mapCache_failedDownloads(int count);

  /// No description provided for @mapCache_boundsLabel.
  ///
  /// In en, this message translates to:
  /// **'N {north}, S {south}, E {east}, W {west}'**
  String mapCache_boundsLabel(
    String north,
    String south,
    String east,
    String west,
  );

  /// No description provided for @time_justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get time_justNow;

  /// No description provided for @time_minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String time_minutesAgo(int minutes);

  /// No description provided for @time_hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String time_hoursAgo(int hours);

  /// No description provided for @time_daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String time_daysAgo(int days);

  /// No description provided for @time_hour.
  ///
  /// In en, this message translates to:
  /// **'hour'**
  String get time_hour;

  /// No description provided for @time_hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get time_hours;

  /// No description provided for @time_day.
  ///
  /// In en, this message translates to:
  /// **'day'**
  String get time_day;

  /// No description provided for @time_days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get time_days;

  /// No description provided for @time_week.
  ///
  /// In en, this message translates to:
  /// **'week'**
  String get time_week;

  /// No description provided for @time_weeks.
  ///
  /// In en, this message translates to:
  /// **'weeks'**
  String get time_weeks;

  /// No description provided for @time_month.
  ///
  /// In en, this message translates to:
  /// **'month'**
  String get time_month;

  /// No description provided for @time_months.
  ///
  /// In en, this message translates to:
  /// **'months'**
  String get time_months;

  /// No description provided for @time_minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get time_minutes;

  /// No description provided for @time_allTime.
  ///
  /// In en, this message translates to:
  /// **'All Time'**
  String get time_allTime;

  /// No description provided for @dialog_disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get dialog_disconnect;

  /// No description provided for @dialog_disconnectConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to disconnect from this device?'**
  String get dialog_disconnectConfirm;

  /// No description provided for @login_repeaterLogin.
  ///
  /// In en, this message translates to:
  /// **'Repeater Login'**
  String get login_repeaterLogin;

  /// No description provided for @login_roomLogin.
  ///
  /// In en, this message translates to:
  /// **'Room Server Login'**
  String get login_roomLogin;

  /// No description provided for @login_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get login_password;

  /// No description provided for @login_enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get login_enterPassword;

  /// No description provided for @login_savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get login_savePassword;

  /// No description provided for @login_savePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Password will be stored securely on this device'**
  String get login_savePasswordSubtitle;

  /// No description provided for @login_repeaterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the repeater password for guest or admin access.'**
  String get login_repeaterDescription;

  /// No description provided for @login_roomDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the room password for guest or admin access.'**
  String get login_roomDescription;

  /// No description provided for @login_routing.
  ///
  /// In en, this message translates to:
  /// **'Routing'**
  String get login_routing;

  /// No description provided for @login_routingMode.
  ///
  /// In en, this message translates to:
  /// **'Routing mode'**
  String get login_routingMode;

  /// No description provided for @login_autoUseSavedPath.
  ///
  /// In en, this message translates to:
  /// **'Auto (use saved path)'**
  String get login_autoUseSavedPath;

  /// No description provided for @login_forceFloodMode.
  ///
  /// In en, this message translates to:
  /// **'Force Flood Mode'**
  String get login_forceFloodMode;

  /// No description provided for @login_managePaths.
  ///
  /// In en, this message translates to:
  /// **'Manage Paths'**
  String get login_managePaths;

  /// No description provided for @login_login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login_login;

  /// No description provided for @login_attempt.
  ///
  /// In en, this message translates to:
  /// **'Attempt {current}/{max}'**
  String login_attempt(int current, int max);

  /// No description provided for @login_failed.
  ///
  /// In en, this message translates to:
  /// **'Login failed: {error}'**
  String login_failed(String error);

  /// No description provided for @login_failedMessage.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Either the password is incorrect or the repeater is unreachable.'**
  String get login_failedMessage;

  /// No description provided for @common_reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get common_reload;

  /// No description provided for @common_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get common_clear;

  /// No description provided for @path_currentPath.
  ///
  /// In en, this message translates to:
  /// **'Current path: {path}'**
  String path_currentPath(String path);

  /// No description provided for @path_usingHopsPath.
  ///
  /// In en, this message translates to:
  /// **'Using {count} {count, plural, =1{hop} other{hops}} path'**
  String path_usingHopsPath(int count);

  /// No description provided for @path_enterCustomPath.
  ///
  /// In en, this message translates to:
  /// **'Enter Custom Path'**
  String get path_enterCustomPath;

  /// No description provided for @path_currentPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Current path'**
  String get path_currentPathLabel;

  /// No description provided for @path_suggestedRoute.
  ///
  /// In en, this message translates to:
  /// **'Suggested route (shortest heard)'**
  String get path_suggestedRoute;

  /// No description provided for @path_searchRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Search repeaters'**
  String get path_searchRepeaters;

  /// No description provided for @path_hexPrefixInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter each hop\'s hex prefix, separated by commas.'**
  String get path_hexPrefixInstructions;

  /// No description provided for @path_hexPrefixExample.
  ///
  /// In en, this message translates to:
  /// **'Tap nodes below, or enter each hop\'s hex prefix, comma-separated.'**
  String get path_hexPrefixExample;

  /// No description provided for @path_labelHexPrefixes.
  ///
  /// In en, this message translates to:
  /// **'Path (hex prefixes)'**
  String get path_labelHexPrefixes;

  /// No description provided for @path_helperMaxHops.
  ///
  /// In en, this message translates to:
  /// **'Max 64 hops.'**
  String get path_helperMaxHops;

  /// No description provided for @path_selectFromContacts.
  ///
  /// In en, this message translates to:
  /// **'Or select from contacts:'**
  String get path_selectFromContacts;

  /// No description provided for @path_noRepeatersFound.
  ///
  /// In en, this message translates to:
  /// **'No repeaters or room servers found.'**
  String get path_noRepeatersFound;

  /// No description provided for @path_customPathsRequire.
  ///
  /// In en, this message translates to:
  /// **'Custom paths require intermediate hops that can relay messages.'**
  String get path_customPathsRequire;

  /// No description provided for @path_invalidHexPrefixes.
  ///
  /// In en, this message translates to:
  /// **'Invalid hex prefixes: {prefixes}'**
  String path_invalidHexPrefixes(String prefixes);

  /// No description provided for @path_tooLong.
  ///
  /// In en, this message translates to:
  /// **'Path too long. Maximum 64 hops allowed.'**
  String get path_tooLong;

  /// No description provided for @path_setPath.
  ///
  /// In en, this message translates to:
  /// **'Set Path'**
  String get path_setPath;

  /// No description provided for @repeater_management.
  ///
  /// In en, this message translates to:
  /// **'Repeater Management'**
  String get repeater_management;

  /// No description provided for @room_management.
  ///
  /// In en, this message translates to:
  /// **'Room Server Management'**
  String get room_management;

  /// No description provided for @repeater_guest.
  ///
  /// In en, this message translates to:
  /// **'Repeater Information'**
  String get repeater_guest;

  /// No description provided for @room_guest.
  ///
  /// In en, this message translates to:
  /// **'Room Server Information'**
  String get room_guest;

  /// No description provided for @repeater_managementTools.
  ///
  /// In en, this message translates to:
  /// **'Management Tools'**
  String get repeater_managementTools;

  /// No description provided for @repeater_guestTools.
  ///
  /// In en, this message translates to:
  /// **'Guest Tools'**
  String get repeater_guestTools;

  /// No description provided for @repeater_status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get repeater_status;

  /// No description provided for @repeater_statusSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View repeater status, stats, and neighbors'**
  String get repeater_statusSubtitle;

  /// No description provided for @repeater_telemetry.
  ///
  /// In en, this message translates to:
  /// **'Telemetry'**
  String get repeater_telemetry;

  /// No description provided for @repeater_telemetrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'View telemetry of sensors and system stats'**
  String get repeater_telemetrySubtitle;

  /// No description provided for @repeater_cli.
  ///
  /// In en, this message translates to:
  /// **'CLI'**
  String get repeater_cli;

  /// No description provided for @repeater_cliSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send commands to the repeater'**
  String get repeater_cliSubtitle;

  /// No description provided for @repeater_neighbors.
  ///
  /// In en, this message translates to:
  /// **'Neighbors'**
  String get repeater_neighbors;

  /// No description provided for @repeater_neighborsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View zero hop neighbors.'**
  String get repeater_neighborsSubtitle;

  /// No description provided for @repeater_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get repeater_settings;

  /// No description provided for @repeater_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure repeater parameters'**
  String get repeater_settingsSubtitle;

  /// Repeater setting: auto sync device clock after successful login
  ///
  /// In en, this message translates to:
  /// **'Clock sync after login'**
  String get repeater_clockSyncAfterLogin;

  /// Repeater setting subtitle: describes the clock sync after login behavior
  ///
  /// In en, this message translates to:
  /// **'Automatically send \"clock sync\" after a successful login'**
  String get repeater_clockSyncAfterLoginSubtitle;

  /// No description provided for @repeater_statusTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeater Status'**
  String get repeater_statusTitle;

  /// No description provided for @repeater_routingMode.
  ///
  /// In en, this message translates to:
  /// **'Routing mode'**
  String get repeater_routingMode;

  /// No description provided for @repeater_autoUseSavedPath.
  ///
  /// In en, this message translates to:
  /// **'Auto (use saved path)'**
  String get repeater_autoUseSavedPath;

  /// No description provided for @repeater_forceFloodMode.
  ///
  /// In en, this message translates to:
  /// **'Force Flood Mode'**
  String get repeater_forceFloodMode;

  /// No description provided for @repeater_pathManagement.
  ///
  /// In en, this message translates to:
  /// **'Path management'**
  String get repeater_pathManagement;

  /// No description provided for @repeater_refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get repeater_refresh;

  /// No description provided for @repeater_statusRequestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Status request timed out.'**
  String get repeater_statusRequestTimeout;

  /// No description provided for @repeater_errorLoadingStatus.
  ///
  /// In en, this message translates to:
  /// **'Error loading status: {error}'**
  String repeater_errorLoadingStatus(String error);

  /// No description provided for @repeater_systemInformation.
  ///
  /// In en, this message translates to:
  /// **'System Information'**
  String get repeater_systemInformation;

  /// No description provided for @repeater_battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get repeater_battery;

  /// No description provided for @repeater_clockAtLogin.
  ///
  /// In en, this message translates to:
  /// **'Clock (at login)'**
  String get repeater_clockAtLogin;

  /// No description provided for @repeater_uptime.
  ///
  /// In en, this message translates to:
  /// **'Uptime'**
  String get repeater_uptime;

  /// No description provided for @repeater_queueLength.
  ///
  /// In en, this message translates to:
  /// **'Queue Length'**
  String get repeater_queueLength;

  /// No description provided for @repeater_debugFlags.
  ///
  /// In en, this message translates to:
  /// **'Debug Flags'**
  String get repeater_debugFlags;

  /// No description provided for @repeater_radioStatistics.
  ///
  /// In en, this message translates to:
  /// **'Radio Statistics'**
  String get repeater_radioStatistics;

  /// No description provided for @repeater_lastRssi.
  ///
  /// In en, this message translates to:
  /// **'Last RSSI'**
  String get repeater_lastRssi;

  /// No description provided for @repeater_lastSnr.
  ///
  /// In en, this message translates to:
  /// **'Last SNR'**
  String get repeater_lastSnr;

  /// No description provided for @repeater_noiseFloor.
  ///
  /// In en, this message translates to:
  /// **'Noise Floor'**
  String get repeater_noiseFloor;

  /// No description provided for @repeater_txAirtime.
  ///
  /// In en, this message translates to:
  /// **'TX Airtime'**
  String get repeater_txAirtime;

  /// No description provided for @repeater_rxAirtime.
  ///
  /// In en, this message translates to:
  /// **'RX Airtime'**
  String get repeater_rxAirtime;

  /// No description provided for @repeater_chanUtil.
  ///
  /// In en, this message translates to:
  /// **'Channel Utilization'**
  String get repeater_chanUtil;

  /// No description provided for @repeater_packetStatistics.
  ///
  /// In en, this message translates to:
  /// **'Packet Statistics'**
  String get repeater_packetStatistics;

  /// No description provided for @repeater_sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get repeater_sent;

  /// No description provided for @repeater_received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get repeater_received;

  /// No description provided for @repeater_duplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get repeater_duplicates;

  /// No description provided for @repeater_daysHoursMinsSecs.
  ///
  /// In en, this message translates to:
  /// **'{days} days {hours}h {minutes}m {seconds}s'**
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  );

  /// No description provided for @repeater_packetTxTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}, Flood: {flood}, Direct: {direct}'**
  String repeater_packetTxTotal(int total, String flood, String direct);

  /// No description provided for @repeater_packetRxTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}, Flood: {flood}, Direct: {direct}'**
  String repeater_packetRxTotal(int total, String flood, String direct);

  /// No description provided for @repeater_duplicatesFloodDirect.
  ///
  /// In en, this message translates to:
  /// **'Flood: {flood}, Direct: {direct}'**
  String repeater_duplicatesFloodDirect(String flood, String direct);

  /// No description provided for @repeater_duplicatesTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {total}'**
  String repeater_duplicatesTotal(int total);

  /// No description provided for @repeater_settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeater Settings'**
  String get repeater_settingsTitle;

  /// No description provided for @repeater_basicSettings.
  ///
  /// In en, this message translates to:
  /// **'Basic Settings'**
  String get repeater_basicSettings;

  /// No description provided for @repeater_repeaterName.
  ///
  /// In en, this message translates to:
  /// **'Repeater Name'**
  String get repeater_repeaterName;

  /// No description provided for @repeater_repeaterNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Display name for this repeater'**
  String get repeater_repeaterNameHelper;

  /// No description provided for @repeater_adminPassword.
  ///
  /// In en, this message translates to:
  /// **'Admin Password'**
  String get repeater_adminPassword;

  /// No description provided for @repeater_adminPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Full access password'**
  String get repeater_adminPasswordHelper;

  /// No description provided for @repeater_guestPassword.
  ///
  /// In en, this message translates to:
  /// **'Guest Password'**
  String get repeater_guestPassword;

  /// No description provided for @repeater_guestPasswordHelper.
  ///
  /// In en, this message translates to:
  /// **'Read-only access password'**
  String get repeater_guestPasswordHelper;

  /// No description provided for @repeater_radioSettings.
  ///
  /// In en, this message translates to:
  /// **'Radio Settings'**
  String get repeater_radioSettings;

  /// No description provided for @repeater_frequencyMhz.
  ///
  /// In en, this message translates to:
  /// **'Frequency (MHz)'**
  String get repeater_frequencyMhz;

  /// No description provided for @repeater_frequencyHelper.
  ///
  /// In en, this message translates to:
  /// **'300-2500 MHz'**
  String get repeater_frequencyHelper;

  /// No description provided for @repeater_txPower.
  ///
  /// In en, this message translates to:
  /// **'TX Power'**
  String get repeater_txPower;

  /// No description provided for @repeater_txPowerHelper.
  ///
  /// In en, this message translates to:
  /// **'1-30 dBm'**
  String get repeater_txPowerHelper;

  /// No description provided for @repeater_bandwidth.
  ///
  /// In en, this message translates to:
  /// **'Bandwidth'**
  String get repeater_bandwidth;

  /// No description provided for @repeater_spreadingFactor.
  ///
  /// In en, this message translates to:
  /// **'Spreading Factor'**
  String get repeater_spreadingFactor;

  /// No description provided for @repeater_codingRate.
  ///
  /// In en, this message translates to:
  /// **'Coding Rate'**
  String get repeater_codingRate;

  /// No description provided for @repeater_tempRadio.
  ///
  /// In en, this message translates to:
  /// **'Apply temporarily'**
  String get repeater_tempRadio;

  /// No description provided for @repeater_tempRadioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Uses tempradio: the node switches now and goes back to its saved radio settings after the duration. Nothing is saved on the node.'**
  String get repeater_tempRadioSubtitle;

  /// No description provided for @repeater_tempRadioMinutes.
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get repeater_tempRadioMinutes;

  /// No description provided for @repeater_tempRadioPathHashNote.
  ///
  /// In en, this message translates to:
  /// **'This preset\'s path hash size isn\'t applied with a temporary change: the node can\'t revert it on its own. It stays pending for a normal save.'**
  String get repeater_tempRadioPathHashNote;

  /// No description provided for @repeater_tempRadioMinutesInvalid.
  ///
  /// In en, this message translates to:
  /// **'1 to {max} minutes'**
  String repeater_tempRadioMinutesInvalid(int max);

  /// No description provided for @repeater_locationSettings.
  ///
  /// In en, this message translates to:
  /// **'Location Settings'**
  String get repeater_locationSettings;

  /// No description provided for @repeater_latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get repeater_latitude;

  /// No description provided for @repeater_latitudeHelper.
  ///
  /// In en, this message translates to:
  /// **'Decimal degrees (e.g., 37.7749)'**
  String get repeater_latitudeHelper;

  /// No description provided for @repeater_longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get repeater_longitude;

  /// No description provided for @repeater_longitudeHelper.
  ///
  /// In en, this message translates to:
  /// **'Decimal degrees (e.g., -122.4194)'**
  String get repeater_longitudeHelper;

  /// No description provided for @repeater_features.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get repeater_features;

  /// No description provided for @repeater_packetForwarding.
  ///
  /// In en, this message translates to:
  /// **'Packet Forwarding'**
  String get repeater_packetForwarding;

  /// No description provided for @repeater_packetForwardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable repeater to forward packets'**
  String get repeater_packetForwardingSubtitle;

  /// No description provided for @repeater_guestAccess.
  ///
  /// In en, this message translates to:
  /// **'Guest Access'**
  String get repeater_guestAccess;

  /// No description provided for @repeater_guestAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow read-only guest access'**
  String get repeater_guestAccessSubtitle;

  /// No description provided for @repeater_privacyMode.
  ///
  /// In en, this message translates to:
  /// **'Privacy Mode'**
  String get repeater_privacyMode;

  /// No description provided for @repeater_privacyModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide name/location in advertisements'**
  String get repeater_privacyModeSubtitle;

  /// No description provided for @repeater_advertisementSettings.
  ///
  /// In en, this message translates to:
  /// **'Advertisement Settings'**
  String get repeater_advertisementSettings;

  /// No description provided for @repeater_localAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Local Advertisement Interval'**
  String get repeater_localAdvertInterval;

  /// No description provided for @repeater_localAdvertIntervalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String repeater_localAdvertIntervalMinutes(int minutes);

  /// No description provided for @repeater_floodAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Flood Advertisement Interval'**
  String get repeater_floodAdvertInterval;

  /// No description provided for @repeater_floodAdvertIntervalHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours'**
  String repeater_floodAdvertIntervalHours(int hours);

  /// No description provided for @repeater_encryptedAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Encrypted Advertisement Interval'**
  String get repeater_encryptedAdvertInterval;

  /// No description provided for @repeater_dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get repeater_dangerZone;

  /// No description provided for @repeater_rebootRepeater.
  ///
  /// In en, this message translates to:
  /// **'Reboot Repeater'**
  String get repeater_rebootRepeater;

  /// No description provided for @repeater_rebootRepeaterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restart the repeater device'**
  String get repeater_rebootRepeaterSubtitle;

  /// No description provided for @repeater_rebootRepeaterConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reboot this repeater?'**
  String get repeater_rebootRepeaterConfirm;

  /// No description provided for @repeater_regenerateIdentityKey.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Identity Key'**
  String get repeater_regenerateIdentityKey;

  /// No description provided for @repeater_regenerateIdentityKeySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate new public/private key pair'**
  String get repeater_regenerateIdentityKeySubtitle;

  /// No description provided for @repeater_regenerateIdentityKeyConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will generate a new identity for the repeater. Continue?'**
  String get repeater_regenerateIdentityKeyConfirm;

  /// No description provided for @repeater_eraseFileSystem.
  ///
  /// In en, this message translates to:
  /// **'Erase File System'**
  String get repeater_eraseFileSystem;

  /// No description provided for @repeater_eraseFileSystemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Format the repeater file system'**
  String get repeater_eraseFileSystemSubtitle;

  /// No description provided for @repeater_eraseFileSystemConfirm.
  ///
  /// In en, this message translates to:
  /// **'WARNING: This will erase all data on the repeater. This cannot be undone!'**
  String get repeater_eraseFileSystemConfirm;

  /// No description provided for @repeater_eraseSerialOnly.
  ///
  /// In en, this message translates to:
  /// **'Erase is only available over serial console.'**
  String get repeater_eraseSerialOnly;

  /// No description provided for @repeater_commandSent.
  ///
  /// In en, this message translates to:
  /// **'Command sent: {command}'**
  String repeater_commandSent(String command);

  /// No description provided for @repeater_errorSendingCommand.
  ///
  /// In en, this message translates to:
  /// **'Error sending command: {error}'**
  String repeater_errorSendingCommand(String error);

  /// No description provided for @repeater_confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get repeater_confirm;

  /// No description provided for @repeater_settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved successfully'**
  String get repeater_settingsSaved;

  /// No description provided for @repeater_rxGain.
  ///
  /// In en, this message translates to:
  /// **'Boosted RX gain'**
  String get repeater_rxGain;

  /// No description provided for @repeater_rxGainHelper.
  ///
  /// In en, this message translates to:
  /// **'Higher sensitivity, more current draw (SX1262/SX1268 only)'**
  String get repeater_rxGainHelper;

  /// No description provided for @repeater_refreshRxGain.
  ///
  /// In en, this message translates to:
  /// **'Refresh boosted RX gain'**
  String get repeater_refreshRxGain;

  /// No description provided for @repeater_multiAcks.
  ///
  /// In en, this message translates to:
  /// **'Multi-ACKs'**
  String get repeater_multiAcks;

  /// No description provided for @repeater_multiAcksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge messages over multiple paths for better delivery'**
  String get repeater_multiAcksSubtitle;

  /// No description provided for @repeater_refreshMultiAcks.
  ///
  /// In en, this message translates to:
  /// **'Refresh multi-ACKs'**
  String get repeater_refreshMultiAcks;

  /// No description provided for @repeater_networkHealth.
  ///
  /// In en, this message translates to:
  /// **'Network health'**
  String get repeater_networkHealth;

  /// No description provided for @repeater_loopDetect.
  ///
  /// In en, this message translates to:
  /// **'Loop detection'**
  String get repeater_loopDetect;

  /// No description provided for @repeater_loopDetectHelper.
  ///
  /// In en, this message translates to:
  /// **'Drop flood packets that look like routing loops'**
  String get repeater_loopDetectHelper;

  /// No description provided for @repeater_loopDetectOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get repeater_loopDetectOff;

  /// No description provided for @repeater_loopDetectMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get repeater_loopDetectMinimal;

  /// No description provided for @repeater_loopDetectModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get repeater_loopDetectModerate;

  /// No description provided for @repeater_loopDetectStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict'**
  String get repeater_loopDetectStrict;

  /// No description provided for @repeater_dutyCycle.
  ///
  /// In en, this message translates to:
  /// **'Duty cycle'**
  String get repeater_dutyCycle;

  /// No description provided for @repeater_dutyCycleHelper.
  ///
  /// In en, this message translates to:
  /// **'Maximum percentage of airtime'**
  String get repeater_dutyCycleHelper;

  /// No description provided for @repeater_dutyCyclePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String repeater_dutyCyclePercent(int percent);

  /// No description provided for @repeater_ownerInfo.
  ///
  /// In en, this message translates to:
  /// **'Operator info'**
  String get repeater_ownerInfo;

  /// No description provided for @repeater_ownerInfoHelper.
  ///
  /// In en, this message translates to:
  /// **'Public metadata for this repeater'**
  String get repeater_ownerInfoHelper;

  /// No description provided for @repeater_refreshOwnerInfo.
  ///
  /// In en, this message translates to:
  /// **'Refresh operator info'**
  String get repeater_refreshOwnerInfo;

  /// No description provided for @repeater_floodMax.
  ///
  /// In en, this message translates to:
  /// **'Flood max hops'**
  String get repeater_floodMax;

  /// No description provided for @repeater_floodMaxHelper.
  ///
  /// In en, this message translates to:
  /// **'Maximum hops a flood packet may travel (0-64)'**
  String get repeater_floodMaxHelper;

  /// No description provided for @repeater_advancedSettings.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get repeater_advancedSettings;

  /// No description provided for @repeater_advancedSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tuning knobs for experienced operators'**
  String get repeater_advancedSettingsSubtitle;

  /// No description provided for @repeater_pathHashMode.
  ///
  /// In en, this message translates to:
  /// **'Path hash mode'**
  String get repeater_pathHashMode;

  /// No description provided for @repeater_pathHashModeHelper.
  ///
  /// In en, this message translates to:
  /// **'Bytes used to encode this repeater\'s ID in flood path/loop-detect tags. 0=1 byte (256 IDs, up to 64 hops), 1=2 bytes (65K IDs, up to 32 hops), 2=3 bytes (16M IDs, up to 21 hops). v1.13 and older firmware drops multi-byte paths. Only raise once your network is on v1.14+.'**
  String get repeater_pathHashModeHelper;

  /// No description provided for @repeater_txDelay.
  ///
  /// In en, this message translates to:
  /// **'Flood TX delay'**
  String get repeater_txDelay;

  /// No description provided for @repeater_txDelayHelper.
  ///
  /// In en, this message translates to:
  /// **'Retransmit spacing for flood traffic, as a multiplier of the packet\'s airtime (0-2, default 0.5). Higher = fewer collisions but slower delivery.'**
  String get repeater_txDelayHelper;

  /// No description provided for @repeater_directTxDelay.
  ///
  /// In en, this message translates to:
  /// **'Direct TX delay'**
  String get repeater_directTxDelay;

  /// No description provided for @repeater_directTxDelayHelper.
  ///
  /// In en, this message translates to:
  /// **'Retransmit spacing for direct (non-flood) traffic, as a multiplier of the packet\'s airtime (0-2, default 0.3).'**
  String get repeater_directTxDelayHelper;

  /// No description provided for @repeater_intThresh.
  ///
  /// In en, this message translates to:
  /// **'Interference threshold'**
  String get repeater_intThresh;

  /// No description provided for @repeater_intThreshHelper.
  ///
  /// In en, this message translates to:
  /// **'Threshold passed to the radio\'s noise-floor calibration so it rejects interference above this level. 0 disables. Only raise if you see RX errors in a noisy band.'**
  String get repeater_intThreshHelper;

  /// No description provided for @repeater_agcResetInterval.
  ///
  /// In en, this message translates to:
  /// **'AGC reset interval'**
  String get repeater_agcResetInterval;

  /// No description provided for @repeater_agcResetIntervalHelper.
  ///
  /// In en, this message translates to:
  /// **'How often to reset the radio\'s automatic gain control to recover from a stuck gain state. Seconds, snapped down to a multiple of 4. 0 disables periodic resets.'**
  String get repeater_agcResetIntervalHelper;

  /// No description provided for @repeater_actionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get repeater_actionsTitle;

  /// No description provided for @repeater_sendAdvert.
  ///
  /// In en, this message translates to:
  /// **'Send flood advert'**
  String get repeater_sendAdvert;

  /// No description provided for @repeater_sendAdvertSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Broadcast a flood advert through the network'**
  String get repeater_sendAdvertSubtitle;

  /// No description provided for @repeater_sendAdvertZeroHop.
  ///
  /// In en, this message translates to:
  /// **'Send zero-hop advert'**
  String get repeater_sendAdvertZeroHop;

  /// No description provided for @repeater_sendAdvertZeroHopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Broadcast a one-hop advert (no relays)'**
  String get repeater_sendAdvertZeroHopSubtitle;

  /// No description provided for @repeater_clockSync.
  ///
  /// In en, this message translates to:
  /// **'Sync clock now'**
  String get repeater_clockSync;

  /// No description provided for @repeater_clockSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Push your phone\'s time to the repeater'**
  String get repeater_clockSyncSubtitle;

  /// No description provided for @repeater_actionSucceeded.
  ///
  /// In en, this message translates to:
  /// **'{action} succeeded'**
  String repeater_actionSucceeded(String action);

  /// No description provided for @repeater_actionFailed.
  ///
  /// In en, this message translates to:
  /// **'{action} failed: {error}'**
  String repeater_actionFailed(String action, String error);

  /// No description provided for @repeater_settingsSavedRebootNeeded.
  ///
  /// In en, this message translates to:
  /// **'Settings saved. Reboot the repeater to apply'**
  String get repeater_settingsSavedRebootNeeded;

  /// No description provided for @repeater_settingsPartialFailure.
  ///
  /// In en, this message translates to:
  /// **'Some settings failed: {failures}'**
  String repeater_settingsPartialFailure(String failures);

  /// No description provided for @repeater_errorSavingSettings.
  ///
  /// In en, this message translates to:
  /// **'Error saving settings: {error}'**
  String repeater_errorSavingSettings(String error);

  /// No description provided for @repeater_refreshBasicSettings.
  ///
  /// In en, this message translates to:
  /// **'Refresh Basic Settings'**
  String get repeater_refreshBasicSettings;

  /// No description provided for @repeater_refreshRadioSettings.
  ///
  /// In en, this message translates to:
  /// **'Refresh Radio Settings'**
  String get repeater_refreshRadioSettings;

  /// No description provided for @repeater_refreshTxPower.
  ///
  /// In en, this message translates to:
  /// **'Refresh TX power'**
  String get repeater_refreshTxPower;

  /// No description provided for @repeater_refreshPacketForwarding.
  ///
  /// In en, this message translates to:
  /// **'Refresh Packet Forwarding'**
  String get repeater_refreshPacketForwarding;

  /// No description provided for @repeater_refreshGuestAccess.
  ///
  /// In en, this message translates to:
  /// **'Refresh Guest Access'**
  String get repeater_refreshGuestAccess;

  /// No description provided for @repeater_refreshPrivacyMode.
  ///
  /// In en, this message translates to:
  /// **'Refresh Privacy Mode'**
  String get repeater_refreshPrivacyMode;

  /// No description provided for @repeater_refreshed.
  ///
  /// In en, this message translates to:
  /// **'{label} refreshed'**
  String repeater_refreshed(String label);

  /// No description provided for @repeater_errorRefreshing.
  ///
  /// In en, this message translates to:
  /// **'Error refreshing {label}'**
  String repeater_errorRefreshing(String label);

  /// No description provided for @repeater_cliTitle.
  ///
  /// In en, this message translates to:
  /// **'Repeater CLI'**
  String get repeater_cliTitle;

  /// No description provided for @repeater_debugNextCommand.
  ///
  /// In en, this message translates to:
  /// **'Debug Next Command'**
  String get repeater_debugNextCommand;

  /// No description provided for @repeater_commandHelp.
  ///
  /// In en, this message translates to:
  /// **'Command Help'**
  String get repeater_commandHelp;

  /// No description provided for @repeater_clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get repeater_clearHistory;

  /// No description provided for @repeater_noCommandsSent.
  ///
  /// In en, this message translates to:
  /// **'No commands sent yet'**
  String get repeater_noCommandsSent;

  /// No description provided for @repeater_typeCommandOrUseQuick.
  ///
  /// In en, this message translates to:
  /// **'Type a command below or use quick commands'**
  String get repeater_typeCommandOrUseQuick;

  /// No description provided for @repeater_enterCommandHint.
  ///
  /// In en, this message translates to:
  /// **'Enter command...'**
  String get repeater_enterCommandHint;

  /// No description provided for @repeater_previousCommand.
  ///
  /// In en, this message translates to:
  /// **'Previous command'**
  String get repeater_previousCommand;

  /// No description provided for @repeater_nextCommand.
  ///
  /// In en, this message translates to:
  /// **'Next command'**
  String get repeater_nextCommand;

  /// No description provided for @repeater_enterCommandFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter a command first'**
  String get repeater_enterCommandFirst;

  /// No description provided for @repeater_cliCommandFrameTitle.
  ///
  /// In en, this message translates to:
  /// **'CLI Command Frame'**
  String get repeater_cliCommandFrameTitle;

  /// No description provided for @repeater_cliCommandError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String repeater_cliCommandError(String error);

  /// No description provided for @repeater_cliCommandTimeout.
  ///
  /// In en, this message translates to:
  /// **'Command timed out after {seconds} seconds'**
  String repeater_cliCommandTimeout(String seconds);

  /// No description provided for @repeater_cliQuickGetName.
  ///
  /// In en, this message translates to:
  /// **'Get Name'**
  String get repeater_cliQuickGetName;

  /// No description provided for @repeater_cliQuickGetRadio.
  ///
  /// In en, this message translates to:
  /// **'Get Radio'**
  String get repeater_cliQuickGetRadio;

  /// No description provided for @repeater_cliQuickGetTx.
  ///
  /// In en, this message translates to:
  /// **'Get TX'**
  String get repeater_cliQuickGetTx;

  /// No description provided for @repeater_cliQuickNeighbors.
  ///
  /// In en, this message translates to:
  /// **'Neighbors'**
  String get repeater_cliQuickNeighbors;

  /// No description provided for @repeater_cliQuickVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get repeater_cliQuickVersion;

  /// No description provided for @repeater_cliQuickAdvertise.
  ///
  /// In en, this message translates to:
  /// **'Advertise'**
  String get repeater_cliQuickAdvertise;

  /// No description provided for @repeater_cliQuickClock.
  ///
  /// In en, this message translates to:
  /// **'Clock'**
  String get repeater_cliQuickClock;

  /// No description provided for @repeater_cliQuickClockSync.
  ///
  /// In en, this message translates to:
  /// **'Clock Sync'**
  String get repeater_cliQuickClockSync;

  /// No description provided for @repeater_cliQuickDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Discover Neighbors'**
  String get repeater_cliQuickDiscovery;

  /// No description provided for @repeater_cliHelpAdvert.
  ///
  /// In en, this message translates to:
  /// **'Sends an advertisement packet'**
  String get repeater_cliHelpAdvert;

  /// No description provided for @repeater_cliHelpReboot.
  ///
  /// In en, this message translates to:
  /// **'Reboots the device. (note, you\'ll prob get \'Timeout\' which is normal)'**
  String get repeater_cliHelpReboot;

  /// No description provided for @repeater_cliHelpClock.
  ///
  /// In en, this message translates to:
  /// **'Displays current time per device\'s clock.'**
  String get repeater_cliHelpClock;

  /// No description provided for @repeater_cliHelpPassword.
  ///
  /// In en, this message translates to:
  /// **'Sets a new admin password for the device.'**
  String get repeater_cliHelpPassword;

  /// No description provided for @repeater_cliHelpVersion.
  ///
  /// In en, this message translates to:
  /// **'Shows the device version and firmware build date.'**
  String get repeater_cliHelpVersion;

  /// No description provided for @repeater_cliHelpClearStats.
  ///
  /// In en, this message translates to:
  /// **'Resets various stats counters to zero.'**
  String get repeater_cliHelpClearStats;

  /// No description provided for @repeater_cliHelpSetAf.
  ///
  /// In en, this message translates to:
  /// **'Sets the air-time-factor.'**
  String get repeater_cliHelpSetAf;

  /// No description provided for @repeater_cliHelpSetTx.
  ///
  /// In en, this message translates to:
  /// **'Sets LoRa transmit power in dBm. (reboot to apply)'**
  String get repeater_cliHelpSetTx;

  /// No description provided for @repeater_cliHelpSetRepeat.
  ///
  /// In en, this message translates to:
  /// **'Enables or disables the repeater role for this node.'**
  String get repeater_cliHelpSetRepeat;

  /// No description provided for @repeater_cliHelpSetAllowReadOnly.
  ///
  /// In en, this message translates to:
  /// **'(Room server) If \'on\', then login in blank password will be allowed, but cannot Post to room. (just read only)'**
  String get repeater_cliHelpSetAllowReadOnly;

  /// No description provided for @repeater_cliHelpSetFloodMax.
  ///
  /// In en, this message translates to:
  /// **'Sets the maximum number of hops of inbound flood packet (if >= max, packet is not forwarded)'**
  String get repeater_cliHelpSetFloodMax;

  /// No description provided for @repeater_cliHelpSetIntThresh.
  ///
  /// In en, this message translates to:
  /// **'Sets the Interference Threshold (in DB). Default is 14. Set to 0 to disable channel interference detection.'**
  String get repeater_cliHelpSetIntThresh;

  /// No description provided for @repeater_cliHelpSetAgcResetInterval.
  ///
  /// In en, this message translates to:
  /// **'Sets the interval to reset the Auto Gain Controller. Set to 0 to disable.'**
  String get repeater_cliHelpSetAgcResetInterval;

  /// No description provided for @repeater_cliHelpSetMultiAcks.
  ///
  /// In en, this message translates to:
  /// **'Enables or disables the \'double ACKs\' feature.'**
  String get repeater_cliHelpSetMultiAcks;

  /// No description provided for @repeater_cliHelpSetAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Sets the timer interval in minutes to send a local (zero-hop) advertisement packet. Set to 0 to disable.'**
  String get repeater_cliHelpSetAdvertInterval;

  /// No description provided for @repeater_cliHelpSetFloodAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Sets the timer interval in hours to send a flood advertisement packet. Set to 0 to disable.'**
  String get repeater_cliHelpSetFloodAdvertInterval;

  /// No description provided for @repeater_cliHelpSetGuestPassword.
  ///
  /// In en, this message translates to:
  /// **'Sets/updates the guest password. (for repeaters, guest logins can send the \"Get Stats\" request)'**
  String get repeater_cliHelpSetGuestPassword;

  /// No description provided for @repeater_cliHelpSetName.
  ///
  /// In en, this message translates to:
  /// **'Sets the advertisement name.'**
  String get repeater_cliHelpSetName;

  /// No description provided for @repeater_cliHelpSetLat.
  ///
  /// In en, this message translates to:
  /// **'Sets the advertisement map latitude. (decimal degrees)'**
  String get repeater_cliHelpSetLat;

  /// No description provided for @repeater_cliHelpSetLon.
  ///
  /// In en, this message translates to:
  /// **'Sets the advertisement map longitude. (decimal degrees)'**
  String get repeater_cliHelpSetLon;

  /// No description provided for @repeater_cliHelpSetRadio.
  ///
  /// In en, this message translates to:
  /// **'Sets completely new radio params, and saves to preferences. Requires a \"reboot\" command to apply.'**
  String get repeater_cliHelpSetRadio;

  /// No description provided for @repeater_cliHelpSetRxDelay.
  ///
  /// In en, this message translates to:
  /// **'Sets (experimental) base (must be > 1 for effect) for applying slight delay to received packets, based on signal strength/score. Set to 0 to disable.'**
  String get repeater_cliHelpSetRxDelay;

  /// No description provided for @repeater_cliHelpSetTxDelay.
  ///
  /// In en, this message translates to:
  /// **'Sets a factor multiplied with time-on-air for a flood-mode packet and with a randomized slot system, to delay its forwarding. (to decrease likelihood of collisions)'**
  String get repeater_cliHelpSetTxDelay;

  /// No description provided for @repeater_cliHelpSetDirectTxDelay.
  ///
  /// In en, this message translates to:
  /// **'Same as txdelay, but for applying a random delay to the forwarding of direct-mode packets.'**
  String get repeater_cliHelpSetDirectTxDelay;

  /// No description provided for @repeater_cliHelpSetBridgeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable/Disable bridge.'**
  String get repeater_cliHelpSetBridgeEnabled;

  /// No description provided for @repeater_cliHelpSetBridgeDelay.
  ///
  /// In en, this message translates to:
  /// **'Set delay before retransmitting packets.'**
  String get repeater_cliHelpSetBridgeDelay;

  /// No description provided for @repeater_cliHelpSetBridgeSource.
  ///
  /// In en, this message translates to:
  /// **'Choose wether the bridge will retransmit received packets or transmitted packets.'**
  String get repeater_cliHelpSetBridgeSource;

  /// No description provided for @repeater_cliHelpSetBridgeBaud.
  ///
  /// In en, this message translates to:
  /// **'Set serial link baudrate for rs232 bridges.'**
  String get repeater_cliHelpSetBridgeBaud;

  /// No description provided for @repeater_cliHelpSetBridgeSecret.
  ///
  /// In en, this message translates to:
  /// **'Set bridge secret for espnow bridges.'**
  String get repeater_cliHelpSetBridgeSecret;

  /// No description provided for @repeater_cliHelpSetAdcMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Sets custom factor to adjust reported battery voltage (only supported on select boards).'**
  String get repeater_cliHelpSetAdcMultiplier;

  /// No description provided for @repeater_cliHelpTempRadio.
  ///
  /// In en, this message translates to:
  /// **'Sets temporary radio params for the given number of minutes, reverting to original radio params afterward. (does NOT save to preferences).'**
  String get repeater_cliHelpTempRadio;

  /// No description provided for @repeater_cliHelpSetPerm.
  ///
  /// In en, this message translates to:
  /// **'Modifies the ACL. Removes matching entry (by pubkey prefix) if \"permissions\" is zero. Adds new entry if pubkey-hex is full length and is not currently in ACL. Updates entry by matching pubkey prefix. Permission bits vary per firmware role, but low 2 bits are: 0 (Guest), 1 (Read only), 2 (Read write), 3 (Admin)'**
  String get repeater_cliHelpSetPerm;

  /// No description provided for @repeater_cliHelpGetBridgeType.
  ///
  /// In en, this message translates to:
  /// **'Gets bridge type none, rs232, espnow'**
  String get repeater_cliHelpGetBridgeType;

  /// No description provided for @repeater_cliHelpLogStart.
  ///
  /// In en, this message translates to:
  /// **'Starts packet logging to file system.'**
  String get repeater_cliHelpLogStart;

  /// No description provided for @repeater_cliHelpLogStop.
  ///
  /// In en, this message translates to:
  /// **'Stops packet logging to file system.'**
  String get repeater_cliHelpLogStop;

  /// No description provided for @repeater_cliHelpLogErase.
  ///
  /// In en, this message translates to:
  /// **'Erases the packet logs from file system.'**
  String get repeater_cliHelpLogErase;

  /// No description provided for @repeater_cliHelpNeighbors.
  ///
  /// In en, this message translates to:
  /// **'Shows a list of other repeater nodes heard via zero-hop adverts. Each line is id-prefix-hex:timestamp:snr-times-4'**
  String get repeater_cliHelpNeighbors;

  /// No description provided for @repeater_cliHelpNeighborRemove.
  ///
  /// In en, this message translates to:
  /// **'Removes first matching entry (by pubkey prefix (hex)), from neighbors list.'**
  String get repeater_cliHelpNeighborRemove;

  /// No description provided for @repeater_cliHelpRegion.
  ///
  /// In en, this message translates to:
  /// **'(serial only) Lists all defined regions and current flood permissions.'**
  String get repeater_cliHelpRegion;

  /// No description provided for @repeater_cliHelpRegionLoad.
  ///
  /// In en, this message translates to:
  /// **'NOTE: this is a special multi-command invocation. Each subsequent command is a region name (indented with spaces to indicate parent hierarchy, with one space at minimum). Terminated by sending a blank line/command.'**
  String get repeater_cliHelpRegionLoad;

  /// No description provided for @repeater_cliHelpRegionGet.
  ///
  /// In en, this message translates to:
  /// **'Searches for region with given name prefix (or \"*\" for the global scope). Replies with \"-> region-name (parent-name) \'F\'\"'**
  String get repeater_cliHelpRegionGet;

  /// No description provided for @repeater_cliHelpRegionPut.
  ///
  /// In en, this message translates to:
  /// **'Adds or updates a region definition with given name.'**
  String get repeater_cliHelpRegionPut;

  /// No description provided for @repeater_cliHelpRegionRemove.
  ///
  /// In en, this message translates to:
  /// **'Removes a region definition with given name. (must match exactly, and have no child regions)'**
  String get repeater_cliHelpRegionRemove;

  /// No description provided for @repeater_cliHelpRegionAllowf.
  ///
  /// In en, this message translates to:
  /// **'Sets the \'F\'lood permission for the given region. (\'*\' for the global/legacy scope)'**
  String get repeater_cliHelpRegionAllowf;

  /// No description provided for @repeater_cliHelpRegionDenyf.
  ///
  /// In en, this message translates to:
  /// **'Removes the \'F\'lood permission for the given region. (NOTE: at this stage NOT advised to use this on the global/legacy scope!!)'**
  String get repeater_cliHelpRegionDenyf;

  /// No description provided for @repeater_cliHelpRegionHome.
  ///
  /// In en, this message translates to:
  /// **'Replies with the current \'home\' region. (Note applied anywhere yet, reserved for future)'**
  String get repeater_cliHelpRegionHome;

  /// No description provided for @repeater_cliHelpRegionHomeSet.
  ///
  /// In en, this message translates to:
  /// **'Sets the \'home\' region.'**
  String get repeater_cliHelpRegionHomeSet;

  /// No description provided for @repeater_cliHelpRegionSave.
  ///
  /// In en, this message translates to:
  /// **'Persists the region list/map to storage.'**
  String get repeater_cliHelpRegionSave;

  /// No description provided for @repeater_cliHelpGps.
  ///
  /// In en, this message translates to:
  /// **'Gives status of gps. When gps is off, it replies only off, if on it replies with on, status, fix, sat count'**
  String get repeater_cliHelpGps;

  /// No description provided for @repeater_cliHelpGpsOnOff.
  ///
  /// In en, this message translates to:
  /// **'Toggles gps power state.'**
  String get repeater_cliHelpGpsOnOff;

  /// No description provided for @repeater_cliHelpGpsSync.
  ///
  /// In en, this message translates to:
  /// **'Syncs node time with gps clock.'**
  String get repeater_cliHelpGpsSync;

  /// No description provided for @repeater_cliHelpGpsSetLoc.
  ///
  /// In en, this message translates to:
  /// **'Sets node\'s position to gps coordinates and save preferences.'**
  String get repeater_cliHelpGpsSetLoc;

  /// No description provided for @repeater_cliHelpGpsAdvert.
  ///
  /// In en, this message translates to:
  /// **'Gives location advert configuration of the node:\n- none: don\'t include location in adverts\n- share: share gps location (from SensorManager)\n- prefs: advert the location stored in preferences'**
  String get repeater_cliHelpGpsAdvert;

  /// No description provided for @repeater_cliHelpGpsAdvertSet.
  ///
  /// In en, this message translates to:
  /// **'Sets location advert configuration.'**
  String get repeater_cliHelpGpsAdvertSet;

  /// No description provided for @repeater_commandsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Commands List'**
  String get repeater_commandsListTitle;

  /// No description provided for @repeater_commandsListNote.
  ///
  /// In en, this message translates to:
  /// **'NOTE: for the various \"set ...\" commands, there is also a \"get ...\" command.'**
  String get repeater_commandsListNote;

  /// No description provided for @repeater_general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get repeater_general;

  /// No description provided for @repeater_settingsCategory.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get repeater_settingsCategory;

  /// No description provided for @repeater_bridge.
  ///
  /// In en, this message translates to:
  /// **'Bridge'**
  String get repeater_bridge;

  /// No description provided for @repeater_logging.
  ///
  /// In en, this message translates to:
  /// **'Logging'**
  String get repeater_logging;

  /// No description provided for @repeater_neighborsRepeaterOnly.
  ///
  /// In en, this message translates to:
  /// **'Neighbors (Repeater only)'**
  String get repeater_neighborsRepeaterOnly;

  /// No description provided for @repeater_regionManagementRepeaterOnly.
  ///
  /// In en, this message translates to:
  /// **'Region Management (Repeater only)'**
  String get repeater_regionManagementRepeaterOnly;

  /// No description provided for @repeater_regionNote.
  ///
  /// In en, this message translates to:
  /// **'Region commands have been introduced to manage region definitions and permissions.'**
  String get repeater_regionNote;

  /// No description provided for @repeater_gpsManagement.
  ///
  /// In en, this message translates to:
  /// **'GPS Management'**
  String get repeater_gpsManagement;

  /// No description provided for @repeater_gpsNote.
  ///
  /// In en, this message translates to:
  /// **'gps command has been introduced to manage location related topics.'**
  String get repeater_gpsNote;

  /// No description provided for @repeater_getCategory.
  ///
  /// In en, this message translates to:
  /// **'Get Values'**
  String get repeater_getCategory;

  /// No description provided for @repeater_powerMgmt.
  ///
  /// In en, this message translates to:
  /// **'Power Management'**
  String get repeater_powerMgmt;

  /// No description provided for @repeater_sensors.
  ///
  /// In en, this message translates to:
  /// **'Sensors'**
  String get repeater_sensors;

  /// No description provided for @repeater_cliHelpPowerOff.
  ///
  /// In en, this message translates to:
  /// **'Powers the device off. (no response expected)'**
  String get repeater_cliHelpPowerOff;

  /// No description provided for @repeater_cliHelpClkReboot.
  ///
  /// In en, this message translates to:
  /// **'Resets the clock to a known epoch and reboots the device.'**
  String get repeater_cliHelpClkReboot;

  /// No description provided for @repeater_cliHelpAdvertZeroHop.
  ///
  /// In en, this message translates to:
  /// **'Sends a zero-hop advertisement (immediate neighbors only).'**
  String get repeater_cliHelpAdvertZeroHop;

  /// No description provided for @repeater_cliHelpStartOta.
  ///
  /// In en, this message translates to:
  /// **'Starts an over-the-air firmware update on supported boards.'**
  String get repeater_cliHelpStartOta;

  /// No description provided for @repeater_cliHelpTime.
  ///
  /// In en, this message translates to:
  /// **'Sets the device clock to the given Unix epoch seconds. Clock cannot move backwards.'**
  String get repeater_cliHelpTime;

  /// No description provided for @repeater_cliHelpBoard.
  ///
  /// In en, this message translates to:
  /// **'Shows the board manufacturer / hardware identifier.'**
  String get repeater_cliHelpBoard;

  /// No description provided for @repeater_cliHelpDiscoverNeighbors.
  ///
  /// In en, this message translates to:
  /// **'Sends a node-discovery request to nearby neighbors. (Repeater only)'**
  String get repeater_cliHelpDiscoverNeighbors;

  /// No description provided for @repeater_cliHelpPowersaving.
  ///
  /// In en, this message translates to:
  /// **'Shows whether powersaving mode is on or off.'**
  String get repeater_cliHelpPowersaving;

  /// No description provided for @repeater_cliHelpPowersavingOnOff.
  ///
  /// In en, this message translates to:
  /// **'Enables or disables powersaving mode (where supported).'**
  String get repeater_cliHelpPowersavingOnOff;

  /// No description provided for @repeater_cliHelpErase.
  ///
  /// In en, this message translates to:
  /// **'(Serial only) Formats the device file system. Wipes all settings and contacts.'**
  String get repeater_cliHelpErase;

  /// No description provided for @repeater_cliHelpSetDutyCycle.
  ///
  /// In en, this message translates to:
  /// **'Sets the maximum allowed transmit duty cycle as a percentage (1-100). Internally adjusts the airtime factor.'**
  String get repeater_cliHelpSetDutyCycle;

  /// No description provided for @repeater_cliHelpSetPrvKey.
  ///
  /// In en, this message translates to:
  /// **'(Serial only) Replaces the device identity private key. Reboot required to apply. Generates a new public key.'**
  String get repeater_cliHelpSetPrvKey;

  /// No description provided for @repeater_cliHelpSetRadioRxGain.
  ///
  /// In en, this message translates to:
  /// **'(SX126x only) Toggles boosted RX gain for improved sensitivity at higher current draw.'**
  String get repeater_cliHelpSetRadioRxGain;

  /// No description provided for @repeater_cliHelpSetOwnerInfo.
  ///
  /// In en, this message translates to:
  /// **'Sets the owner contact info string included in adverts. Use \'|\' for newlines.'**
  String get repeater_cliHelpSetOwnerInfo;

  /// No description provided for @repeater_cliHelpSetPathHashMode.
  ///
  /// In en, this message translates to:
  /// **'Sets the path-hash mode. 0 = legacy, 1 = standard, 2 = strict. Affects how routing paths are matched.'**
  String get repeater_cliHelpSetPathHashMode;

  /// No description provided for @repeater_cliHelpSetLoopDetect.
  ///
  /// In en, this message translates to:
  /// **'Sets the routing loop-detection sensitivity: off, minimal, moderate, or strict.'**
  String get repeater_cliHelpSetLoopDetect;

  /// No description provided for @repeater_cliHelpSetFreq.
  ///
  /// In en, this message translates to:
  /// **'(Serial only) Quickly sets just the frequency. Reboot required. Prefer \"set radio\" for full radio params.'**
  String get repeater_cliHelpSetFreq;

  /// No description provided for @repeater_cliHelpSetBridgeChannel.
  ///
  /// In en, this message translates to:
  /// **'(ESPNow bridge only) Sets the WiFi channel (1-14) used by the bridge.'**
  String get repeater_cliHelpSetBridgeChannel;

  /// No description provided for @repeater_cliHelpGetName.
  ///
  /// In en, this message translates to:
  /// **'Shows the configured node name.'**
  String get repeater_cliHelpGetName;

  /// No description provided for @repeater_cliHelpGetRole.
  ///
  /// In en, this message translates to:
  /// **'Shows the firmware role (Repeater, Room Server, etc.).'**
  String get repeater_cliHelpGetRole;

  /// No description provided for @repeater_cliHelpGetPublicKey.
  ///
  /// In en, this message translates to:
  /// **'Shows the device public key.'**
  String get repeater_cliHelpGetPublicKey;

  /// No description provided for @repeater_cliHelpGetPrvKey.
  ///
  /// In en, this message translates to:
  /// **'(Serial only) Shows the device private key. Treat as a secret.'**
  String get repeater_cliHelpGetPrvKey;

  /// No description provided for @repeater_cliHelpGetRepeat.
  ///
  /// In en, this message translates to:
  /// **'Shows whether packet forwarding (repeater role) is on or off.'**
  String get repeater_cliHelpGetRepeat;

  /// No description provided for @repeater_cliHelpGetTx.
  ///
  /// In en, this message translates to:
  /// **'Shows the current TX power in dBm.'**
  String get repeater_cliHelpGetTx;

  /// No description provided for @repeater_cliHelpGetFreq.
  ///
  /// In en, this message translates to:
  /// **'Shows the configured radio frequency in MHz.'**
  String get repeater_cliHelpGetFreq;

  /// No description provided for @repeater_cliHelpGetRadio.
  ///
  /// In en, this message translates to:
  /// **'Shows full radio params: freq, bandwidth, spreading factor, coding rate.'**
  String get repeater_cliHelpGetRadio;

  /// No description provided for @repeater_cliHelpGetRadioRxGain.
  ///
  /// In en, this message translates to:
  /// **'(SX126x only) Shows the RX boosted gain state.'**
  String get repeater_cliHelpGetRadioRxGain;

  /// No description provided for @repeater_cliHelpGetAf.
  ///
  /// In en, this message translates to:
  /// **'Shows the current airtime factor.'**
  String get repeater_cliHelpGetAf;

  /// No description provided for @repeater_cliHelpGetDutyCycle.
  ///
  /// In en, this message translates to:
  /// **'Shows the current allowed duty cycle as a percentage.'**
  String get repeater_cliHelpGetDutyCycle;

  /// No description provided for @repeater_cliHelpGetIntThresh.
  ///
  /// In en, this message translates to:
  /// **'Shows the channel interference threshold in dB.'**
  String get repeater_cliHelpGetIntThresh;

  /// No description provided for @repeater_cliHelpGetAgcResetInterval.
  ///
  /// In en, this message translates to:
  /// **'Shows the AGC reset interval in seconds.'**
  String get repeater_cliHelpGetAgcResetInterval;

  /// No description provided for @repeater_cliHelpGetMultiAcks.
  ///
  /// In en, this message translates to:
  /// **'Shows whether double-ACK mode is on (1) or off (0).'**
  String get repeater_cliHelpGetMultiAcks;

  /// No description provided for @repeater_cliHelpGetAllowReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Shows whether guest read-only access is allowed.'**
  String get repeater_cliHelpGetAllowReadOnly;

  /// No description provided for @repeater_cliHelpGetAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Shows the local advertisement interval in minutes.'**
  String get repeater_cliHelpGetAdvertInterval;

  /// No description provided for @repeater_cliHelpGetFloodAdvertInterval.
  ///
  /// In en, this message translates to:
  /// **'Shows the flood advertisement interval in hours.'**
  String get repeater_cliHelpGetFloodAdvertInterval;

  /// No description provided for @repeater_cliHelpGetGuestPassword.
  ///
  /// In en, this message translates to:
  /// **'Shows the configured guest password.'**
  String get repeater_cliHelpGetGuestPassword;

  /// No description provided for @repeater_cliHelpGetLat.
  ///
  /// In en, this message translates to:
  /// **'Shows the configured latitude.'**
  String get repeater_cliHelpGetLat;

  /// No description provided for @repeater_cliHelpGetLon.
  ///
  /// In en, this message translates to:
  /// **'Shows the configured longitude.'**
  String get repeater_cliHelpGetLon;

  /// No description provided for @repeater_cliHelpGetRxDelay.
  ///
  /// In en, this message translates to:
  /// **'Shows the rxdelay base value.'**
  String get repeater_cliHelpGetRxDelay;

  /// No description provided for @repeater_cliHelpGetTxDelay.
  ///
  /// In en, this message translates to:
  /// **'Shows the flood-mode txdelay factor.'**
  String get repeater_cliHelpGetTxDelay;

  /// No description provided for @repeater_cliHelpGetDirectTxDelay.
  ///
  /// In en, this message translates to:
  /// **'Shows the direct-mode txdelay factor.'**
  String get repeater_cliHelpGetDirectTxDelay;

  /// No description provided for @repeater_cliHelpGetFloodMax.
  ///
  /// In en, this message translates to:
  /// **'Shows the maximum flood hop count.'**
  String get repeater_cliHelpGetFloodMax;

  /// No description provided for @repeater_cliHelpGetOwnerInfo.
  ///
  /// In en, this message translates to:
  /// **'Shows the owner contact info string.'**
  String get repeater_cliHelpGetOwnerInfo;

  /// No description provided for @repeater_cliHelpGetPathHashMode.
  ///
  /// In en, this message translates to:
  /// **'Shows the path-hash mode (0/1/2).'**
  String get repeater_cliHelpGetPathHashMode;

  /// No description provided for @repeater_cliHelpGetLoopDetect.
  ///
  /// In en, this message translates to:
  /// **'Shows the loop-detection sensitivity.'**
  String get repeater_cliHelpGetLoopDetect;

  /// No description provided for @repeater_cliHelpGetAcl.
  ///
  /// In en, this message translates to:
  /// **'(Serial only) Lists the access-control entries on a repeater.'**
  String get repeater_cliHelpGetAcl;

  /// No description provided for @repeater_cliHelpGetBridgeEnabled.
  ///
  /// In en, this message translates to:
  /// **'Shows whether the bridge is enabled.'**
  String get repeater_cliHelpGetBridgeEnabled;

  /// No description provided for @repeater_cliHelpGetBridgeDelay.
  ///
  /// In en, this message translates to:
  /// **'Shows the bridge delay in ms.'**
  String get repeater_cliHelpGetBridgeDelay;

  /// No description provided for @repeater_cliHelpGetBridgeSource.
  ///
  /// In en, this message translates to:
  /// **'Shows whether the bridge logs RX or TX packets.'**
  String get repeater_cliHelpGetBridgeSource;

  /// No description provided for @repeater_cliHelpGetBridgeBaud.
  ///
  /// In en, this message translates to:
  /// **'(RS232 bridge only) Shows the bridge baud rate.'**
  String get repeater_cliHelpGetBridgeBaud;

  /// No description provided for @repeater_cliHelpGetBridgeChannel.
  ///
  /// In en, this message translates to:
  /// **'(ESPNow bridge only) Shows the bridge WiFi channel.'**
  String get repeater_cliHelpGetBridgeChannel;

  /// No description provided for @repeater_cliHelpGetBridgeSecret.
  ///
  /// In en, this message translates to:
  /// **'(ESPNow bridge only) Shows the bridge shared secret.'**
  String get repeater_cliHelpGetBridgeSecret;

  /// No description provided for @repeater_cliHelpGetBootloaderVer.
  ///
  /// In en, this message translates to:
  /// **'(NRF52 only) Shows the bootloader version.'**
  String get repeater_cliHelpGetBootloaderVer;

  /// No description provided for @repeater_cliHelpGetAdcMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Shows the ADC multiplier (battery-voltage scaling).'**
  String get repeater_cliHelpGetAdcMultiplier;

  /// No description provided for @repeater_cliHelpGetPwrMgtSupport.
  ///
  /// In en, this message translates to:
  /// **'Reports whether the board has power-management support.'**
  String get repeater_cliHelpGetPwrMgtSupport;

  /// No description provided for @repeater_cliHelpGetPwrMgtSource.
  ///
  /// In en, this message translates to:
  /// **'Shows the current power source: external or battery.'**
  String get repeater_cliHelpGetPwrMgtSource;

  /// No description provided for @repeater_cliHelpGetPwrMgtBootReason.
  ///
  /// In en, this message translates to:
  /// **'Shows the most recent reset and shutdown reasons.'**
  String get repeater_cliHelpGetPwrMgtBootReason;

  /// No description provided for @repeater_cliHelpGetPwrMgtBootMv.
  ///
  /// In en, this message translates to:
  /// **'Shows the boot-time battery voltage in mV.'**
  String get repeater_cliHelpGetPwrMgtBootMv;

  /// No description provided for @repeater_cliHelpSensorGet.
  ///
  /// In en, this message translates to:
  /// **'Reads a custom sensor setting by key.'**
  String get repeater_cliHelpSensorGet;

  /// No description provided for @repeater_cliHelpSensorSet.
  ///
  /// In en, this message translates to:
  /// **'Writes a custom sensor setting.'**
  String get repeater_cliHelpSensorSet;

  /// No description provided for @repeater_cliHelpSensorList.
  ///
  /// In en, this message translates to:
  /// **'Lists all custom sensor settings, paginated from optional start index.'**
  String get repeater_cliHelpSensorList;

  /// No description provided for @repeater_cliHelpRegionDefault.
  ///
  /// In en, this message translates to:
  /// **'Shows the current default region scope.'**
  String get repeater_cliHelpRegionDefault;

  /// No description provided for @repeater_cliHelpRegionDefaultSet.
  ///
  /// In en, this message translates to:
  /// **'Sets the default region scope. Use \"<null>\" to clear.'**
  String get repeater_cliHelpRegionDefaultSet;

  /// No description provided for @repeater_cliHelpRegionListAllowed.
  ///
  /// In en, this message translates to:
  /// **'Lists regions that allow flood traffic.'**
  String get repeater_cliHelpRegionListAllowed;

  /// No description provided for @repeater_cliHelpRegionListDenied.
  ///
  /// In en, this message translates to:
  /// **'Lists regions that deny flood traffic.'**
  String get repeater_cliHelpRegionListDenied;

  /// No description provided for @repeater_cliHelpStatsPackets.
  ///
  /// In en, this message translates to:
  /// **'(Serial only) Shows packet-level statistics.'**
  String get repeater_cliHelpStatsPackets;

  /// No description provided for @repeater_cliHelpStatsRadio.
  ///
  /// In en, this message translates to:
  /// **'(Serial only) Shows radio statistics.'**
  String get repeater_cliHelpStatsRadio;

  /// No description provided for @repeater_cliHelpStatsCore.
  ///
  /// In en, this message translates to:
  /// **'(Serial only) Shows core firmware statistics.'**
  String get repeater_cliHelpStatsCore;

  /// No description provided for @telemetry_receivedData.
  ///
  /// In en, this message translates to:
  /// **'Received Telemetry Data'**
  String get telemetry_receivedData;

  /// No description provided for @telemetry_requestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Telemetry request timed out.'**
  String get telemetry_requestTimeout;

  /// No description provided for @telemetry_errorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading telemetry: {error}'**
  String telemetry_errorLoading(String error);

  /// No description provided for @telemetry_noData.
  ///
  /// In en, this message translates to:
  /// **'No telemetry data available.'**
  String get telemetry_noData;

  /// No description provided for @telemetry_channelTitle.
  ///
  /// In en, this message translates to:
  /// **'Channel {channel}'**
  String telemetry_channelTitle(int channel);

  /// No description provided for @telemetry_batteryLabel.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get telemetry_batteryLabel;

  /// No description provided for @telemetry_voltageLabel.
  ///
  /// In en, this message translates to:
  /// **'Voltage'**
  String get telemetry_voltageLabel;

  /// No description provided for @telemetry_mcuTemperatureLabel.
  ///
  /// In en, this message translates to:
  /// **'MCU Temperature'**
  String get telemetry_mcuTemperatureLabel;

  /// No description provided for @telemetry_temperatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get telemetry_temperatureLabel;

  /// No description provided for @telemetry_currentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get telemetry_currentLabel;

  /// No description provided for @telemetry_batteryValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}% / {volts}V'**
  String telemetry_batteryValue(int percent, String volts);

  /// No description provided for @telemetry_voltageValue.
  ///
  /// In en, this message translates to:
  /// **'{volts}V'**
  String telemetry_voltageValue(String volts);

  /// No description provided for @telemetry_currentValue.
  ///
  /// In en, this message translates to:
  /// **'{amps}A'**
  String telemetry_currentValue(String amps);

  /// No description provided for @telemetry_temperatureValue.
  ///
  /// In en, this message translates to:
  /// **'{celsius}°C / {fahrenheit}°F'**
  String telemetry_temperatureValue(String celsius, String fahrenheit);

  /// No description provided for @telemetry_digitalInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Digital Input'**
  String get telemetry_digitalInputLabel;

  /// No description provided for @telemetry_digitalOutputLabel.
  ///
  /// In en, this message translates to:
  /// **'Digital Output'**
  String get telemetry_digitalOutputLabel;

  /// No description provided for @telemetry_analogInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Analog Input'**
  String get telemetry_analogInputLabel;

  /// No description provided for @telemetry_analogOutputLabel.
  ///
  /// In en, this message translates to:
  /// **'Analog Output'**
  String get telemetry_analogOutputLabel;

  /// No description provided for @telemetry_genericLabel.
  ///
  /// In en, this message translates to:
  /// **'Generic Sensor'**
  String get telemetry_genericLabel;

  /// No description provided for @telemetry_luminosityLabel.
  ///
  /// In en, this message translates to:
  /// **'Luminosity'**
  String get telemetry_luminosityLabel;

  /// No description provided for @telemetry_presenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Presence'**
  String get telemetry_presenceLabel;

  /// No description provided for @telemetry_humidityLabel.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get telemetry_humidityLabel;

  /// No description provided for @telemetry_accelerometerLabel.
  ///
  /// In en, this message translates to:
  /// **'Accelerometer'**
  String get telemetry_accelerometerLabel;

  /// No description provided for @telemetry_pressureLabel.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get telemetry_pressureLabel;

  /// No description provided for @telemetry_altitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Altitude'**
  String get telemetry_altitudeLabel;

  /// No description provided for @telemetry_frequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get telemetry_frequencyLabel;

  /// No description provided for @telemetry_percentageLabel.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get telemetry_percentageLabel;

  /// No description provided for @telemetry_concentrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Concentration'**
  String get telemetry_concentrationLabel;

  /// No description provided for @telemetry_powerLabel.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get telemetry_powerLabel;

  /// No description provided for @telemetry_distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get telemetry_distanceLabel;

  /// No description provided for @telemetry_energyLabel.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get telemetry_energyLabel;

  /// No description provided for @telemetry_directionLabel.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get telemetry_directionLabel;

  /// No description provided for @telemetry_timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get telemetry_timeLabel;

  /// No description provided for @telemetry_gyrometerLabel.
  ///
  /// In en, this message translates to:
  /// **'Gyrometer'**
  String get telemetry_gyrometerLabel;

  /// No description provided for @telemetry_colourLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get telemetry_colourLabel;

  /// No description provided for @telemetry_gpsLabel.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get telemetry_gpsLabel;

  /// No description provided for @telemetry_switchLabel.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get telemetry_switchLabel;

  /// No description provided for @telemetry_polylineLabel.
  ///
  /// In en, this message translates to:
  /// **'Polyline'**
  String get telemetry_polylineLabel;

  /// No description provided for @telemetry_altitudeValue.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String telemetry_altitudeValue(String meters);

  /// No description provided for @telemetry_frequencyValue.
  ///
  /// In en, this message translates to:
  /// **'{hertz} Hz'**
  String telemetry_frequencyValue(String hertz);

  /// No description provided for @telemetry_pressureValue.
  ///
  /// In en, this message translates to:
  /// **'{hpa} hPa'**
  String telemetry_pressureValue(String hpa);

  /// No description provided for @telemetry_luminosityValue.
  ///
  /// In en, this message translates to:
  /// **'{lux} lx'**
  String telemetry_luminosityValue(String lux);

  /// No description provided for @telemetry_powerValue.
  ///
  /// In en, this message translates to:
  /// **'{watts} W'**
  String telemetry_powerValue(String watts);

  /// No description provided for @telemetry_distanceValue.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String telemetry_distanceValue(String meters);

  /// No description provided for @telemetry_energyValue.
  ///
  /// In en, this message translates to:
  /// **'{kilowattHours} kWh'**
  String telemetry_energyValue(String kilowattHours);

  /// No description provided for @telemetry_directionValue.
  ///
  /// In en, this message translates to:
  /// **'{degrees}°'**
  String telemetry_directionValue(String degrees);

  /// No description provided for @telemetry_concentrationValue.
  ///
  /// In en, this message translates to:
  /// **'{ppm} ppm'**
  String telemetry_concentrationValue(String ppm);

  /// No description provided for @telemetry_percentageValue.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String telemetry_percentageValue(String percent);

  /// No description provided for @telemetry_analogValue.
  ///
  /// In en, this message translates to:
  /// **'{value}'**
  String telemetry_analogValue(String value);

  /// No description provided for @telemetry_autoFetchQuantity.
  ///
  /// In en, this message translates to:
  /// **'Requests quantity'**
  String get telemetry_autoFetchQuantity;

  /// No description provided for @telemetry_error.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve data'**
  String get telemetry_error;

  /// No description provided for @neighbors_receivedData.
  ///
  /// In en, this message translates to:
  /// **'Received Neighbors Data'**
  String get neighbors_receivedData;

  /// No description provided for @neighbors_requestTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Neighbors request timed out.'**
  String get neighbors_requestTimedOut;

  /// No description provided for @neighbors_errorLoading.
  ///
  /// In en, this message translates to:
  /// **'Error loading neighbors: {error}'**
  String neighbors_errorLoading(String error);

  /// No description provided for @neighbors_repeatersNeighbors.
  ///
  /// In en, this message translates to:
  /// **'Repeaters Neighbors'**
  String get neighbors_repeatersNeighbors;

  /// No description provided for @neighbors_noData.
  ///
  /// In en, this message translates to:
  /// **'No neighbors data available.'**
  String get neighbors_noData;

  /// No description provided for @neighbors_unknownContact.
  ///
  /// In en, this message translates to:
  /// **'Unknown {pubkey}'**
  String neighbors_unknownContact(String pubkey);

  /// No description provided for @neighbors_heardAgo.
  ///
  /// In en, this message translates to:
  /// **'Heard: {time} ago'**
  String neighbors_heardAgo(String time);

  /// No description provided for @channelPath_title.
  ///
  /// In en, this message translates to:
  /// **'Packet Path'**
  String get channelPath_title;

  /// No description provided for @channelPath_viewMap.
  ///
  /// In en, this message translates to:
  /// **'View map'**
  String get channelPath_viewMap;

  /// No description provided for @channelPath_otherObservedPaths.
  ///
  /// In en, this message translates to:
  /// **'Other Observed Paths'**
  String get channelPath_otherObservedPaths;

  /// No description provided for @channelPath_repeaterHops.
  ///
  /// In en, this message translates to:
  /// **'Repeater Hops'**
  String get channelPath_repeaterHops;

  /// No description provided for @channelPath_noHopDetails.
  ///
  /// In en, this message translates to:
  /// **'Hop details are not provided for this packet.'**
  String get channelPath_noHopDetails;

  /// No description provided for @channelPath_messageDetails.
  ///
  /// In en, this message translates to:
  /// **'Message Details'**
  String get channelPath_messageDetails;

  /// No description provided for @channelPath_senderLabel.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get channelPath_senderLabel;

  /// No description provided for @channelPath_timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get channelPath_timeLabel;

  /// No description provided for @channelPath_repeatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get channelPath_repeatsLabel;

  /// No description provided for @channelPath_pathLabel.
  ///
  /// In en, this message translates to:
  /// **'Path {index}'**
  String channelPath_pathLabel(int index);

  /// No description provided for @channelPath_observedLabel.
  ///
  /// In en, this message translates to:
  /// **'Observed'**
  String get channelPath_observedLabel;

  /// No description provided for @channelPath_observedPathTitle.
  ///
  /// In en, this message translates to:
  /// **'Observed path {index} • {hops}'**
  String channelPath_observedPathTitle(int index, String hops);

  /// No description provided for @channelPath_noLocationData.
  ///
  /// In en, this message translates to:
  /// **'No location data'**
  String get channelPath_noLocationData;

  /// A repeater's last known location and how long ago its advert carrying it was sent
  ///
  /// In en, this message translates to:
  /// **'{location} • {age}'**
  String channelPath_locationWithAge(String location, String age);

  /// No description provided for @channelPath_timeWithDate.
  ///
  /// In en, this message translates to:
  /// **'{day}/{month} {time}'**
  String channelPath_timeWithDate(int day, int month, String time);

  /// No description provided for @channelPath_timeOnly.
  ///
  /// In en, this message translates to:
  /// **'{time}'**
  String channelPath_timeOnly(String time);

  /// No description provided for @channelPath_unknownPath.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get channelPath_unknownPath;

  /// No description provided for @channelPath_floodPath.
  ///
  /// In en, this message translates to:
  /// **'Flood'**
  String get channelPath_floodPath;

  /// No description provided for @channelPath_directPath.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get channelPath_directPath;

  /// No description provided for @channelPath_observedZeroOf.
  ///
  /// In en, this message translates to:
  /// **'0 of {total} hops'**
  String channelPath_observedZeroOf(int total);

  /// No description provided for @channelPath_observedSomeOf.
  ///
  /// In en, this message translates to:
  /// **'{observed} of {total} hops'**
  String channelPath_observedSomeOf(int observed, int total);

  /// No description provided for @channelPath_mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Path Map'**
  String get channelPath_mapTitle;

  /// No description provided for @channelPath_noRepeaterLocations.
  ///
  /// In en, this message translates to:
  /// **'No repeater locations available for this path.'**
  String get channelPath_noRepeaterLocations;

  /// No description provided for @channelPath_primaryPath.
  ///
  /// In en, this message translates to:
  /// **'Path {index} (Primary)'**
  String channelPath_primaryPath(int index);

  /// No description provided for @channelPath_pathLabelTitle.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get channelPath_pathLabelTitle;

  /// No description provided for @channelPath_routeDirect.
  ///
  /// In en, this message translates to:
  /// **'direct (routed)'**
  String get channelPath_routeDirect;

  /// No description provided for @channelPath_routeFlood.
  ///
  /// In en, this message translates to:
  /// **'flood, {hops} hops'**
  String channelPath_routeFlood(int hops);

  /// No description provided for @channelPath_snrLabel.
  ///
  /// In en, this message translates to:
  /// **'SNR'**
  String get channelPath_snrLabel;

  /// No description provided for @channelPath_snrValue.
  ///
  /// In en, this message translates to:
  /// **'{db} dB'**
  String channelPath_snrValue(String db);

  /// No description provided for @channelPath_rssiLabel.
  ///
  /// In en, this message translates to:
  /// **'RSSI'**
  String get channelPath_rssiLabel;

  /// No description provided for @channelPath_rssiValue.
  ///
  /// In en, this message translates to:
  /// **'{dbm} dBm'**
  String channelPath_rssiValue(int dbm);

  /// No description provided for @channelPath_observedPathHeader.
  ///
  /// In en, this message translates to:
  /// **'Observed Path'**
  String get channelPath_observedPathHeader;

  /// No description provided for @channelPath_selectedPathLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} • {prefixes}'**
  String channelPath_selectedPathLabel(String label, String prefixes);

  /// No description provided for @channelPath_noHopDetailsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No hop details available for this packet.'**
  String get channelPath_noHopDetailsAvailable;

  /// No description provided for @channelPath_unknownRepeater.
  ///
  /// In en, this message translates to:
  /// **'Unknown Repeater'**
  String get channelPath_unknownRepeater;

  /// No description provided for @community_title.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community_title;

  /// No description provided for @community_create.
  ///
  /// In en, this message translates to:
  /// **'Create Community'**
  String get community_create;

  /// No description provided for @community_createDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a new community and share via QR code.'**
  String get community_createDesc;

  /// No description provided for @community_join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get community_join;

  /// No description provided for @community_joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Community'**
  String get community_joinTitle;

  /// No description provided for @community_joinConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Do you want to join the community \"{name}\"?'**
  String community_joinConfirmation(String name);

  /// No description provided for @community_scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan Community QR'**
  String get community_scanQr;

  /// No description provided for @community_scanInstructions.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a community QR code'**
  String get community_scanInstructions;

  /// No description provided for @community_showQr.
  ///
  /// In en, this message translates to:
  /// **'Show QR Code'**
  String get community_showQr;

  /// No description provided for @community_publicChannel.
  ///
  /// In en, this message translates to:
  /// **'Community Public'**
  String get community_publicChannel;

  /// No description provided for @community_hashtagChannel.
  ///
  /// In en, this message translates to:
  /// **'Community Hashtag'**
  String get community_hashtagChannel;

  /// No description provided for @community_name.
  ///
  /// In en, this message translates to:
  /// **'Community Name'**
  String get community_name;

  /// No description provided for @community_enterName.
  ///
  /// In en, this message translates to:
  /// **'Enter community name'**
  String get community_enterName;

  /// No description provided for @community_created.
  ///
  /// In en, this message translates to:
  /// **'Community \"{name}\" created'**
  String community_created(String name);

  /// No description provided for @community_joined.
  ///
  /// In en, this message translates to:
  /// **'Joined community \"{name}\"'**
  String community_joined(String name);

  /// No description provided for @community_qrTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Community'**
  String get community_qrTitle;

  /// No description provided for @community_qrInstructions.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR code to join \"{name}\"'**
  String community_qrInstructions(String name);

  /// No description provided for @channels_shareQr.
  ///
  /// In en, this message translates to:
  /// **'Share QR Code'**
  String get channels_shareQr;

  /// No description provided for @channels_shareQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Channel'**
  String get channels_shareQrTitle;

  /// No description provided for @channels_shareQrInstructions.
  ///
  /// In en, this message translates to:
  /// **'Scan to add \"{name}\".'**
  String channels_shareQrInstructions(String name);

  /// No description provided for @channels_scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get channels_scanQr;

  /// No description provided for @channels_scanQrDesc.
  ///
  /// In en, this message translates to:
  /// **'Add a community or channel from a QR code'**
  String get channels_scanQrDesc;

  /// No description provided for @channels_scanQrInstructions.
  ///
  /// In en, this message translates to:
  /// **'Point at a MeshCore QR code'**
  String get channels_scanQrInstructions;

  /// No description provided for @channels_invalidQr.
  ///
  /// In en, this message translates to:
  /// **'Invalid QR code'**
  String get channels_invalidQr;

  /// No description provided for @channels_qrAddConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add channel \"{name}\"?'**
  String channels_qrAddConfirm(String name);

  /// No description provided for @channels_qrAdded.
  ///
  /// In en, this message translates to:
  /// **'Added \"{name}\".'**
  String channels_qrAdded(String name);

  /// No description provided for @channels_qrExists.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is already added.'**
  String channels_qrExists(String name);

  /// No description provided for @community_hashtagPrivacyHint.
  ///
  /// In en, this message translates to:
  /// **'Community hashtag channels are only joinable by members of the community'**
  String get community_hashtagPrivacyHint;

  /// No description provided for @community_invalidQrCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid community QR code'**
  String get community_invalidQrCode;

  /// No description provided for @community_alreadyMember.
  ///
  /// In en, this message translates to:
  /// **'Already a Member'**
  String get community_alreadyMember;

  /// No description provided for @community_alreadyMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of \"{name}\".'**
  String community_alreadyMemberMessage(String name);

  /// No description provided for @community_addPublicChannel.
  ///
  /// In en, this message translates to:
  /// **'Add Community Public Channel'**
  String get community_addPublicChannel;

  /// No description provided for @community_addPublicChannelHint.
  ///
  /// In en, this message translates to:
  /// **'Automatically add the public channel for this community'**
  String get community_addPublicChannelHint;

  /// No description provided for @community_noCommunities.
  ///
  /// In en, this message translates to:
  /// **'No communities joined yet'**
  String get community_noCommunities;

  /// No description provided for @community_scanOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code or create a community to get started'**
  String get community_scanOrCreate;

  /// No description provided for @community_manageCommunities.
  ///
  /// In en, this message translates to:
  /// **'Manage Communities'**
  String get community_manageCommunities;

  /// No description provided for @community_delete.
  ///
  /// In en, this message translates to:
  /// **'Leave Community'**
  String get community_delete;

  /// No description provided for @community_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave \"{name}\"?'**
  String community_deleteConfirm(String name);

  /// No description provided for @community_deleteChannelsWarning.
  ///
  /// In en, this message translates to:
  /// **'This will also delete {count} channel(s) and their messages.'**
  String community_deleteChannelsWarning(int count);

  /// No description provided for @community_deleted.
  ///
  /// In en, this message translates to:
  /// **'Left community \"{name}\"'**
  String community_deleted(String name);

  /// No description provided for @community_regenerateSecret.
  ///
  /// In en, this message translates to:
  /// **'Regenerate Secret'**
  String get community_regenerateSecret;

  /// No description provided for @community_regenerateSecretConfirm.
  ///
  /// In en, this message translates to:
  /// **'Regenerate the secret key for \"{name}\"? All members will need to scan the new QR code to continue communicating.'**
  String community_regenerateSecretConfirm(String name);

  /// No description provided for @community_regenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get community_regenerate;

  /// No description provided for @community_secretRegenerated.
  ///
  /// In en, this message translates to:
  /// **'Secret regenerated for \"{name}\"'**
  String community_secretRegenerated(String name);

  /// No description provided for @community_updateSecret.
  ///
  /// In en, this message translates to:
  /// **'Update Secret'**
  String get community_updateSecret;

  /// No description provided for @community_secretUpdated.
  ///
  /// In en, this message translates to:
  /// **'Secret updated for \"{name}\"'**
  String community_secretUpdated(String name);

  /// No description provided for @community_scanToUpdateSecret.
  ///
  /// In en, this message translates to:
  /// **'Scan the new QR code to update the secret for \"{name}\"'**
  String community_scanToUpdateSecret(String name);

  /// No description provided for @community_addHashtagChannel.
  ///
  /// In en, this message translates to:
  /// **'Add Community Hashtag'**
  String get community_addHashtagChannel;

  /// No description provided for @community_addHashtagChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Add a hashtag channel for this community'**
  String get community_addHashtagChannelDesc;

  /// No description provided for @community_selectCommunity.
  ///
  /// In en, this message translates to:
  /// **'Select Community'**
  String get community_selectCommunity;

  /// No description provided for @community_regularHashtag.
  ///
  /// In en, this message translates to:
  /// **'Regular Hashtag'**
  String get community_regularHashtag;

  /// No description provided for @community_regularHashtagDesc.
  ///
  /// In en, this message translates to:
  /// **'Public hashtag (anyone can join)'**
  String get community_regularHashtagDesc;

  /// No description provided for @community_communityHashtag.
  ///
  /// In en, this message translates to:
  /// **'Community Hashtag'**
  String get community_communityHashtag;

  /// No description provided for @community_communityHashtagDesc.
  ///
  /// In en, this message translates to:
  /// **'Private to community members'**
  String get community_communityHashtagDesc;

  /// No description provided for @community_forCommunity.
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String community_forCommunity(String name);

  /// No description provided for @listFilter_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter and sort'**
  String get listFilter_tooltip;

  /// No description provided for @listFilter_sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get listFilter_sortBy;

  /// No description provided for @listFilter_latestMessages.
  ///
  /// In en, this message translates to:
  /// **'Latest messages'**
  String get listFilter_latestMessages;

  /// No description provided for @listFilter_heardRecently.
  ///
  /// In en, this message translates to:
  /// **'Heard recently'**
  String get listFilter_heardRecently;

  /// No description provided for @listFilter_az.
  ///
  /// In en, this message translates to:
  /// **'A-Z'**
  String get listFilter_az;

  /// No description provided for @listFilter_filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get listFilter_filters;

  /// No description provided for @listFilter_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get listFilter_all;

  /// No description provided for @listFilter_favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get listFilter_favorites;

  /// No description provided for @listFilter_addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get listFilter_addToFavorites;

  /// No description provided for @listFilter_removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get listFilter_removeFromFavorites;

  /// No description provided for @listFilter_users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get listFilter_users;

  /// No description provided for @listFilter_repeaters.
  ///
  /// In en, this message translates to:
  /// **'Repeaters'**
  String get listFilter_repeaters;

  /// No description provided for @listFilter_roomServers.
  ///
  /// In en, this message translates to:
  /// **'Room servers'**
  String get listFilter_roomServers;

  /// No description provided for @listFilter_sensors.
  ///
  /// In en, this message translates to:
  /// **'Sensors'**
  String get listFilter_sensors;

  /// No description provided for @listFilter_unreadOnly.
  ///
  /// In en, this message translates to:
  /// **'Unread only'**
  String get listFilter_unreadOnly;

  /// No description provided for @listFilter_newGroup.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get listFilter_newGroup;

  /// No description provided for @pathTrace_you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get pathTrace_you;

  /// No description provided for @pathTrace_failed.
  ///
  /// In en, this message translates to:
  /// **'Path trace failed.'**
  String get pathTrace_failed;

  /// No description provided for @pathTrace_notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Path trace not available.'**
  String get pathTrace_notAvailable;

  /// No description provided for @pathTrace_refreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh Path Trace.'**
  String get pathTrace_refreshTooltip;

  /// No description provided for @pathTrace_someHopsNoLocation.
  ///
  /// In en, this message translates to:
  /// **'One or more of the hops is missing a location!'**
  String get pathTrace_someHopsNoLocation;

  /// No description provided for @pathTrace_clearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear path.'**
  String get pathTrace_clearTooltip;

  /// No description provided for @losSelectStartEnd.
  ///
  /// In en, this message translates to:
  /// **'Select start and end nodes for LOS.'**
  String get losSelectStartEnd;

  /// No description provided for @losRunFailed.
  ///
  /// In en, this message translates to:
  /// **'Line-of-sight check failed: {error}'**
  String losRunFailed(String error);

  /// No description provided for @losClearAllPoints.
  ///
  /// In en, this message translates to:
  /// **'Clear all points'**
  String get losClearAllPoints;

  /// No description provided for @losRunToViewElevationProfile.
  ///
  /// In en, this message translates to:
  /// **'Run LOS to view elevation profile'**
  String get losRunToViewElevationProfile;

  /// No description provided for @losMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'LOS Menu'**
  String get losMenuTitle;

  /// No description provided for @losMenuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap nodes or long-press map for custom points'**
  String get losMenuSubtitle;

  /// No description provided for @losShowDisplayNodes.
  ///
  /// In en, this message translates to:
  /// **'Show display nodes'**
  String get losShowDisplayNodes;

  /// No description provided for @losCustomPoints.
  ///
  /// In en, this message translates to:
  /// **'Custom points'**
  String get losCustomPoints;

  /// No description provided for @losCustomPointLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom {index}'**
  String losCustomPointLabel(int index);

  /// No description provided for @losPointA.
  ///
  /// In en, this message translates to:
  /// **'Point A'**
  String get losPointA;

  /// No description provided for @losPointB.
  ///
  /// In en, this message translates to:
  /// **'Point B'**
  String get losPointB;

  /// No description provided for @losAntennaA.
  ///
  /// In en, this message translates to:
  /// **'Antenna A: {value} {unit}'**
  String losAntennaA(String value, String unit);

  /// No description provided for @losAntennaB.
  ///
  /// In en, this message translates to:
  /// **'Antenna B: {value} {unit}'**
  String losAntennaB(String value, String unit);

  /// No description provided for @losRun.
  ///
  /// In en, this message translates to:
  /// **'Run LOS'**
  String get losRun;

  /// No description provided for @losNoElevationData.
  ///
  /// In en, this message translates to:
  /// **'No elevation data'**
  String get losNoElevationData;

  /// No description provided for @losProfileClear.
  ///
  /// In en, this message translates to:
  /// **'{distance} {distanceUnit}, clear LOS, min clearance {clearance} {heightUnit}'**
  String losProfileClear(
    String distance,
    String distanceUnit,
    String clearance,
    String heightUnit,
  );

  /// No description provided for @losProfileBlocked.
  ///
  /// In en, this message translates to:
  /// **'{distance} {distanceUnit}, blocked by {obstruction} {heightUnit}'**
  String losProfileBlocked(
    String distance,
    String distanceUnit,
    String obstruction,
    String heightUnit,
  );

  /// No description provided for @losStatusChecking.
  ///
  /// In en, this message translates to:
  /// **'LOS: checking...'**
  String get losStatusChecking;

  /// No description provided for @losStatusNoData.
  ///
  /// In en, this message translates to:
  /// **'LOS: no data'**
  String get losStatusNoData;

  /// No description provided for @losStatusSummary.
  ///
  /// In en, this message translates to:
  /// **'LOS: {clear}/{total} clear, {blocked} blocked, {unknown} unknown'**
  String losStatusSummary(int clear, int total, int blocked, int unknown);

  /// No description provided for @losErrorElevationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Elevation data unavailable for one or more samples.'**
  String get losErrorElevationUnavailable;

  /// No description provided for @losErrorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Invalid points/elevation data for LOS calculation.'**
  String get losErrorInvalidInput;

  /// No description provided for @losRenameCustomPoint.
  ///
  /// In en, this message translates to:
  /// **'Rename custom point'**
  String get losRenameCustomPoint;

  /// No description provided for @losPointName.
  ///
  /// In en, this message translates to:
  /// **'Point name'**
  String get losPointName;

  /// No description provided for @losShowPanelTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show LOS panel'**
  String get losShowPanelTooltip;

  /// No description provided for @losHidePanelTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide LOS panel'**
  String get losHidePanelTooltip;

  /// No description provided for @losElevationAttribution.
  ///
  /// In en, this message translates to:
  /// **'Elevation data: Open-Meteo (CC BY 4.0)'**
  String get losElevationAttribution;

  /// No description provided for @losLegendRadioHorizon.
  ///
  /// In en, this message translates to:
  /// **'Radio horizon'**
  String get losLegendRadioHorizon;

  /// No description provided for @losLegendLosBeam.
  ///
  /// In en, this message translates to:
  /// **'LOS beam'**
  String get losLegendLosBeam;

  /// No description provided for @losLegendTerrain.
  ///
  /// In en, this message translates to:
  /// **'Terrain'**
  String get losLegendTerrain;

  /// No description provided for @losBlockedSpotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked spots'**
  String get losBlockedSpotsTitle;

  /// No description provided for @losBlockedSpotsHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a blocked spot to highlight it on the map.'**
  String get losBlockedSpotsHint;

  /// No description provided for @losBlockedSpotChip.
  ///
  /// In en, this message translates to:
  /// **'{distance} {distanceUnit} • {obstruction} {heightUnit}'**
  String losBlockedSpotChip(
    String distance,
    String distanceUnit,
    String obstruction,
    String heightUnit,
  );

  /// No description provided for @losSelectedObstructionTitle.
  ///
  /// In en, this message translates to:
  /// **'Selected obstruction'**
  String get losSelectedObstructionTitle;

  /// No description provided for @losSelectedObstructionDetails.
  ///
  /// In en, this message translates to:
  /// **'Blocked by {obstruction} {heightUnit}, {distanceFromA} from A and {distanceFromB} from B ({distanceUnit}).'**
  String losSelectedObstructionDetails(
    String obstruction,
    String heightUnit,
    String distanceFromA,
    String distanceUnit,
    String distanceFromB,
  );

  /// No description provided for @losFrequencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get losFrequencyLabel;

  /// No description provided for @losFrequencyInfoTooltip.
  ///
  /// In en, this message translates to:
  /// **'View calculation details'**
  String get losFrequencyInfoTooltip;

  /// No description provided for @losFrequencyDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio horizon calculation'**
  String get losFrequencyDialogTitle;

  /// Explain how the calculation uses the baseline frequency and derived k-factor.
  ///
  /// In en, this message translates to:
  /// **'Starting from k={baselineK} at {baselineFreq} MHz, the calculation adjusts the k-factor for the current {frequencyMHz} MHz band, which defines the curved radio horizon cap.'**
  String losFrequencyDialogDescription(
    double baselineK,
    double baselineFreq,
    double frequencyMHz,
    double kFactor,
  );

  /// No description provided for @contacts_pathTrace.
  ///
  /// In en, this message translates to:
  /// **'Path Trace'**
  String get contacts_pathTrace;

  /// No description provided for @contacts_ping.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get contacts_ping;

  /// No description provided for @contacts_repeaterPathTrace.
  ///
  /// In en, this message translates to:
  /// **'Path trace to repeater'**
  String get contacts_repeaterPathTrace;

  /// No description provided for @contacts_repeaterPing.
  ///
  /// In en, this message translates to:
  /// **'Ping repeater'**
  String get contacts_repeaterPing;

  /// No description provided for @contacts_repeaterPathTraceVia.
  ///
  /// In en, this message translates to:
  /// **'Path trace via {prefix}'**
  String contacts_repeaterPathTraceVia(String prefix);

  /// No description provided for @contacts_roomPathTrace.
  ///
  /// In en, this message translates to:
  /// **'Path trace to room server'**
  String get contacts_roomPathTrace;

  /// No description provided for @contacts_roomPing.
  ///
  /// In en, this message translates to:
  /// **'Ping room server'**
  String get contacts_roomPing;

  /// No description provided for @contacts_chatTraceRoute.
  ///
  /// In en, this message translates to:
  /// **'Path trace route'**
  String get contacts_chatTraceRoute;

  /// No description provided for @contacts_pathTraceTo.
  ///
  /// In en, this message translates to:
  /// **'Trace route to {name}'**
  String contacts_pathTraceTo(String name);

  /// No description provided for @contacts_clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty.'**
  String get contacts_clipboardEmpty;

  /// No description provided for @contacts_invalidAdvertFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid contact data'**
  String get contacts_invalidAdvertFormat;

  /// No description provided for @contacts_contactImported.
  ///
  /// In en, this message translates to:
  /// **'Contact has been imported.'**
  String get contacts_contactImported;

  /// No description provided for @contacts_contactImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import contact.'**
  String get contacts_contactImportFailed;

  /// No description provided for @contacts_zeroHopAdvert.
  ///
  /// In en, this message translates to:
  /// **'Zero Hop Advert'**
  String get contacts_zeroHopAdvert;

  /// No description provided for @contacts_floodAdvert.
  ///
  /// In en, this message translates to:
  /// **'Flood Advert'**
  String get contacts_floodAdvert;

  /// No description provided for @contacts_copyAdvertToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy Advert to Clipboard'**
  String get contacts_copyAdvertToClipboard;

  /// No description provided for @contacts_addContactFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Add Contact from Clipboard'**
  String get contacts_addContactFromClipboard;

  /// No description provided for @contacts_addByKey.
  ///
  /// In en, this message translates to:
  /// **'Add by public key'**
  String get contacts_addByKey;

  /// No description provided for @contacts_addByKeyDescription.
  ///
  /// In en, this message translates to:
  /// **'Add someone using the public key they gave you. Works even if you have never heard their advert.'**
  String get contacts_addByKeyDescription;

  /// No description provided for @contacts_publicKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Public key'**
  String get contacts_publicKeyLabel;

  /// No description provided for @contacts_publicKeyHelper.
  ///
  /// In en, this message translates to:
  /// **'64 hex characters, or paste a meshcore:// contact link'**
  String get contacts_publicKeyHelper;

  /// No description provided for @contacts_publicKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 64 hex characters, or a meshcore:// contact link'**
  String get contacts_publicKeyInvalid;

  /// No description provided for @contacts_nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contacts_nameLabel;

  /// No description provided for @contacts_typeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get contacts_typeLabel;

  /// No description provided for @contacts_addByKeyUnverifiedNote.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed on air yet. The name is whatever you type here until this node sends an advert.'**
  String get contacts_addByKeyUnverifiedNote;

  /// No description provided for @contacts_addByKeyAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String contacts_addByKeyAdded(String name);

  /// No description provided for @contacts_addByKeyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add the contact. Check the radio connection.'**
  String get contacts_addByKeyFailed;

  /// No description provided for @contacts_addRadioFull.
  ///
  /// In en, this message translates to:
  /// **'{name} was not added. The radio\'s contact list is full. Remove a contact in Contacts to make room.'**
  String contacts_addRadioFull(String name);

  /// No description provided for @contacts_addRadioRefused.
  ///
  /// In en, this message translates to:
  /// **'{name} was not added. The radio didn\'t accept it (error {code}).'**
  String contacts_addRadioRefused(String name, int code);

  /// No description provided for @contacts_addNoReply.
  ///
  /// In en, this message translates to:
  /// **'{name} was not added. The radio didn\'t respond.'**
  String contacts_addNoReply(String name);

  /// No description provided for @contacts_makeRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'The radio\'s contact list is full'**
  String get contacts_makeRoomTitle;

  /// No description provided for @contacts_makeRoomBody.
  ///
  /// In en, this message translates to:
  /// **'To add {name}, one contact has to come off the radio first.'**
  String contacts_makeRoomBody(String name);

  /// No description provided for @contacts_makeRoomRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String contacts_makeRoomRemove(String name);

  /// No description provided for @contacts_lastHeardDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Last heard today} =1{Last heard 1 day ago} other{Last heard {days} days ago}}'**
  String contacts_lastHeardDays(int days);

  /// No description provided for @contacts_pruneTitle.
  ///
  /// In en, this message translates to:
  /// **'Prune stale contacts'**
  String get contacts_pruneTitle;

  /// No description provided for @contacts_pruneDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String contacts_pruneDays(int days);

  /// No description provided for @contacts_pruneNote.
  ///
  /// In en, this message translates to:
  /// **'Contacts not heard in this long. Favorites are never listed, and messages are kept.'**
  String get contacts_pruneNote;

  /// No description provided for @contacts_pruneEmpty.
  ///
  /// In en, this message translates to:
  /// **'No contacts have gone unheard that long.'**
  String get contacts_pruneEmpty;

  /// No description provided for @contacts_pruneRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {count}'**
  String contacts_pruneRemove(int count);

  /// No description provided for @contacts_pruneDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed 1 contact from the radio.} other{Removed {count} contacts from the radio.}}'**
  String contacts_pruneDone(int count);

  /// No description provided for @contacts_pruneStopped.
  ///
  /// In en, this message translates to:
  /// **'Removed {done} of {total}, then stopped.'**
  String contacts_pruneStopped(int done, int total);

  /// No description provided for @contacts_removeRefused.
  ///
  /// In en, this message translates to:
  /// **'{name} was not removed: the radio didn\'t accept it (error {code}).'**
  String contacts_removeRefused(String name, int code);

  /// No description provided for @contacts_removeNoReply.
  ///
  /// In en, this message translates to:
  /// **'{name} was not removed: the radio didn\'t respond.'**
  String contacts_removeNoReply(String name);

  /// No description provided for @contacts_radioFullBanner.
  ///
  /// In en, this message translates to:
  /// **'The radio\'s contact list is full. New contacts can\'t be added until you remove one.'**
  String get contacts_radioFullBanner;

  /// No description provided for @contacts_radioRemovedBanner.
  ///
  /// In en, this message translates to:
  /// **'The radio removed {name} to make room for a new contact. Your messages with {name} are kept.'**
  String contacts_radioRemovedBanner(String name);

  /// No description provided for @chat_sendRefusedNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not sent: this contact isn\'t on the radio. Add it again to message it.'**
  String get chat_sendRefusedNotFound;

  /// No description provided for @chat_sendRefused.
  ///
  /// In en, this message translates to:
  /// **'Not sent: the radio didn\'t accept it (error {code}).'**
  String chat_sendRefused(int code);

  /// Bottom bar label for the direct-message conversation list (#1406).
  ///
  /// In en, this message translates to:
  /// **'DMs'**
  String get nav_dms;

  /// Title of a pending message-request row. The name is the sender's own, signed by their key but NOT verified as truthful, so the row also shows the key (#1405).
  ///
  /// In en, this message translates to:
  /// **'{name} wants to message you'**
  String dms_requestTitle(String name);

  /// In-app banner shown when more than one message request arrived before the user saw any of them (#1410).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person wants to message you} other{{count} people want to message you}}'**
  String dms_bannerMany(int count);

  /// Action on the in-app message-request banner: opens the DMs tab.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get dms_bannerView;

  /// The sender's public key prefix, shown beside an unverified name so a request cannot be accepted on the name alone (#645, #751).
  ///
  /// In en, this message translates to:
  /// **'Key {prefix}'**
  String dms_requestKey(String prefix);

  /// How many of this sender's messages the radio is holding for the user to accept (#1405).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message waiting} other{{count} messages waiting}}'**
  String dms_requestWaiting(int count);

  /// Accepts a message request: adds the sender as a contact, which is what releases their held message (#1405).
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get dms_accept;

  /// Declines a message request: the radio drops that sender's held messages and tells them (#1405).
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get dms_decline;

  /// Preview prefix on the conversation list when the last message was the user's own (#1407).
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String dms_youPrefix(String text);

  /// Empty state for the DMs conversation list (#1407).
  ///
  /// In en, this message translates to:
  /// **'No direct messages yet. Message someone from Contacts, and anyone asking to message you will appear here.'**
  String get dms_empty;

  /// Chat menu item that puts a closed conversation back in the DMs list (#1425).
  ///
  /// In en, this message translates to:
  /// **'Show in DMs'**
  String get chat_showInDms;

  /// Tooltip on the per-conversation menu button in the DMs list (#1425).
  ///
  /// In en, this message translates to:
  /// **'Conversation options'**
  String get dms_threadActions;

  /// Menu item that takes a conversation out of the DMs list while keeping its messages (#1425).
  ///
  /// In en, this message translates to:
  /// **'Close conversation'**
  String get dms_closeThread;

  /// Confirmation shown after a conversation is closed off the DMs list (#1425).
  ///
  /// In en, this message translates to:
  /// **'Closed the conversation with {name}. The messages are kept.'**
  String dms_threadClosed(String name);

  /// Action that puts a just-closed conversation back in the DMs list (#1425).
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get dms_threadClosedUndo;

  /// Shown under an outgoing DM the recipient's radio is holding until a person accepts the sender as a contact (#1383).
  ///
  /// In en, this message translates to:
  /// **'Waiting for them to accept your message request.'**
  String get chat_awaitingAcceptance;

  /// Shown under an outgoing DM that was held for acceptance and never accepted, when the radio gave no reason. Deliberately claims no reason: the client cannot tell a refusal from an unread request (#1383).
  ///
  /// In en, this message translates to:
  /// **'Not accepted. They may not have seen the request.'**
  String get chat_notAccepted;

  /// Outgoing DM introduction refused because the recipient radio's hold queue was full or this sender hit its per-sender cap (0xC5 0x21 reason 1, #1389).
  ///
  /// In en, this message translates to:
  /// **'Their radio could not take the request right now.'**
  String get chat_notAcceptedQueueFull;

  /// Outgoing DM introduction dropped by the recipient's radio after nobody answered in time (0xC5 0x21 reason 2, #1389).
  ///
  /// In en, this message translates to:
  /// **'The request expired before anyone answered.'**
  String get chat_notAcceptedExpired;

  /// Outgoing DM introduction a person on the recipient's radio actively declined (0xC5 0x21 reason 3, #1389).
  ///
  /// In en, this message translates to:
  /// **'They declined your message request.'**
  String get chat_notAcceptedDeclined;

  /// Outgoing DM introduction refused because the sender is blocked on the recipient's radio (0xC5 0x21 reason 4, #1389).
  ///
  /// In en, this message translates to:
  /// **'You are blocked on their radio.'**
  String get chat_notAcceptedBlocked;

  /// Outgoing DM introduction refused because the recipient's radio has introductions turned off (0xC5 0x21 reason 5, #1389).
  ///
  /// In en, this message translates to:
  /// **'They do not accept message requests.'**
  String get chat_notAcceptedIntroductionsOff;

  /// No description provided for @contacts_myContactQr.
  ///
  /// In en, this message translates to:
  /// **'My contact QR'**
  String get contacts_myContactQr;

  /// No description provided for @contacts_myContactQrInstructions.
  ///
  /// In en, this message translates to:
  /// **'Have them scan this, or send them the link below. It works even if they have never heard your advert.'**
  String get contacts_myContactQrInstructions;

  /// No description provided for @contacts_contactLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Contact link copied'**
  String get contacts_contactLinkCopied;

  /// No description provided for @common_copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get common_copyLink;

  /// No description provided for @channels_channelLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Channel link copied'**
  String get channels_channelLinkCopied;

  /// No description provided for @contacts_qrNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Connect to a radio first, so the app knows your public key.'**
  String get contacts_qrNeedsConnection;

  /// No description provided for @contacts_scanContactQr.
  ///
  /// In en, this message translates to:
  /// **'Scan contact QR'**
  String get contacts_scanContactQr;

  /// No description provided for @contacts_scanContactQrInstructions.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a MeshCore contact QR'**
  String get contacts_scanContactQrInstructions;

  /// No description provided for @contacts_invalidContactQr.
  ///
  /// In en, this message translates to:
  /// **'That QR is not a MeshCore contact'**
  String get contacts_invalidContactQr;

  /// No description provided for @contacts_verifiedByAdvert.
  ///
  /// In en, this message translates to:
  /// **'Confirmed on air. This node sent a signed advert.'**
  String get contacts_verifiedByAdvert;

  /// No description provided for @contacts_verifiedByMessage.
  ///
  /// In en, this message translates to:
  /// **'Key confirmed. A message with this contact went through, which only works with the matching key.'**
  String get contacts_verifiedByMessage;

  /// No description provided for @contacts_verifiedKeyOnly.
  ///
  /// In en, this message translates to:
  /// **'Added from a key. Nothing has confirmed it on air yet.'**
  String get contacts_verifiedKeyOnly;

  /// No description provided for @contacts_lastSeenNever.
  ///
  /// In en, this message translates to:
  /// **'Not heard yet'**
  String get contacts_lastSeenNever;

  /// No description provided for @contacts_cardAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String contacts_cardAddContact(String name);

  /// No description provided for @contacts_cardAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'{name}'**
  String contacts_cardAlreadyAdded(String name);

  /// No description provided for @contacts_cardAlreadyAddedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Already in your contacts'**
  String get contacts_cardAlreadyAddedTooltip;

  /// No description provided for @chat_attachTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add to message'**
  String get chat_attachTooltip;

  /// No description provided for @chat_attachGif.
  ///
  /// In en, this message translates to:
  /// **'GIF'**
  String get chat_attachGif;

  /// No description provided for @chat_attachMyContact.
  ///
  /// In en, this message translates to:
  /// **'My contact card'**
  String get chat_attachMyContact;

  /// No description provided for @chat_attachMyContactSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Puts your public key in the message so anyone here can add you'**
  String get chat_attachMyContactSubtitle;

  /// No description provided for @chat_contactCardNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Connect to a radio first, so the app knows your public key.'**
  String get chat_contactCardNeedsConnection;

  /// No description provided for @contacts_ShareContact.
  ///
  /// In en, this message translates to:
  /// **'Copy contact to Clipboard'**
  String get contacts_ShareContact;

  /// No description provided for @contacts_ShareContactZeroHop.
  ///
  /// In en, this message translates to:
  /// **'Share contact by advert'**
  String get contacts_ShareContactZeroHop;

  /// No description provided for @contacts_zeroHopContactAdvertSent.
  ///
  /// In en, this message translates to:
  /// **'Sent contact by advert.'**
  String get contacts_zeroHopContactAdvertSent;

  /// No description provided for @contacts_zeroHopContactAdvertFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to send contact.'**
  String get contacts_zeroHopContactAdvertFailed;

  /// No description provided for @contacts_contactAdvertCopied.
  ///
  /// In en, this message translates to:
  /// **'Advert copied to Clipboard.'**
  String get contacts_contactAdvertCopied;

  /// No description provided for @contacts_contactAdvertCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Copying advert to Clipboard failed.'**
  String get contacts_contactAdvertCopyFailed;

  /// No description provided for @notification_activityTitle.
  ///
  /// In en, this message translates to:
  /// **'MeshCore Activity'**
  String get notification_activityTitle;

  /// No description provided for @notification_messagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{message} other{messages}}'**
  String notification_messagesCount(int count);

  /// No description provided for @notification_channelMessagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{channel message} other{channel messages}}'**
  String notification_channelMessagesCount(int count);

  /// No description provided for @notification_newNodesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{new node} other{new nodes}}'**
  String notification_newNodesCount(int count);

  /// No description provided for @notification_newTypeDiscovered.
  ///
  /// In en, this message translates to:
  /// **'New {contactType} discovered'**
  String notification_newTypeDiscovered(String contactType);

  /// No description provided for @notification_receivedNewMessage.
  ///
  /// In en, this message translates to:
  /// **'Received new message'**
  String get notification_receivedNewMessage;

  /// No description provided for @settings_gpxExportRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Export repeaters / room server to GPX'**
  String get settings_gpxExportRepeaters;

  /// No description provided for @settings_gpxExportRepeatersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exports repeaters / roomserver with a location to GPX file.'**
  String get settings_gpxExportRepeatersSubtitle;

  /// No description provided for @settings_gpxExportContacts.
  ///
  /// In en, this message translates to:
  /// **'Export companions to GPX'**
  String get settings_gpxExportContacts;

  /// No description provided for @settings_gpxExportContactsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exports companions with a location to GPX file.'**
  String get settings_gpxExportContactsSubtitle;

  /// No description provided for @settings_gpxExportAll.
  ///
  /// In en, this message translates to:
  /// **'Export all contacts to GPX'**
  String get settings_gpxExportAll;

  /// No description provided for @settings_gpxExportAllSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exports all contacts with a location to GPX file.'**
  String get settings_gpxExportAllSubtitle;

  /// No description provided for @settings_gpxExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully exported GPX file.'**
  String get settings_gpxExportSuccess;

  /// No description provided for @settings_gpxExportNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts to export.'**
  String get settings_gpxExportNoContacts;

  /// No description provided for @settings_gpxExportNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not supported on your device/OS'**
  String get settings_gpxExportNotAvailable;

  /// No description provided for @settings_gpxExportError.
  ///
  /// In en, this message translates to:
  /// **'There was an error when exporting.'**
  String get settings_gpxExportError;

  /// No description provided for @settings_gpxExportRepeatersRoom.
  ///
  /// In en, this message translates to:
  /// **'Repeater & room server locations'**
  String get settings_gpxExportRepeatersRoom;

  /// No description provided for @settings_gpxExportChat.
  ///
  /// In en, this message translates to:
  /// **'Companion locations'**
  String get settings_gpxExportChat;

  /// No description provided for @settings_gpxExportAllContacts.
  ///
  /// In en, this message translates to:
  /// **'All contacts locations'**
  String get settings_gpxExportAllContacts;

  /// No description provided for @settings_gpxExportShareText.
  ///
  /// In en, this message translates to:
  /// **'Map data exported from meshcore-open'**
  String get settings_gpxExportShareText;

  /// No description provided for @settings_gpxExportShareSubject.
  ///
  /// In en, this message translates to:
  /// **'meshcore-open GPX map data export'**
  String get settings_gpxExportShareSubject;

  /// No description provided for @snrIndicator_nearByRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Nearby Repeaters'**
  String get snrIndicator_nearByRepeaters;

  /// No description provided for @snrIndicator_noNeighbors.
  ///
  /// In en, this message translates to:
  /// **'No neighbors heard currently. Messages still broadcast and route.'**
  String get snrIndicator_noNeighbors;

  /// No description provided for @snrIndicator_lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get snrIndicator_lastSeen;

  /// No description provided for @contactsSettings_title.
  ///
  /// In en, this message translates to:
  /// **'Contacts settings'**
  String get contactsSettings_title;

  /// No description provided for @contactsSettings_autoAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic Discovery'**
  String get contactsSettings_autoAddTitle;

  /// No description provided for @contactsSettings_otherTitle.
  ///
  /// In en, this message translates to:
  /// **'Other contact related settings'**
  String get contactsSettings_otherTitle;

  /// No description provided for @contactsSettings_autoAddUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add users'**
  String get contactsSettings_autoAddUsersTitle;

  /// No description provided for @contactsSettings_autoAddUsersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the companion to automatically add discovered users.'**
  String get contactsSettings_autoAddUsersSubtitle;

  /// No description provided for @contactsSettings_autoAddRepeatersTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add repeaters'**
  String get contactsSettings_autoAddRepeatersTitle;

  /// No description provided for @contactsSettings_autoAddRepeatersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the companion to automatically add discovered repeaters.'**
  String get contactsSettings_autoAddRepeatersSubtitle;

  /// No description provided for @contactsSettings_autoAddRoomServersTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add room servers'**
  String get contactsSettings_autoAddRoomServersTitle;

  /// No description provided for @contactsSettings_autoAddRoomServersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the companion to automatically add discovered room servers.'**
  String get contactsSettings_autoAddRoomServersSubtitle;

  /// No description provided for @contactsSettings_autoAddSensorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-add sensors'**
  String get contactsSettings_autoAddSensorsTitle;

  /// No description provided for @contactsSettings_autoAddSensorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow the companion to automatically add discovered sensors.'**
  String get contactsSettings_autoAddSensorsSubtitle;

  /// No description provided for @contactsSettings_overwriteOldestTitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite Oldest'**
  String get contactsSettings_overwriteOldestTitle;

  /// No description provided for @contactsSettings_overwriteOldestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When the contact list is full, the oldest non-favorited contact will be replaced.'**
  String get contactsSettings_overwriteOldestSubtitle;

  /// No description provided for @discoveredContacts_Title.
  ///
  /// In en, this message translates to:
  /// **'Discovered Contacts'**
  String get discoveredContacts_Title;

  /// No description provided for @discoveredContacts_noMatching.
  ///
  /// In en, this message translates to:
  /// **'No matching contacts'**
  String get discoveredContacts_noMatching;

  /// No description provided for @discoveredContacts_searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search discovered contacts'**
  String get discoveredContacts_searchHint;

  /// No description provided for @discoveredContacts_contactAdded.
  ///
  /// In en, this message translates to:
  /// **'Contact added'**
  String get discoveredContacts_contactAdded;

  /// No description provided for @discoveredContacts_addContact.
  ///
  /// In en, this message translates to:
  /// **'Add Contact'**
  String get discoveredContacts_addContact;

  /// No description provided for @discoveredContacts_copyContact.
  ///
  /// In en, this message translates to:
  /// **'Copy Contact to clipboard'**
  String get discoveredContacts_copyContact;

  /// No description provided for @discoveredContacts_deleteContact.
  ///
  /// In en, this message translates to:
  /// **'Delete Discovered Contact'**
  String get discoveredContacts_deleteContact;

  /// No description provided for @discoveredContacts_deleteContactAll.
  ///
  /// In en, this message translates to:
  /// **'Delete All Discovered Contacts'**
  String get discoveredContacts_deleteContactAll;

  /// No description provided for @discoveredContacts_deleteContactAllContent.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all discovered contacts?'**
  String get discoveredContacts_deleteContactAllContent;

  /// No description provided for @chat_sendCooldown.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment before sending again.'**
  String get chat_sendCooldown;

  /// No description provided for @appSettings_jumpToOldestUnread.
  ///
  /// In en, this message translates to:
  /// **'Jump to oldest unread'**
  String get appSettings_jumpToOldestUnread;

  /// No description provided for @appSettings_jumpToOldestUnreadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When opening a chat with unread messages, scroll to the first unread instead of the latest.'**
  String get appSettings_jumpToOldestUnreadSubtitle;

  /// No description provided for @appSettings_languageHu.
  ///
  /// In en, this message translates to:
  /// **'Hungarian'**
  String get appSettings_languageHu;

  /// No description provided for @appSettings_languageJa.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get appSettings_languageJa;

  /// No description provided for @appSettings_languageKo.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get appSettings_languageKo;

  /// No description provided for @radioStats_tooltip.
  ///
  /// In en, this message translates to:
  /// **'Radio & mesh stats'**
  String get radioStats_tooltip;

  /// No description provided for @radioStats_screenTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio stats'**
  String get radioStats_screenTitle;

  /// No description provided for @radioStats_notConnected.
  ///
  /// In en, this message translates to:
  /// **'Connect to a device to view radio statistics.'**
  String get radioStats_notConnected;

  /// No description provided for @radioStats_firmwareTooOld.
  ///
  /// In en, this message translates to:
  /// **'Radio statistics require companion firmware v8 or newer.'**
  String get radioStats_firmwareTooOld;

  /// No description provided for @radioStats_waiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for data…'**
  String get radioStats_waiting;

  /// No description provided for @radioStats_noiseFloor.
  ///
  /// In en, this message translates to:
  /// **'Noise floor: {noiseDbm} dBm'**
  String radioStats_noiseFloor(int noiseDbm);

  /// No description provided for @radioStats_lastRssi.
  ///
  /// In en, this message translates to:
  /// **'Last RSSI: {rssiDbm} dBm'**
  String radioStats_lastRssi(int rssiDbm);

  /// No description provided for @radioStats_lastSnr.
  ///
  /// In en, this message translates to:
  /// **'Last SNR: {snr} dB'**
  String radioStats_lastSnr(String snr);

  /// No description provided for @radioStats_txAir.
  ///
  /// In en, this message translates to:
  /// **'TX airtime (total): {seconds} s'**
  String radioStats_txAir(int seconds);

  /// No description provided for @radioStats_rxAir.
  ///
  /// In en, this message translates to:
  /// **'RX airtime (total): {seconds} s'**
  String radioStats_rxAir(int seconds);

  /// No description provided for @radioStats_chartCaption.
  ///
  /// In en, this message translates to:
  /// **'Noise floor (dBm) over recent samples.'**
  String get radioStats_chartCaption;

  /// No description provided for @radioStats_stripNoise.
  ///
  /// In en, this message translates to:
  /// **'Noise floor: {noiseDbm} dBm'**
  String radioStats_stripNoise(int noiseDbm);

  /// No description provided for @radioStats_stripWaiting.
  ///
  /// In en, this message translates to:
  /// **'Fetching radio stats…'**
  String get radioStats_stripWaiting;

  /// No description provided for @radioStats_settingsTile.
  ///
  /// In en, this message translates to:
  /// **'Radio stats'**
  String get radioStats_settingsTile;

  /// No description provided for @radioStats_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Noise floor, RSSI, SNR, and airtime'**
  String get radioStats_settingsSubtitle;

  /// No description provided for @translation_title.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation_title;

  /// No description provided for @translation_enableTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable translation'**
  String get translation_enableTitle;

  /// No description provided for @translation_enableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Translate incoming messages and allow pre-send translation.'**
  String get translation_enableSubtitle;

  /// No description provided for @translation_composerTitle.
  ///
  /// In en, this message translates to:
  /// **'Translate before sending'**
  String get translation_composerTitle;

  /// No description provided for @translation_composerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Controls the default state of the composer translation icon.'**
  String get translation_composerSubtitle;

  /// No description provided for @translation_autoIncomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-translate incoming messages'**
  String get translation_autoIncomingTitle;

  /// No description provided for @translation_autoIncomingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Translates Messages for notification and for chat or channel automatically.'**
  String get translation_autoIncomingSubtitle;

  /// No description provided for @translation_translateMessage.
  ///
  /// In en, this message translates to:
  /// **'Translate message'**
  String get translation_translateMessage;

  /// No description provided for @translation_targetLanguage.
  ///
  /// In en, this message translates to:
  /// **'Target language'**
  String get translation_targetLanguage;

  /// No description provided for @translation_useAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'Use app language'**
  String get translation_useAppLanguage;

  /// No description provided for @translation_downloadedModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Downloaded model'**
  String get translation_downloadedModelLabel;

  /// No description provided for @translation_presetModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Preset Hugging Face model'**
  String get translation_presetModelLabel;

  /// No description provided for @translation_manualUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Manual model URL'**
  String get translation_manualUrlLabel;

  /// No description provided for @translation_downloadModel.
  ///
  /// In en, this message translates to:
  /// **'Download model'**
  String get translation_downloadModel;

  /// No description provided for @translation_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get translation_downloading;

  /// No description provided for @translation_working.
  ///
  /// In en, this message translates to:
  /// **'Working...'**
  String get translation_working;

  /// No description provided for @translation_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get translation_stop;

  /// No description provided for @translation_mergingChunks.
  ///
  /// In en, this message translates to:
  /// **'Merging downloaded chunks into final file...'**
  String get translation_mergingChunks;

  /// No description provided for @translation_downloadedModels.
  ///
  /// In en, this message translates to:
  /// **'Downloaded models'**
  String get translation_downloadedModels;

  /// No description provided for @translation_deleteModel.
  ///
  /// In en, this message translates to:
  /// **'Delete model'**
  String get translation_deleteModel;

  /// No description provided for @translation_modelDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Translation model downloaded.'**
  String get translation_modelDownloaded;

  /// No description provided for @translation_downloadStopped.
  ///
  /// In en, this message translates to:
  /// **'Download stopped.'**
  String get translation_downloadStopped;

  /// No description provided for @translation_downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String translation_downloadFailed(String error);

  /// No description provided for @translation_enterUrlFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter a model URL first.'**
  String get translation_enterUrlFirst;

  /// No description provided for @scanner_linuxPairingShowPin.
  ///
  /// In en, this message translates to:
  /// **'Show PIN'**
  String get scanner_linuxPairingShowPin;

  /// No description provided for @scanner_linuxPairingHidePin.
  ///
  /// In en, this message translates to:
  /// **'Hide PIN'**
  String get scanner_linuxPairingHidePin;

  /// No description provided for @scanner_linuxPairingPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Pairing PIN'**
  String get scanner_linuxPairingPinTitle;

  /// No description provided for @scanner_linuxPairingPinPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN for {deviceName} (leave blank if none).'**
  String scanner_linuxPairingPinPrompt(String deviceName);

  /// No description provided for @translation_messageTranslation.
  ///
  /// In en, this message translates to:
  /// **'Message translation'**
  String get translation_messageTranslation;

  /// No description provided for @translation_translateBeforeSending.
  ///
  /// In en, this message translates to:
  /// **'Translate before sending'**
  String get translation_translateBeforeSending;

  /// No description provided for @translation_composerEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Messages will be translated before send.'**
  String get translation_composerEnabledHint;

  /// No description provided for @translation_composerDisabledHint.
  ///
  /// In en, this message translates to:
  /// **'Send messages in the original typed language.'**
  String get translation_composerDisabledHint;

  /// No description provided for @translation_translateTo.
  ///
  /// In en, this message translates to:
  /// **'Translate to {language}'**
  String translation_translateTo(String language);

  /// No description provided for @translation_translationOptions.
  ///
  /// In en, this message translates to:
  /// **'Translation options'**
  String get translation_translationOptions;

  /// No description provided for @translation_systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get translation_systemLanguage;

  /// No description provided for @background_serviceTitle.
  ///
  /// In en, this message translates to:
  /// **'MeshCore running'**
  String get background_serviceTitle;

  /// No description provided for @background_serviceText.
  ///
  /// In en, this message translates to:
  /// **'Keeping BLE connected'**
  String get background_serviceText;

  /// No description provided for @appSettings_translationModelDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted {name}'**
  String appSettings_translationModelDeleted(String name);

  /// No description provided for @appSettings_translationModelDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete: {error}'**
  String appSettings_translationModelDeleteFailed(String error);

  /// No description provided for @channels_channelUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update channel: {error}'**
  String channels_channelUpdateFailed(String error);

  /// No description provided for @contact_typeChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get contact_typeChat;

  /// No description provided for @contact_typeRepeater.
  ///
  /// In en, this message translates to:
  /// **'Repeater'**
  String get contact_typeRepeater;

  /// No description provided for @contact_typeRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get contact_typeRoom;

  /// No description provided for @contact_typeSensor.
  ///
  /// In en, this message translates to:
  /// **'Sensor'**
  String get contact_typeSensor;

  /// No description provided for @contact_typeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get contact_typeUnknown;

  /// No description provided for @block_block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block_block;

  /// No description provided for @block_unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get block_unblock;

  /// No description provided for @block_sender.
  ///
  /// In en, this message translates to:
  /// **'Block sender'**
  String get block_sender;

  /// No description provided for @block_blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked {name}'**
  String block_blocked(String name);

  /// No description provided for @block_unblocked.
  ///
  /// In en, this message translates to:
  /// **'Unblocked {name}'**
  String block_unblocked(String name);

  /// No description provided for @block_blockedNameOnly.
  ///
  /// In en, this message translates to:
  /// **'Blocked \"{name}\" across all channels. Name only until we learn their key'**
  String block_blockedNameOnly(String name);

  /// No description provided for @block_settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get block_settingsTitle;

  /// No description provided for @block_settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Users you\'ve blocked'**
  String get block_settingsSubtitle;

  /// No description provided for @block_none.
  ///
  /// In en, this message translates to:
  /// **'No blocked users'**
  String get block_none;

  /// No description provided for @block_noRadio.
  ///
  /// In en, this message translates to:
  /// **'No radio connected'**
  String get block_noRadio;

  /// No description provided for @block_noRadioHint.
  ///
  /// In en, this message translates to:
  /// **'Blocks belong to the radio that holds them. Connect a radio to see and change its blocked list.'**
  String get block_noRadioHint;

  /// No description provided for @block_keysSection.
  ///
  /// In en, this message translates to:
  /// **'Blocked contacts'**
  String get block_keysSection;

  /// No description provided for @block_namesSection.
  ///
  /// In en, this message translates to:
  /// **'Blocked names'**
  String get block_namesSection;

  /// No description provided for @block_namesHint.
  ///
  /// In en, this message translates to:
  /// **'Name-only blocks (channel senders). Each upgrades to a full block once we learn their key.'**
  String get block_namesHint;

  /// No description provided for @block_offloadActive.
  ///
  /// In en, this message translates to:
  /// **'Firmware offload active: blocks sync to this radio'**
  String get block_offloadActive;

  /// No description provided for @block_offloadStoreFull.
  ///
  /// In en, this message translates to:
  /// **'Radio block list full (32): extra blocks stay app-only'**
  String get block_offloadStoreFull;

  /// No description provided for @block_composerNotice.
  ///
  /// In en, this message translates to:
  /// **'You\'ve blocked this contact'**
  String get block_composerNotice;

  /// Persistent banner title shown when the storage/database layer fails to open (#385).
  ///
  /// In en, this message translates to:
  /// **'Message storage unavailable'**
  String get storageUnavailableTitle;

  /// Persistent banner body explaining that storage is unavailable and messages are not being saved (#385).
  ///
  /// In en, this message translates to:
  /// **'Your history is not lost, but the app can\'t open its database, so new messages are NOT being saved. Restart the app after fixing the problem. See the app log for details.'**
  String get storageUnavailableBody;

  /// Title of the persistent banner warning that Android battery optimization may drop the background radio connection (#443).
  ///
  /// In en, this message translates to:
  /// **'Battery optimization is on'**
  String get batteryOptimizationTitle;

  /// Body of the battery-optimization warning banner (#443).
  ///
  /// In en, this message translates to:
  /// **'Android may sleep the app when the screen is off and drop the radio connection. Set this app\'s battery usage to Unrestricted for a reliable background connection.'**
  String get batteryOptimizationBody;

  /// Button that opens the Android battery-optimization settings screen (#443).
  ///
  /// In en, this message translates to:
  /// **'Open battery settings'**
  String get batteryOptimizationOpenSettings;

  /// Tooltip for the button that hides the battery-optimization banner for this session (#443).
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get batteryOptimizationDismiss;

  /// Snackbar shown when the battery-optimization settings screen could not be opened (#443).
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open battery settings'**
  String get batteryOptimizationOpenFailed;

  /// Button selecting every section on the stock config export/import screens (#568).
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get stockConfig_selectAll;

  /// Button clearing every section on the stock config export/import screens (#568).
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get stockConfig_deselectAll;

  /// Config section holding the device's display name (#568).
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get stockConfig_sectionName;

  /// Config section holding the node's key pair (#568).
  ///
  /// In en, this message translates to:
  /// **'Private Identity Key'**
  String get stockConfig_sectionIdentity;

  /// Config section holding LoRa radio parameters (#568).
  ///
  /// In en, this message translates to:
  /// **'Radio Settings'**
  String get stockConfig_sectionRadio;

  /// Config section holding the device's advertised position (#568).
  ///
  /// In en, this message translates to:
  /// **'Position Settings'**
  String get stockConfig_sectionPosition;

  /// Config section holding miscellaneous device preferences (#568).
  ///
  /// In en, this message translates to:
  /// **'Other Settings'**
  String get stockConfig_sectionOther;

  /// Config section holding automatic contact-add preferences (#568).
  ///
  /// In en, this message translates to:
  /// **'Auto Add Settings'**
  String get stockConfig_sectionAutoAdd;

  /// Config section holding channels, with how many there are (#568).
  ///
  /// In en, this message translates to:
  /// **'Channels ({count})'**
  String stockConfig_sectionChannels(int count);

  /// Config section holding contacts, with how many there are (#568).
  ///
  /// In en, this message translates to:
  /// **'Contacts ({count})'**
  String stockConfig_sectionContacts(int count);

  /// Warning shown beside the identity section when exporting (#568).
  ///
  /// In en, this message translates to:
  /// **'Your private key must be kept secret. It should only be exported as a backup.'**
  String get stockConfig_identityWarning;

  /// Abbreviated public key shown under the identity section (#568).
  ///
  /// In en, this message translates to:
  /// **'Public Key: {key}'**
  String stockConfig_publicKeyLabel(String key);

  /// Placeholder shown instead of the private key, which is never displayed (#568).
  ///
  /// In en, this message translates to:
  /// **'Private Key: hidden'**
  String get stockConfig_privateKeyHidden;

  /// Title of the stock config export screen (#574).
  ///
  /// In en, this message translates to:
  /// **'Export Config'**
  String get exportConfig_title;

  /// Banner instructing the user to pick sections to export (#574).
  ///
  /// In en, this message translates to:
  /// **'Please select data to export.'**
  String get exportConfig_instruction;

  /// Note that channels export as a whole, with no per-channel choice (#574).
  ///
  /// In en, this message translates to:
  /// **'All channels will be exported.'**
  String get exportConfig_allChannels;

  /// Note that contacts export as a whole, with no per-contact choice (#574).
  ///
  /// In en, this message translates to:
  /// **'All contacts will be exported.'**
  String get exportConfig_allContacts;

  /// Shown when the user tries to export with every section unchecked (#574).
  ///
  /// In en, this message translates to:
  /// **'Select at least one section to export.'**
  String get exportConfig_nothingSelected;

  /// Explains that an export drops Offband-only contact fields (#574).
  ///
  /// In en, this message translates to:
  /// **'This is the MeshCore stock format, so it cannot carry Offband-only data such as path overrides. Importing this file back into Offband will not restore that data.'**
  String get exportConfig_lossyNotice;

  /// Title of the dialog listing sections that could not be gathered (#574).
  ///
  /// In en, this message translates to:
  /// **'Some sections could not be exported'**
  String get exportConfig_omittedTitle;

  /// Reason line when firmware lacks the feature entirely, so retrying cannot help (#574).
  ///
  /// In en, this message translates to:
  /// **'{section}: this radio\'s firmware was built without it.'**
  String exportConfig_omittedUnsupported(String section);

  /// Reason line when the device did not answer in time (#574).
  ///
  /// In en, this message translates to:
  /// **'{section}: the device did not respond.'**
  String exportConfig_omittedNoReply(String section);

  /// Reason line when the device refused the request (#574).
  ///
  /// In en, this message translates to:
  /// **'{section}: the device refused the request.'**
  String exportConfig_omittedRejected(String section);

  /// Reason line when the value is not known to the app yet (#574).
  ///
  /// In en, this message translates to:
  /// **'{section}: the device has not reported this yet.'**
  String exportConfig_omittedUnavailable(String section);

  /// Confirms writing the file even though some sections are missing (#574).
  ///
  /// In en, this message translates to:
  /// **'Export anyway'**
  String get exportConfig_exportAnyway;

  /// Dismisses the export without writing a file (#574).
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get exportConfig_cancel;

  /// Subject line used when sharing an exported config file (#574).
  ///
  /// In en, this message translates to:
  /// **'MeshCore config'**
  String get exportConfig_shareSubject;

  /// Snackbar shown when writing the export file failed (#574).
  ///
  /// In en, this message translates to:
  /// **'Export failed: {message}'**
  String exportConfig_failed(String message);

  /// Shown when the export screen has no connected radio to read from (#574).
  ///
  /// In en, this message translates to:
  /// **'Connect to a device before exporting.'**
  String get exportConfig_notConnected;

  /// Title of the stock config import screen (#576).
  ///
  /// In en, this message translates to:
  /// **'Import Config'**
  String get importConfig_title;

  /// Banner instructing the user to pick which sections to import (#576).
  ///
  /// In en, this message translates to:
  /// **'Please select data to import.'**
  String get importConfig_instruction;

  /// Button that opens the file picker to load a config file (#576).
  ///
  /// In en, this message translates to:
  /// **'Choose a config file'**
  String get importConfig_chooseFile;

  /// Warning under the identity section, matching the wording stock uses (#576).
  ///
  /// In en, this message translates to:
  /// **'Importing this private key will overwrite your current identity.'**
  String get importConfig_identityWarning;

  /// Explains the additive channel rule, matching stock's wording (#576).
  ///
  /// In en, this message translates to:
  /// **'New channels will be added. Existing channels will not change.'**
  String get importConfig_channelsNote;

  /// Explains the contact upsert rule, matching stock's wording (#576).
  ///
  /// In en, this message translates to:
  /// **'New contacts will be added. Existing contacts will be updated.'**
  String get importConfig_contactsNote;

  /// Shown when the user confirms with nothing checked (#576).
  ///
  /// In en, this message translates to:
  /// **'Select at least one section to import.'**
  String get importConfig_nothingSelected;

  /// Shown when there is no connected radio to import into (#576).
  ///
  /// In en, this message translates to:
  /// **'Connect to a device before importing.'**
  String get importConfig_notConnected;

  /// Shown when the chosen file could not be parsed (#576).
  ///
  /// In en, this message translates to:
  /// **'That file is not a MeshCore config. {message}'**
  String importConfig_parseFailed(String message);

  /// Title of the confirmation shown before a destructive identity import (#576).
  ///
  /// In en, this message translates to:
  /// **'Overwrite this node\'s identity?'**
  String get importConfig_confirmIdentityTitle;

  /// Body of the destructive identity import confirmation (#576).
  ///
  /// In en, this message translates to:
  /// **'The node\'s current identity will be replaced with the one in this file, and every contact\'s record of this node becomes stale. This cannot be undone except by importing the previous key.'**
  String get importConfig_confirmIdentityBody;

  /// Confirms the destructive identity import (#576).
  ///
  /// In en, this message translates to:
  /// **'Overwrite identity'**
  String get importConfig_confirmIdentityAccept;

  /// Dismisses a config import confirmation (#576).
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get importConfig_cancel;

  /// Title of the dialog summarising what an import did (#576).
  ///
  /// In en, this message translates to:
  /// **'Import finished'**
  String get importConfig_resultTitle;

  /// Summary counts after an import. Deliberately says sent, not applied: apart from identity these commands are not confirmed by the device yet (#576).
  ///
  /// In en, this message translates to:
  /// **'Sent {contacts} contacts and {channels} channels to the device.'**
  String importConfig_resultCounts(int contacts, int channels);

  /// Heading above the list of channels that were skipped (#576).
  ///
  /// In en, this message translates to:
  /// **'Channels not imported'**
  String get importConfig_resultSkippedHeading;

  /// Heading above the list of sections that could not be applied (#576).
  ///
  /// In en, this message translates to:
  /// **'Sections not applied'**
  String get importConfig_resultFailedHeading;

  /// Skip reason: stock never overwrites an existing channel (#576).
  ///
  /// In en, this message translates to:
  /// **'already on this device, so it was left unchanged'**
  String get importConfig_reasonAlreadyPresent;

  /// Skip reason: every channel slot is occupied (#576).
  ///
  /// In en, this message translates to:
  /// **'no free channel slot on the device'**
  String get importConfig_reasonNoFreeSlot;

  /// Skip reason: the channel list was mid-sync, so no slot could be trusted to be free (#1021).
  ///
  /// In en, this message translates to:
  /// **'channels were still being read from the radio; import again in a moment'**
  String get importConfig_reasonChannelsSyncing;

  /// Failure reason: the file did not contain the section (#576).
  ///
  /// In en, this message translates to:
  /// **'not present in this file'**
  String get importConfig_reasonAbsentFromFile;

  /// Failure reason: no answer from the device (#576).
  ///
  /// In en, this message translates to:
  /// **'the device did not respond'**
  String get importConfig_reasonNoReply;

  /// Failure reason: firmware lacks the feature entirely (#576).
  ///
  /// In en, this message translates to:
  /// **'this radio\'s firmware was built without it'**
  String get importConfig_reasonUnsupported;

  /// Failure reason: the device refused the request (#576).
  ///
  /// In en, this message translates to:
  /// **'the device refused it'**
  String get importConfig_reasonRejected;

  /// Failure reason: no supported way to write the value (#576).
  ///
  /// In en, this message translates to:
  /// **'this app cannot write every value in it'**
  String get importConfig_reasonNotWritable;

  /// One line pairing a channel or section with why it was skipped (#576).
  ///
  /// In en, this message translates to:
  /// **'{item}: {reason}'**
  String importConfig_entryLine(String item, String reason);

  /// Dismisses the import result dialog (#576).
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get importConfig_close;

  /// Settings entry opening the config export screen (#568).
  ///
  /// In en, this message translates to:
  /// **'Export Config'**
  String get settings_exportConfig;

  /// Settings entry opening the config import screen (#568).
  ///
  /// In en, this message translates to:
  /// **'Import Config'**
  String get settings_importConfig;

  /// Explains what the config export and import entries do (#568).
  ///
  /// In en, this message translates to:
  /// **'Back up or restore contacts, channels, radio settings and identity, in the MeshCore stock format.'**
  String get settings_configBackupSubtitle;

  /// Persistent banner title when the radio sent fewer contacts than it reported (#668).
  ///
  /// In en, this message translates to:
  /// **'Contact sync incomplete'**
  String get contactSyncShortfallTitle;

  /// Persistent banner body for a short contact sync (#668).
  ///
  /// In en, this message translates to:
  /// **'The radio reported {declared} contacts; after checking again the app has {received}. Your saved contacts were kept.'**
  String contactSyncShortfallBody(int declared, int received);

  /// Persistent banner body for a contact sync whose total the radio did not report (#668).
  ///
  /// In en, this message translates to:
  /// **'The radio did not report how many contacts it holds; after checking again the app has {received}. Your saved contacts were kept.'**
  String contactSyncShortfallBodyNoTotal(int received);

  /// Dialog title after the automatic retry of a short contact sync was also short (#668).
  ///
  /// In en, this message translates to:
  /// **'Contact sync still incomplete'**
  String get contactSyncDecisionTitle;

  /// Dialog body asking whether to keep saved contacts or accept the radio's shorter list (#668).
  ///
  /// In en, this message translates to:
  /// **'After checking again the app still has only {received} of the radio\'s contacts. Keep your saved contacts, or use the radio\'s list? Using the radio\'s list removes {removed} contacts from this app.'**
  String contactSyncDecisionBody(int received, int removed);

  /// Default dialog action: keep the saved contact list after a short sync (#668).
  ///
  /// In en, this message translates to:
  /// **'Keep my contacts'**
  String get contactSyncKeep;

  /// Dialog action: replace the saved contacts with the radio's shorter list (#668).
  ///
  /// In en, this message translates to:
  /// **'Use the radio\'s list'**
  String get contactSyncUseRadio;

  /// Extra sentence on the short-sync banner and dialog: saved contacts the radio answered 'not found' for (#764).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved contact is no longer on the radio.} other{{count} saved contacts are no longer on the radio.}}'**
  String contactSyncConfirmedGone(int count);

  /// No description provided for @discoverRegions_title.
  ///
  /// In en, this message translates to:
  /// **'Discover Regions'**
  String get discoverRegions_title;

  /// No description provided for @discoverRegions_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Find the flood regions this repeater carries.'**
  String get discoverRegions_subtitle;

  /// No description provided for @discoverRegions_loading.
  ///
  /// In en, this message translates to:
  /// **'Discovering regions from {name}...'**
  String discoverRegions_loading(String name);

  /// No description provided for @discoverRegions_source.
  ///
  /// In en, this message translates to:
  /// **'Regions carried by {name}'**
  String discoverRegions_source(String name);

  /// No description provided for @discoverRegions_empty.
  ///
  /// In en, this message translates to:
  /// **'{name} advertises no flood regions.'**
  String discoverRegions_empty(String name);

  /// No description provided for @discoverRegions_timeout.
  ///
  /// In en, this message translates to:
  /// **'No response from {name}. The repeater may be out of range.'**
  String discoverRegions_timeout(String name);

  /// No description provided for @discoverRegions_error.
  ///
  /// In en, this message translates to:
  /// **'Could not discover regions.'**
  String get discoverRegions_error;

  /// No description provided for @discoverRegions_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get discoverRegions_retry;

  /// No description provided for @setRegionScope_menu.
  ///
  /// In en, this message translates to:
  /// **'Set Region Scope'**
  String get setRegionScope_menu;

  /// No description provided for @setRegionScope_title.
  ///
  /// In en, this message translates to:
  /// **'Region scope for {channel}'**
  String setRegionScope_title(String channel);

  /// No description provided for @setRegionScope_discover.
  ///
  /// In en, this message translates to:
  /// **'Discover from repeater'**
  String get setRegionScope_discover;

  /// No description provided for @setRegionScope_none.
  ///
  /// In en, this message translates to:
  /// **'None (unscoped)'**
  String get setRegionScope_none;

  /// No description provided for @setRegionScope_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get setRegionScope_save;

  /// No description provided for @setRegionScope_searchRepeaters.
  ///
  /// In en, this message translates to:
  /// **'Search repeaters'**
  String get setRegionScope_searchRepeaters;

  /// No description provided for @setRegionScope_pathNote.
  ///
  /// In en, this message translates to:
  /// **'You can only discover regions from a repeater you have a stored path to.'**
  String get setRegionScope_pathNote;

  /// No description provided for @setRegionScope_noPath.
  ///
  /// In en, this message translates to:
  /// **'No stored path'**
  String get setRegionScope_noPath;

  /// Banner on a region-scoped channel; tapping it opens Set Region Scope (#1258).
  ///
  /// In en, this message translates to:
  /// **'Messages ride region {name}'**
  String setRegionScope_banner(String name);

  /// No description provided for @setRegionScope_bannerDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get setRegionScope_bannerDismiss;

  /// No description provided for @storage_title.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storage_title;

  /// Current size of the message database on this device (#962).
  ///
  /// In en, this message translates to:
  /// **'Message database: {size}'**
  String storage_databaseSize(String size);

  /// Explains what the Clear Stale History action does (#962).
  ///
  /// In en, this message translates to:
  /// **'When your history moves to the new format, the old copy is kept for 30 days and then cleared on its own. You can clear it now instead.'**
  String get storage_staleHint;

  /// No description provided for @storage_clearStaleNow.
  ///
  /// In en, this message translates to:
  /// **'Clear Stale History Now'**
  String get storage_clearStaleNow;

  /// No description provided for @storage_working.
  ///
  /// In en, this message translates to:
  /// **'Clearing...'**
  String get storage_working;

  /// No description provided for @storage_resultNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to clear.'**
  String get storage_resultNothing;

  /// Result of a successful stale-history clear (#962).
  ///
  /// In en, this message translates to:
  /// **'Cleared {count} old copies, {size} returned.'**
  String storage_resultCleared(int count, String size);

  /// Reported when the clear kept a copy back because its messages could not be verified against the new format (#962, owner decision: the button reports refusals rather than only logging them).
  ///
  /// In en, this message translates to:
  /// **'Kept {count} that could not be verified. Your messages are intact; nothing was deleted for those.'**
  String storage_resultRefused(int count);

  /// No description provided for @storage_confirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear stale history?'**
  String get storage_confirmTitle;

  /// Body of the confirmation shown before clearing stale history. The size is approximate because VACUUM's real figure depends on page rounding (#962).
  ///
  /// In en, this message translates to:
  /// **'This removes {count} old copies of history that has already moved to the new format, freeing about {size}.'**
  String storage_confirmBody(int count, String size);

  /// Reassurance in the clear confirmation: this deletes duplicate copies, not history (#962).
  ///
  /// In en, this message translates to:
  /// **'Your messages are not affected. All {count} stay.'**
  String storage_confirmSafe(int count);

  /// No description provided for @storage_confirmIrreversible.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get storage_confirmIrreversible;

  /// Shown when the preview already knows a copy will be refused, so the user hears it before the press rather than after (#962).
  ///
  /// In en, this message translates to:
  /// **'{count} will be kept back because its messages could not be verified. This cannot be undone.'**
  String storage_confirmKeptBack(int count);

  /// Confirm button. Carries the count so the scope is the last thing read before the tap (#962).
  ///
  /// In en, this message translates to:
  /// **'Clear {count} copies'**
  String storage_confirmAction(int count);

  /// Shown when the clear threw. It must not claim nothing happened, because the sweep deletes per key and may have cleared some before failing (#962).
  ///
  /// In en, this message translates to:
  /// **'Could not finish, and some old copies may already have been cleared. Nothing was deleted that was not verified first, so your messages are intact.'**
  String get storage_resultFailed;

  /// Persistent message when a tapped or opened meshcore:// link cannot be parsed (#1289).
  ///
  /// In en, this message translates to:
  /// **'This link isn\'t a channel or contact that Offband can add.'**
  String get link_invalid;

  /// Persistent message when a share link arrives with no radio connected. The link is held until a radio connects (#1289).
  ///
  /// In en, this message translates to:
  /// **'Connect a radio to add {name}. You\'ll be asked to confirm once it\'s connected.'**
  String link_waitingForRadio(String name);

  /// As link_waitingForRadio, for a contact advert link, which carries no readable name (#1289).
  ///
  /// In en, this message translates to:
  /// **'Connect a radio to add this contact. You\'ll be asked to confirm once it\'s connected.'**
  String get link_waitingForRadioContact;

  /// Title of the confirmation for a tapped contact advert link (#1289).
  ///
  /// In en, this message translates to:
  /// **'Add Contact'**
  String get link_addContactTitle;

  /// Confirmation body for a tapped meshcore:// contact advert link. The name is inside the signed advert, so it cannot be shown here (#1289).
  ///
  /// In en, this message translates to:
  /// **'Add the contact in this link to your radio?'**
  String get link_importAdvertConfirm;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bg',
    'de',
    'en',
    'es',
    'fr',
    'hu',
    'it',
    'ja',
    'ko',
    'nl',
    'pl',
    'pt',
    'ru',
    'sk',
    'sl',
    'sv',
    'uk',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bg':
      return AppLocalizationsBg();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hu':
      return AppLocalizationsHu();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'sl':
      return AppLocalizationsSl();
    case 'sv':
      return AppLocalizationsSv();
    case 'uk':
      return AppLocalizationsUk();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
