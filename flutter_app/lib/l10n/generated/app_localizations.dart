import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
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
/// import 'generated/app_localizations.dart';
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
    Locale('en'),
    Locale('ja'),
    Locale('ja', 'JP'),
    Locale('ko'),
    Locale('ko', 'KR'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    Locale.fromSubtags(
      languageCode: 'zh',
      countryCode: 'CN',
      scriptCode: 'Hans',
    ),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    Locale.fromSubtags(
      languageCode: 'zh',
      countryCode: 'HK',
      scriptCode: 'Hant',
    ),
    Locale.fromSubtags(
      languageCode: 'zh',
      countryCode: 'TW',
      scriptCode: 'Hant',
    ),
  ];

  /// Restaurant
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get m000;

  /// Transport
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get m001;

  /// Stay
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get m002;

  /// Shopping
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get m003;

  /// Sightseeing
  ///
  /// In en, this message translates to:
  /// **'Sightseeing'**
  String get m004;

  /// Everyday
  ///
  /// In en, this message translates to:
  /// **'Everyday'**
  String get m005;

  /// Coffee
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get m006;

  /// One coffee, please.
  ///
  /// In en, this message translates to:
  /// **'One coffee, please.'**
  String get m007;

  /// Takeaway / to go
  ///
  /// In en, this message translates to:
  /// **'Takeaway / to go'**
  String get m008;

  /// To go, please.
  ///
  /// In en, this message translates to:
  /// **'To go, please.'**
  String get m009;

  /// Gimbap
  ///
  /// In en, this message translates to:
  /// **'Gimbap'**
  String get m010;

  /// One gimbap, please.
  ///
  /// In en, this message translates to:
  /// **'One gimbap, please.'**
  String get m011;

  /// Menu
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get m012;

  /// Could I see the menu?
  ///
  /// In en, this message translates to:
  /// **'Could I see the menu?'**
  String get m013;

  /// Water
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get m014;

  /// Some water, please.
  ///
  /// In en, this message translates to:
  /// **'Some water, please.'**
  String get m015;

  /// Exit
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get m016;

  /// Where is the exit?
  ///
  /// In en, this message translates to:
  /// **'Where is the exit?'**
  String get m017;

  /// Parking
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get m018;

  /// Can I park here?
  ///
  /// In en, this message translates to:
  /// **'Can I park here?'**
  String get m019;

  /// Subway
  ///
  /// In en, this message translates to:
  /// **'Subway'**
  String get m020;

  /// Where is the subway station?
  ///
  /// In en, this message translates to:
  /// **'Where is the subway station?'**
  String get m021;

  /// Ticket
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get m022;

  /// One ticket, please.
  ///
  /// In en, this message translates to:
  /// **'One ticket, please.'**
  String get m023;

  /// Reservation
  ///
  /// In en, this message translates to:
  /// **'Reservation'**
  String get m024;

  /// I have a reservation.
  ///
  /// In en, this message translates to:
  /// **'I have a reservation.'**
  String get m025;

  /// Room
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get m026;

  /// Do you have a room available?
  ///
  /// In en, this message translates to:
  /// **'Do you have a room available?'**
  String get m027;

  /// Luggage
  ///
  /// In en, this message translates to:
  /// **'Luggage'**
  String get m028;

  /// Could I leave my luggage here?
  ///
  /// In en, this message translates to:
  /// **'Could I leave my luggage here?'**
  String get m029;

  /// Key
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get m030;

  /// I lost my key.
  ///
  /// In en, this message translates to:
  /// **'I lost my key.'**
  String get m031;

  /// Pharmacy
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get m032;

  /// Is there a pharmacy nearby?
  ///
  /// In en, this message translates to:
  /// **'Is there a pharmacy nearby?'**
  String get m033;

  /// Open for business
  ///
  /// In en, this message translates to:
  /// **'Open for business'**
  String get m034;

  /// We are open now.
  ///
  /// In en, this message translates to:
  /// **'We are open now.'**
  String get m035;

  /// Convenience store
  ///
  /// In en, this message translates to:
  /// **'Convenience store'**
  String get m036;

  /// I am going to the convenience store.
  ///
  /// In en, this message translates to:
  /// **'I am going to the convenience store.'**
  String get m037;

  /// Payment / checkout
  ///
  /// In en, this message translates to:
  /// **'Payment / checkout'**
  String get m038;

  /// I would like to pay, please.
  ///
  /// In en, this message translates to:
  /// **'I would like to pay, please.'**
  String get m039;

  /// Price
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get m040;

  /// How much is it?
  ///
  /// In en, this message translates to:
  /// **'How much is it?'**
  String get m041;

  /// Entrance
  ///
  /// In en, this message translates to:
  /// **'Entrance'**
  String get m042;

  /// Where is the entrance?
  ///
  /// In en, this message translates to:
  /// **'Where is the entrance?'**
  String get m043;

  /// Photo
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get m044;

  /// May I take a photo?
  ///
  /// In en, this message translates to:
  /// **'May I take a photo?'**
  String get m045;

  /// Museum
  ///
  /// In en, this message translates to:
  /// **'Museum'**
  String get m046;

  /// I would like to go to the museum.
  ///
  /// In en, this message translates to:
  /// **'I would like to go to the museum.'**
  String get m047;

  /// Map
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get m048;

  /// Could I see a map?
  ///
  /// In en, this message translates to:
  /// **'Could I see a map?'**
  String get m049;

  /// Hello
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get m050;

  /// Hello.
  ///
  /// In en, this message translates to:
  /// **'Hello.'**
  String get m051;

  /// Thank you
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get m052;

  /// Thank you.
  ///
  /// In en, this message translates to:
  /// **'Thank you.'**
  String get m053;

  /// I am sorry
  ///
  /// In en, this message translates to:
  /// **'I am sorry'**
  String get m054;

  /// I am sorry.
  ///
  /// In en, this message translates to:
  /// **'I am sorry.'**
  String get m055;

  /// Restroom
  ///
  /// In en, this message translates to:
  /// **'Restroom'**
  String get m056;

  /// Where is the restroom?
  ///
  /// In en, this message translates to:
  /// **'Where is the restroom?'**
  String get m057;

  /// Saved data could not be read. Original data is preserved. Saving is paused; use Settings to confirm a fresh start.
  ///
  /// In en, this message translates to:
  /// **'Saved data could not be read. Original data is preserved. Saving is paused; use Settings to confirm a fresh start.'**
  String get m059;

  /// Not learned
  ///
  /// In en, this message translates to:
  /// **'Not learned'**
  String get m062;

  /// Review needed · due now
  ///
  /// In en, this message translates to:
  /// **'Review needed · due now'**
  String get m063;

  /// Review due
  ///
  /// In en, this message translates to:
  /// **'Review due'**
  String get m064;

  /// Review needed · due in 10 min
  ///
  /// In en, this message translates to:
  /// **'Review needed · due in 10 min'**
  String get m065;

  /// Review completed
  ///
  /// In en, this message translates to:
  /// **'Review completed'**
  String get m066;

  /// Review scheduled
  ///
  /// In en, this message translates to:
  /// **'Review scheduled'**
  String get m067;

  /// Marked as known
  ///
  /// In en, this message translates to:
  /// **'Marked as known'**
  String get m068;

  /// Learn a card first
  ///
  /// In en, this message translates to:
  /// **'Learn a card first'**
  String get m071;

  /// Could not save. Keep the app open and try again.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Keep the app open and try again.'**
  String get m073;

  /// Ganpan · Korean, around you
  ///
  /// In en, this message translates to:
  /// **'Ganpan · Korean, around you'**
  String get m074;

  /// Korean audio uses your device voice.
  ///
  /// In en, this message translates to:
  /// **'Korean audio uses your device voice.'**
  String get m075;

  /// Nothing to read. Choose a Korean word or sentence.
  ///
  /// In en, this message translates to:
  /// **'Nothing to read. Choose a Korean word or sentence.'**
  String get m077;

  /// Preparing Korean audio…
  ///
  /// In en, this message translates to:
  /// **'Preparing Korean audio…'**
  String get m078;

  /// Preparing English audio…
  ///
  /// In en, this message translates to:
  /// **'Preparing English audio…'**
  String get m079;

  /// Korean
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get m080;

  /// English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get m081;

  /// {p0} voice is unavailable. Add a {p0} system voice, reopen the browser and retry. Listening lessons also offer Show text.
  ///
  /// In en, this message translates to:
  /// **'{p0} voice is unavailable. Add a {p0} system voice, reopen the browser and retry. Listening lessons also offer Show text.'**
  String m082(String p0);

  /// {p0} voice is unavailable. In device Settings, open Text-to-speech output, enable an engine and install {p0} voice data, then retry.
  ///
  /// In en, this message translates to:
  /// **'{p0} voice is unavailable. In device Settings, open Text-to-speech output, enable an engine and install {p0} voice data, then retry.'**
  String m083(String p0);

  /// Playing {p0} audio. Tap the same Listen button to stop.
  ///
  /// In en, this message translates to:
  /// **'Playing {p0} audio. Tap the same Listen button to stop.'**
  String m087(String p0);

  /// Audio finished.
  ///
  /// In en, this message translates to:
  /// **'Audio finished.'**
  String get m088;

  /// Audio stopped.
  ///
  /// In en, this message translates to:
  /// **'Audio stopped.'**
  String get m089;

  /// Voice playback failed. Check {p0} voice data and media volume, then retry.
  ///
  /// In en, this message translates to:
  /// **'Voice playback failed. Check {p0} voice data and media volume, then retry.'**
  String m090(String p0);

  /// Voice playback could not start. Check the device TTS engine and {p0} voice data, then retry.
  ///
  /// In en, this message translates to:
  /// **'Voice playback could not start. Check the device TTS engine and {p0} voice data, then retry.'**
  String m091(String p0);

  /// {p0} voice requested. Tap the same Listen button to stop.
  ///
  /// In en, this message translates to:
  /// **'{p0} voice requested. Tap the same Listen button to stop.'**
  String m092(String p0);

  /// Voice playback failed to finish. Please retry.
  ///
  /// In en, this message translates to:
  /// **'Voice playback failed to finish. Please retry.'**
  String get m093;

  /// Text-to-speech is unavailable on this device. Check the TTS engine and {p0} voice data, then retry.
  ///
  /// In en, this message translates to:
  /// **'Text-to-speech is unavailable on this device. Check the TTS engine and {p0} voice data, then retry.'**
  String m094(String p0);

  /// Checking microphone and speech recognition…
  ///
  /// In en, this message translates to:
  /// **'Checking microphone and speech recognition…'**
  String get m095;

  /// No speech recognized. Try again in a quiet place.
  ///
  /// In en, this message translates to:
  /// **'No speech recognized. Try again in a quiet place.'**
  String get m096;

  /// Recognition complete.
  ///
  /// In en, this message translates to:
  /// **'Recognition complete.'**
  String get m097;

  /// Microphone permission denied. Enable it in device settings.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission denied. Enable it in device settings.'**
  String get m098;

  /// Speech recognition failed ({p0}). Check your connection and try again.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition failed ({p0}). Check your connection and try again.'**
  String m099(String p0);

  /// Speech recognition is unavailable or permission was denied. Enable microphone access in settings or use a supported device.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is unavailable or permission was denied. Enable microphone access in settings or use a supported device.'**
  String get m100;

  /// The selected recognition language is not installed on this device.
  ///
  /// In en, this message translates to:
  /// **'The selected recognition language is not installed on this device.'**
  String get m101;

  /// Listening… Speak a short phrase.
  ///
  /// In en, this message translates to:
  /// **'Listening… Speak a short phrase.'**
  String get m102;

  /// No speech recognized. Please try again.
  ///
  /// In en, this message translates to:
  /// **'No speech recognized. Please try again.'**
  String get m103;

  /// Speech recognition could not start. Check permissions, device support and network.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition could not start. Check permissions, device support and network.'**
  String get m104;

  /// Audio and microphone stopped.
  ///
  /// In en, this message translates to:
  /// **'Audio and microphone stopped.'**
  String get m105;

  /// Your first day in Korea
  ///
  /// In en, this message translates to:
  /// **'Your first day in Korea'**
  String get m106;

  /// Small signs. Big discoveries.
  ///
  /// In en, this message translates to:
  /// **'Small signs. Big discoveries.'**
  String get m107;

  /// From morning coffee to the subway exit. Ten words you will see around Korea.
  ///
  /// In en, this message translates to:
  /// **'From morning coffee to the subway exit. Ten words you will see around Korea.'**
  String get m108;

  /// Coffee, to go
  ///
  /// In en, this message translates to:
  /// **'Coffee, to go'**
  String get m109;

  /// Cafe essentials
  ///
  /// In en, this message translates to:
  /// **'Cafe essentials'**
  String get m110;

  /// Find your coffee and ask for your order to go.
  ///
  /// In en, this message translates to:
  /// **'Find your coffee and ask for your order to go.'**
  String get m111;

  /// Cafe
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get m112;

  /// A taste of Korea
  ///
  /// In en, this message translates to:
  /// **'A taste of Korea'**
  String get m113;

  /// Food & restaurants
  ///
  /// In en, this message translates to:
  /// **'Food & restaurants'**
  String get m114;

  /// Recognize a gimbap shop and find the menu.
  ///
  /// In en, this message translates to:
  /// **'Recognize a gimbap shop and find the menu.'**
  String get m115;

  /// Food
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get m116;

  /// Neighborhood essentials
  ///
  /// In en, this message translates to:
  /// **'Neighborhood essentials'**
  String get m117;

  /// Shopping & pharmacies
  ///
  /// In en, this message translates to:
  /// **'Shopping & pharmacies'**
  String get m118;

  /// Spot a pharmacy and know whether a shop is open.
  ///
  /// In en, this message translates to:
  /// **'Spot a pharmacy and know whether a shop is open.'**
  String get m119;

  /// Everyday essentials
  ///
  /// In en, this message translates to:
  /// **'Everyday essentials'**
  String get m120;

  /// Convenience stores
  ///
  /// In en, this message translates to:
  /// **'Convenience stores'**
  String get m121;

  /// Find a convenience store and recognize where to pay.
  ///
  /// In en, this message translates to:
  /// **'Find a convenience store and recognize where to pay.'**
  String get m122;

  /// Convenience
  ///
  /// In en, this message translates to:
  /// **'Convenience'**
  String get m123;

  /// Find your way
  ///
  /// In en, this message translates to:
  /// **'Find your way'**
  String get m124;

  /// Transport & street
  ///
  /// In en, this message translates to:
  /// **'Transport & street'**
  String get m125;

  /// Recognize exits and parking signs.
  ///
  /// In en, this message translates to:
  /// **'Recognize exits and parking signs.'**
  String get m126;

  /// A neighborhood café
  ///
  /// In en, this message translates to:
  /// **'A neighborhood café'**
  String get m128;

  /// Look for this word when you need a coffee stop. Often paired with the name of the café.
  ///
  /// In en, this message translates to:
  /// **'Look for this word when you need a coffee stop. Often paired with the name of the café.'**
  String get m129;

  /// On the café window
  ///
  /// In en, this message translates to:
  /// **'On the café window'**
  String get m130;

  /// On a food or café sign, 포장 means you can take your order away. It can also mean packaging in other contexts.
  ///
  /// In en, this message translates to:
  /// **'On a food or café sign, 포장 means you can take your order away. It can also mean packaging in other contexts.'**
  String get m131;

  /// A small food shop
  ///
  /// In en, this message translates to:
  /// **'A small food shop'**
  String get m132;

  /// A Korean seaweed rice roll with fillings. This sign usually means a quick, casual place to eat.
  ///
  /// In en, this message translates to:
  /// **'A Korean seaweed rice roll with fillings. This sign usually means a quick, casual place to eat.'**
  String get m133;

  /// Outside a restaurant
  ///
  /// In en, this message translates to:
  /// **'Outside a restaurant'**
  String get m134;

  /// A familiar loanword. Look for 메뉴 near the entrance to check what a restaurant serves.
  ///
  /// In en, this message translates to:
  /// **'A familiar loanword. Look for 메뉴 near the entrance to check what a restaurant serves.'**
  String get m135;

  /// A green pharmacy sign
  ///
  /// In en, this message translates to:
  /// **'A green pharmacy sign'**
  String get m136;

  /// 약 means medicine. The green cross is a common visual clue for a pharmacy.
  ///
  /// In en, this message translates to:
  /// **'약 means medicine. The green cross is a common visual clue for a pharmacy.'**
  String get m137;

  /// A shop window
  ///
  /// In en, this message translates to:
  /// **'A shop window'**
  String get m138;

  /// The business is currently open. 중 means an activity is in progress.
  ///
  /// In en, this message translates to:
  /// **'The business is currently open. 중 means an activity is in progress.'**
  String get m139;

  /// I’m going to the convenience store.
  ///
  /// In en, this message translates to:
  /// **'I’m going to the convenience store.'**
  String get m140;

  /// An everyday convenience store
  ///
  /// In en, this message translates to:
  /// **'An everyday convenience store'**
  String get m141;

  /// A small store for snacks, drinks and daily essentials. Many are open late or around the clock.
  ///
  /// In en, this message translates to:
  /// **'A small store for snacks, drinks and daily essentials. Many are open late or around the clock.'**
  String get m142;

  /// I’d like to pay, please.
  ///
  /// In en, this message translates to:
  /// **'I’d like to pay, please.'**
  String get m143;

  /// At the checkout counter
  ///
  /// In en, this message translates to:
  /// **'At the checkout counter'**
  String get m144;

  /// In a shop, 계산 marks where to pay. In other contexts, it can mean calculation.
  ///
  /// In en, this message translates to:
  /// **'In a shop, 계산 marks where to pay. In other contexts, it can mean calculation.'**
  String get m145;

  /// In a subway station
  ///
  /// In en, this message translates to:
  /// **'In a subway station'**
  String get m146;

  /// Look for 출구 and an exit number to find your way out. The opposite is 입구, entrance.
  ///
  /// In en, this message translates to:
  /// **'Look for 출구 and an exit number to find your way out. The opposite is 입구, entrance.'**
  String get m147;

  /// At a parking entrance
  ///
  /// In en, this message translates to:
  /// **'At a parking entrance'**
  String get m148;

  /// 주차 indicates parking. 주차금지 means no parking, so look carefully for the full expression.
  ///
  /// In en, this message translates to:
  /// **'주차 indicates parking. 주차금지 means no parking, so look carefully for the full expression.'**
  String get m149;

  /// Food & Cafe
  ///
  /// In en, this message translates to:
  /// **'Food & Cafe'**
  String get m156;

  /// Order a little Korean, every day.
  ///
  /// In en, this message translates to:
  /// **'Order a little Korean, every day.'**
  String get m157;

  /// Transportation
  ///
  /// In en, this message translates to:
  /// **'Transportation'**
  String get m158;

  /// Find your way around Korea.
  ///
  /// In en, this message translates to:
  /// **'Find your way around Korea.'**
  String get m159;

  /// Read the signs and pay with confidence.
  ///
  /// In en, this message translates to:
  /// **'Read the signs and pay with confidence.'**
  String get m160;

  /// Everyday Places
  ///
  /// In en, this message translates to:
  /// **'Everyday Places'**
  String get m161;

  /// Recognize useful places nearby.
  ///
  /// In en, this message translates to:
  /// **'Recognize useful places nearby.'**
  String get m162;

  /// Travel & Accommodation
  ///
  /// In en, this message translates to:
  /// **'Travel & Accommodation'**
  String get m163;

  /// Explore, check in and settle in.
  ///
  /// In en, this message translates to:
  /// **'Explore, check in and settle in.'**
  String get m164;

  /// Daily Expressions
  ///
  /// In en, this message translates to:
  /// **'Daily Expressions'**
  String get m165;

  /// Small phrases for everyday connections.
  ///
  /// In en, this message translates to:
  /// **'Small phrases for everyday connections.'**
  String get m166;

  /// What does this sign word mean? → {p0}
  ///
  /// In en, this message translates to:
  /// **'What does this sign word mean? → {p0}'**
  String m167(String p0);

  /// Learn this word, then check its meaning.
  ///
  /// In en, this message translates to:
  /// **'Learn this word, then check its meaning.'**
  String get m168;

  /// Listen. Which English meaning matches?
  ///
  /// In en, this message translates to:
  /// **'Listen. Which English meaning matches?'**
  String get m169;

  /// Read the signs
  ///
  /// In en, this message translates to:
  /// **'Read the signs'**
  String get m170;

  /// Build your words
  ///
  /// In en, this message translates to:
  /// **'Build your words'**
  String get m171;

  /// Listen closely
  ///
  /// In en, this message translates to:
  /// **'Listen closely'**
  String get m172;

  /// Complete the phrase
  ///
  /// In en, this message translates to:
  /// **'Complete the phrase'**
  String get m173;

  /// Field checkpoint
  ///
  /// In en, this message translates to:
  /// **'Field checkpoint'**
  String get m174;

  /// {p0} questions · 80% to pass
  ///
  /// In en, this message translates to:
  /// **'{p0} questions · 80% to pass'**
  String m175(String p0);

  /// Good morning!
  ///
  /// In en, this message translates to:
  /// **'Good morning!'**
  String get m176;

  /// Good afternoon!
  ///
  /// In en, this message translates to:
  /// **'Good afternoon!'**
  String get m177;

  /// Good evening!
  ///
  /// In en, this message translates to:
  /// **'Good evening!'**
  String get m178;

  /// Complete “{p0}” with at least 80% to unlock this stage.
  ///
  /// In en, this message translates to:
  /// **'Complete “{p0}” with at least 80% to unlock this stage.'**
  String m179(String p0);

  /// Your adventure continues
  ///
  /// In en, this message translates to:
  /// **'Your adventure continues'**
  String get m180;

  /// CHAPTER 01 · DISCOVER
  ///
  /// In en, this message translates to:
  /// **'CHAPTER 01 · DISCOVER'**
  String get m181;

  /// Listen & put it together
  ///
  /// In en, this message translates to:
  /// **'Listen & put it together'**
  String get m182;

  /// Your learning field
  ///
  /// In en, this message translates to:
  /// **'Your learning field'**
  String get m183;

  /// Complete · play again
  ///
  /// In en, this message translates to:
  /// **'Complete · play again'**
  String get m184;

  /// Tap for unlock info
  ///
  /// In en, this message translates to:
  /// **'Tap for unlock info'**
  String get m185;

  /// {p0} little challenges
  ///
  /// In en, this message translates to:
  /// **'{p0} little challenges'**
  String m186(String p0);

  /// Stage {p0}. {p1}. {p2}
  ///
  /// In en, this message translates to:
  /// **'Stage {p0}. {p1}. {p2}'**
  String m187(String p0, String p1, String p2);

  /// Tap for the unlock condition
  ///
  /// In en, this message translates to:
  /// **'Tap for the unlock condition'**
  String get m188;

  /// Practice this stage again
  ///
  /// In en, this message translates to:
  /// **'Practice this stage again'**
  String get m189;

  /// Open stage
  ///
  /// In en, this message translates to:
  /// **'Open stage'**
  String get m190;

  /// Stage data could not be read. Original data is preserved; stage saving is paused. Your existing learning records are unaffected.
  ///
  /// In en, this message translates to:
  /// **'Stage data could not be read. Original data is preserved; stage saving is paused. Your existing learning records are unaffected.'**
  String get m198;

  /// Could not save stage progress. Keep the app open and try again.
  ///
  /// In en, this message translates to:
  /// **'Could not save stage progress. Keep the app open and try again.'**
  String get m199;

  /// Korean voice requested
  ///
  /// In en, this message translates to:
  /// **'Korean voice requested'**
  String get m200;

  /// Playing Korean audio
  ///
  /// In en, this message translates to:
  /// **'Playing Korean audio'**
  String get m201;

  /// Stage result
  ///
  /// In en, this message translates to:
  /// **'Stage result'**
  String get m202;

  /// Stage complete!
  ///
  /// In en, this message translates to:
  /// **'Stage complete!'**
  String get m203;

  /// Keep going — try again
  ///
  /// In en, this message translates to:
  /// **'Keep going — try again'**
  String get m204;

  /// Unlocked: {p0}
  ///
  /// In en, this message translates to:
  /// **'Unlocked: {p0}'**
  String m205(String p0);

  /// You completed this field. Revisit any stage to practice.
  ///
  /// In en, this message translates to:
  /// **'You completed this field. Revisit any stage to practice.'**
  String get m206;

  /// 80% is needed to pass. Your completed stages stay unlocked.
  ///
  /// In en, this message translates to:
  /// **'80% is needed to pass. Your completed stages stay unlocked.'**
  String get m207;

  /// Missed content is also available in Review.
  ///
  /// In en, this message translates to:
  /// **'Missed content is also available in Review.'**
  String get m208;

  /// Next stage
  ///
  /// In en, this message translates to:
  /// **'Next stage'**
  String get m209;

  /// Practice again
  ///
  /// In en, this message translates to:
  /// **'Practice again'**
  String get m210;

  /// Try again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get m211;

  /// Back to path
  ///
  /// In en, this message translates to:
  /// **'Back to path'**
  String get m212;

  /// Ready to check
  ///
  /// In en, this message translates to:
  /// **'Ready to check'**
  String get m213;

  /// Listen in Korean
  ///
  /// In en, this message translates to:
  /// **'Listen in Korean'**
  String get m214;

  /// Listen before answering, or choose the text alternative. Text is never revealed automatically.
  ///
  /// In en, this message translates to:
  /// **'Listen before answering, or choose the text alternative. Text is never revealed automatically.'**
  String get m215;

  /// Show text instead of audio
  ///
  /// In en, this message translates to:
  /// **'Show text instead of audio'**
  String get m216;

  /// Text alternative: {p0}
  ///
  /// In en, this message translates to:
  /// **'Text alternative: {p0}'**
  String m217(String p0);

  /// Listen to completed sentence
  ///
  /// In en, this message translates to:
  /// **'Listen to completed sentence'**
  String get m218;

  /// Correct!
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get m219;

  /// Not quite. Correct answer: {p0}
  ///
  /// In en, this message translates to:
  /// **'Not quite. Correct answer: {p0}'**
  String m220(String p0);

  /// Saving…
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get m221;

  /// Continue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get m222;

  /// Check answer
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get m223;

  /// Around the station
  ///
  /// In en, this message translates to:
  /// **'Around the station'**
  String get m224;

  /// A little trip through the city
  ///
  /// In en, this message translates to:
  /// **'A little trip through the city'**
  String get m225;

  /// Market-day discoveries
  ///
  /// In en, this message translates to:
  /// **'Market-day discoveries'**
  String get m226;

  /// Small shops, useful words
  ///
  /// In en, this message translates to:
  /// **'Small shops, useful words'**
  String get m227;

  /// Our little neighborhood
  ///
  /// In en, this message translates to:
  /// **'Our little neighborhood'**
  String get m228;

  /// Find the places you need
  ///
  /// In en, this message translates to:
  /// **'Find the places you need'**
  String get m229;

  /// A new corner of Korea
  ///
  /// In en, this message translates to:
  /// **'A new corner of Korea'**
  String get m230;

  /// Check in, then explore
  ///
  /// In en, this message translates to:
  /// **'Check in, then explore'**
  String get m231;

  /// Hello, neighbor!
  ///
  /// In en, this message translates to:
  /// **'Hello, neighbor!'**
  String get m232;

  /// Every conversation starts small
  ///
  /// In en, this message translates to:
  /// **'Every conversation starts small'**
  String get m233;

  /// A stroll down café lane
  ///
  /// In en, this message translates to:
  /// **'A stroll down café lane'**
  String get m234;

  /// Good food. A few new words.
  ///
  /// In en, this message translates to:
  /// **'Good food. A few new words.'**
  String get m235;

  /// Hi!
  ///
  /// In en, this message translates to:
  /// **'Hi!'**
  String get m236;

  /// Hi
  ///
  /// In en, this message translates to:
  /// **'Hi'**
  String get m237;

  /// A little sign discovery
  ///
  /// In en, this message translates to:
  /// **'A little sign discovery'**
  String get m238;

  /// Inside your wordbook
  ///
  /// In en, this message translates to:
  /// **'Inside your wordbook'**
  String get m239;

  /// Sign focus · {p0}
  ///
  /// In en, this message translates to:
  /// **'Sign focus · {p0}'**
  String m240(String p0);

  /// Try it in a sentence
  ///
  /// In en, this message translates to:
  /// **'Try it in a sentence'**
  String get m241;

  /// Listen to sentence
  ///
  /// In en, this message translates to:
  /// **'Listen to sentence'**
  String get m242;

  /// Listen
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get m243;

  /// MY COLLECTION
  ///
  /// In en, this message translates to:
  /// **'MY COLLECTION'**
  String get m244;

  /// Little discoveries
  ///
  /// In en, this message translates to:
  /// **'Little discoveries'**
  String get m245;

  /// {p0} / {p1} signs learned · {p2} words & signs collected
  ///
  /// In en, this message translates to:
  /// **'{p0} / {p1} signs learned · {p2} words & signs collected'**
  String m246(String p0, String p1, String p2);

  /// Free practice decks
  ///
  /// In en, this message translates to:
  /// **'Free practice decks'**
  String get m247;

  /// Learned content only
  ///
  /// In en, this message translates to:
  /// **'Learned content only'**
  String get m248;

  /// A page waiting for discoveries
  ///
  /// In en, this message translates to:
  /// **'A page waiting for discoveries'**
  String get m249;

  /// Finish a lesson to collect your first Korean words.
  ///
  /// In en, this message translates to:
  /// **'Finish a lesson to collect your first Korean words.'**
  String get m250;

  /// Explore all content
  ///
  /// In en, this message translates to:
  /// **'Explore all content'**
  String get m251;

  /// Sign discoveries
  ///
  /// In en, this message translates to:
  /// **'Sign discoveries'**
  String get m252;

  /// Your wordbook
  ///
  /// In en, this message translates to:
  /// **'Your wordbook'**
  String get m253;

  /// Not learned · explore this field
  ///
  /// In en, this message translates to:
  /// **'Not learned · explore this field'**
  String get m254;

  /// Explore this sign
  ///
  /// In en, this message translates to:
  /// **'Explore this sign'**
  String get m255;

  /// Needs review
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get m256;

  /// Learned
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get m257;

  /// Free practice
  ///
  /// In en, this message translates to:
  /// **'Free practice'**
  String get m258;

  /// Practice your way
  ///
  /// In en, this message translates to:
  /// **'Practice your way'**
  String get m259;

  /// Photo cards, swipe judgments and five-second Undo.
  ///
  /// In en, this message translates to:
  /// **'Photo cards, swipe judgments and five-second Undo.'**
  String get m260;

  /// Continue free practice
  ///
  /// In en, this message translates to:
  /// **'Continue free practice'**
  String get m261;

  /// Start {p0}-card lesson
  ///
  /// In en, this message translates to:
  /// **'Start {p0}-card lesson'**
  String m262(String p0);

  /// {p0} signs · offline examples
  ///
  /// In en, this message translates to:
  /// **'{p0} signs · offline examples'**
  String m263(String p0);

  /// {p0} / {p1} marked as known
  ///
  /// In en, this message translates to:
  /// **'{p0} / {p1} marked as known'**
  String m264(String p0, String p1);

  /// Words you’ll recognize
  ///
  /// In en, this message translates to:
  /// **'Words you’ll recognize'**
  String get m265;

  /// Sign quiz
  ///
  /// In en, this message translates to:
  /// **'Sign quiz'**
  String get m266;

  /// Quiz learned signs
  ///
  /// In en, this message translates to:
  /// **'Quiz learned signs'**
  String get m267;

  /// You are about to open the phone dialer for {p0} in Korea. Confirm the number before calling.
  ///
  /// In en, this message translates to:
  /// **'You are about to open the phone dialer for {p0} in Korea. Confirm the number before calling.'**
  String m268(String p0);

  /// Cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get m269;

  /// Open dialer · {p0}
  ///
  /// In en, this message translates to:
  /// **'Open dialer · {p0}'**
  String m270(String p0);

  /// No phone dialer available. Dial {p0} manually in Korea.
  ///
  /// In en, this message translates to:
  /// **'No phone dialer available. Dial {p0} manually in Korea.'**
  String m271(String p0);

  /// Cannot open a phone dialer. Dial {p0} manually in Korea.
  ///
  /// In en, this message translates to:
  /// **'Cannot open a phone dialer. Dial {p0} manually in Korea.'**
  String m272(String p0);

  /// Emergency help
  ///
  /// In en, this message translates to:
  /// **'Emergency help'**
  String get m273;

  /// Emergency numbers in Korea
  ///
  /// In en, this message translates to:
  /// **'Emergency numbers in Korea'**
  String get m274;

  /// Emergency numbers in South Korea. When connected, say “English please” or “Interpreter please”.
  ///
  /// In en, this message translates to:
  /// **'Emergency numbers in South Korea. When connected, say “English please” or “Interpreter please”.'**
  String get m275;

  /// Police
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get m276;

  /// Fire & ambulance
  ///
  /// In en, this message translates to:
  /// **'Fire & ambulance'**
  String get m277;

  /// Show or speak these phrases
  ///
  /// In en, this message translates to:
  /// **'Show or speak these phrases'**
  String get m278;

  /// Please help me.
  ///
  /// In en, this message translates to:
  /// **'Please help me.'**
  String get m279;

  /// Please call the police.
  ///
  /// In en, this message translates to:
  /// **'Please call the police.'**
  String get m280;

  /// Please call an ambulance.
  ///
  /// In en, this message translates to:
  /// **'Please call an ambulance.'**
  String get m281;

  /// I am in pain / feel unwell.
  ///
  /// In en, this message translates to:
  /// **'I am in pain / feel unwell.'**
  String get m282;

  /// I cannot speak Korean.
  ///
  /// In en, this message translates to:
  /// **'I cannot speak Korean.'**
  String get m283;

  /// I need an English interpreter.
  ///
  /// In en, this message translates to:
  /// **'I need an English interpreter.'**
  String get m284;

  /// Play Korean
  ///
  /// In en, this message translates to:
  /// **'Play Korean'**
  String get m285;

  /// Source: Korea Tourism Organization · VISITKOREA. Phone calls require a supported device and service.
  ///
  /// In en, this message translates to:
  /// **'Source: Korea Tourism Organization · VISITKOREA. Phone calls require a supported device and service.'**
  String get m286;

  /// A LITTLE KOREAN, EVERY DAY
  ///
  /// In en, this message translates to:
  /// **'A LITTLE KOREAN, EVERY DAY'**
  String get m287;

  /// Ready for another little discovery?
  ///
  /// In en, this message translates to:
  /// **'Ready for another little discovery?'**
  String get m288;

  /// YOUR CURRENT FIELD
  ///
  /// In en, this message translates to:
  /// **'YOUR CURRENT FIELD'**
  String get m289;

  /// All stages complete
  ///
  /// In en, this message translates to:
  /// **'All stages complete'**
  String get m290;

  /// Stage {p0} / {p1} · {p2}
  ///
  /// In en, this message translates to:
  /// **'Stage {p0} / {p1} · {p2}'**
  String m291(String p0, String p1, String p2);

  /// {p0} / {p1} stages complete · {p2}%
  ///
  /// In en, this message translates to:
  /// **'{p0} / {p1} stages complete · {p2}%'**
  String m292(String p0, String p1, String p2);

  /// Continue learning
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get m293;

  /// My Vocabulary
  ///
  /// In en, this message translates to:
  /// **'My Vocabulary'**
  String get m294;

  /// See all
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get m295;

  /// Your first words are waiting
  ///
  /// In en, this message translates to:
  /// **'Your first words are waiting'**
  String get m296;

  /// Finish a lesson in {p0} to start your own little wordbook.
  ///
  /// In en, this message translates to:
  /// **'Finish a lesson in {p0} to start your own little wordbook.'**
  String m297(String p0);

  /// Start your first lesson
  ///
  /// In en, this message translates to:
  /// **'Start your first lesson'**
  String get m298;

  /// Listen to {p0}
  ///
  /// In en, this message translates to:
  /// **'Listen to {p0}'**
  String m299(String p0);

  /// Today, at your pace
  ///
  /// In en, this message translates to:
  /// **'Today, at your pace'**
  String get m300;

  /// Questions answered
  ///
  /// In en, this message translates to:
  /// **'Questions answered'**
  String get m301;

  /// Stages passed
  ///
  /// In en, this message translates to:
  /// **'Stages passed'**
  String get m302;

  /// Ready for review
  ///
  /// In en, this message translates to:
  /// **'Ready for review'**
  String get m303;

  /// Dated answers only. Older records do not include answer or completion times.
  ///
  /// In en, this message translates to:
  /// **'Dated answers only. Older records do not include answer or completion times.'**
  String get m304;

  /// Based on dated answers and stage results, using your device’s local date.
  ///
  /// In en, this message translates to:
  /// **'Based on dated answers and stage results, using your device’s local date.'**
  String get m305;

  /// A small step is a lovely start today.
  ///
  /// In en, this message translates to:
  /// **'A small step is a lovely start today.'**
  String get m306;

  /// A little review
  ///
  /// In en, this message translates to:
  /// **'A little review'**
  String get m307;

  /// All caught up!
  ///
  /// In en, this message translates to:
  /// **'All caught up!'**
  String get m308;

  /// {p0} {p1} to remember
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1} to remember'**
  String m309(String p0, String p1);

  /// Your next review will be here when it is time.
  ///
  /// In en, this message translates to:
  /// **'Your next review will be here when it is time.'**
  String get m310;

  /// A quick revisit helps these discoveries stay with you.
  ///
  /// In en, this message translates to:
  /// **'A quick revisit helps these discoveries stay with you.'**
  String get m311;

  /// View review
  ///
  /// In en, this message translates to:
  /// **'View review'**
  String get m312;

  /// Review now
  ///
  /// In en, this message translates to:
  /// **'Review now'**
  String get m313;

  /// Saved in Travel Vocabulary.
  ///
  /// In en, this message translates to:
  /// **'Saved in Travel Vocabulary.'**
  String get m314;

  /// Already in Travel Vocabulary.
  ///
  /// In en, this message translates to:
  /// **'Already in Travel Vocabulary.'**
  String get m315;

  /// Could not save. Please retry.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please retry.'**
  String get m316;

  /// Interpreter
  ///
  /// In en, this message translates to:
  /// **'Interpreter'**
  String get m317;

  /// About translation
  ///
  /// In en, this message translates to:
  /// **'About translation'**
  String get m318;

  /// WORDS FOR YOUR JOURNEY
  ///
  /// In en, this message translates to:
  /// **'WORDS FOR YOUR JOURNEY'**
  String get m319;

  /// A little understanding
  ///
  /// In en, this message translates to:
  /// **'A little understanding'**
  String get m320;

  /// Korean ↔ English
  ///
  /// In en, this message translates to:
  /// **'Korean ↔ English'**
  String get m321;

  /// First use downloads language models over Wi-Fi. Afterwards translation works offline. Text is translated on this device.
  ///
  /// In en, this message translates to:
  /// **'First use downloads language models over Wi-Fi. Afterwards translation works offline. Text is translated on this device.'**
  String get m322;

  /// Translation unavailable — Android app required. Text input and device speech tools remain available; no translation is generated on Web.
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable — Android app required. Text input and device speech tools remain available; no translation is generated on Web.'**
  String get m323;

  /// Korean → English
  ///
  /// In en, this message translates to:
  /// **'Korean → English'**
  String get m324;

  /// English → Korean
  ///
  /// In en, this message translates to:
  /// **'English → Korean'**
  String get m325;

  /// Switch languages
  ///
  /// In en, this message translates to:
  /// **'Switch languages'**
  String get m326;

  /// Korean text
  ///
  /// In en, this message translates to:
  /// **'Korean text'**
  String get m327;

  /// English text
  ///
  /// In en, this message translates to:
  /// **'English text'**
  String get m328;

  /// Stop microphone
  ///
  /// In en, this message translates to:
  /// **'Stop microphone'**
  String get m329;

  /// Voice input
  ///
  /// In en, this message translates to:
  /// **'Voice input'**
  String get m330;

  /// Use recognized text
  ///
  /// In en, this message translates to:
  /// **'Use recognized text'**
  String get m331;

  /// Recognized: {p0}
  ///
  /// In en, this message translates to:
  /// **'Recognized: {p0}'**
  String m332(String p0);

  /// Microphone input uses your device speech provider and may require permission and internet.
  ///
  /// In en, this message translates to:
  /// **'Microphone input uses your device speech provider and may require permission and internet.'**
  String get m333;

  /// Preparing / translating…
  ///
  /// In en, this message translates to:
  /// **'Preparing / translating…'**
  String get m334;

  /// Translate with Google
  ///
  /// In en, this message translates to:
  /// **'Translate with Google'**
  String get m335;

  /// Translation
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get m336;

  /// Save expression
  ///
  /// In en, this message translates to:
  /// **'Save expression'**
  String get m337;

  /// Read translation
  ///
  /// In en, this message translates to:
  /// **'Read translation'**
  String get m338;

  /// Translation copied.
  ///
  /// In en, this message translates to:
  /// **'Translation copied.'**
  String get m339;

  /// Copy failed. Select the translation to copy manually.
  ///
  /// In en, this message translates to:
  /// **'Copy failed. Select the translation to copy manually.'**
  String get m340;

  /// Copy
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get m341;

  /// All
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get m342;

  /// A LITTLE REFRESH
  ///
  /// In en, this message translates to:
  /// **'A LITTLE REFRESH'**
  String get m343;

  /// Time to remember
  ///
  /// In en, this message translates to:
  /// **'Time to remember'**
  String get m344;

  /// {p0} due today · {p1} marked for review
  ///
  /// In en, this message translates to:
  /// **'{p0} due today · {p1} marked for review'**
  String m345(String p0, String p1);

  /// Your next review will find you
  ///
  /// In en, this message translates to:
  /// **'Your next review will find you'**
  String get m346;

  /// Nothing to review yet. Learn a sign to start your review schedule.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review yet. Learn a sign to start your review schedule.'**
  String get m347;

  /// You’re caught up!
  ///
  /// In en, this message translates to:
  /// **'You’re caught up!'**
  String get m348;

  /// {p0} little {p1} to revisit
  ///
  /// In en, this message translates to:
  /// **'{p0} little {p1} to revisit'**
  String m349(String p0, String p1);

  /// Browse your upcoming reviews, or enjoy a new lesson.
  ///
  /// In en, this message translates to:
  /// **'Browse your upcoming reviews, or enjoy a new lesson.'**
  String get m350;

  /// Review
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get m351;

  /// Start review
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get m352;

  /// Your review shelf
  ///
  /// In en, this message translates to:
  /// **'Your review shelf'**
  String get m353;

  /// Ready
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get m354;

  /// All learned
  ///
  /// In en, this message translates to:
  /// **'All learned'**
  String get m355;

  /// All content
  ///
  /// In en, this message translates to:
  /// **'All content'**
  String get m356;

  /// Signs
  ///
  /// In en, this message translates to:
  /// **'Signs'**
  String get m357;

  /// Words
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get m358;

  /// More filters
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get m359;

  /// Category
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get m360;

  /// A clear little shelf
  ///
  /// In en, this message translates to:
  /// **'A clear little shelf'**
  String get m361;

  /// No cards match these filters. Try All learned for your upcoming reviews.
  ///
  /// In en, this message translates to:
  /// **'No cards match these filters. Try All learned for your upcoming reviews.'**
  String get m362;

  /// Signs to revisit
  ///
  /// In en, this message translates to:
  /// **'Signs to revisit'**
  String get m363;

  /// Words to remember
  ///
  /// In en, this message translates to:
  /// **'Words to remember'**
  String get m364;

  /// Review quiz
  ///
  /// In en, this message translates to:
  /// **'Review quiz'**
  String get m365;

  /// Quiz these words
  ///
  /// In en, this message translates to:
  /// **'Quiz these words'**
  String get m366;

  /// How review works
  ///
  /// In en, this message translates to:
  /// **'How review works'**
  String get m367;

  /// Known cards return after 1, 3, 7, 14 and 30 days. Review again schedules a card within 10 minutes or at your next launch. Quiz results stay separate from your self-assessment.
  ///
  /// In en, this message translates to:
  /// **'Known cards return after 1, 3, 7, 14 and 30 days. Review again schedules a card within 10 minutes or at your next launch. Quiz results stay separate from your self-assessment.'**
  String get m368;

  /// Learning overview
  ///
  /// In en, this message translates to:
  /// **'Learning overview'**
  String get m369;

  /// Need review
  ///
  /// In en, this message translates to:
  /// **'Need review'**
  String get m370;

  /// Today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get m371;

  /// Quiz accuracy
  ///
  /// In en, this message translates to:
  /// **'Quiz accuracy'**
  String get m372;

  /// No quiz results yet
  ///
  /// In en, this message translates to:
  /// **'No quiz results yet'**
  String get m373;

  /// {p0}% · {p1} / {p2} correct
  ///
  /// In en, this message translates to:
  /// **'{p0}% · {p1} / {p2} correct'**
  String m374(String p0, String p1, String p2);

  /// Self-assessment and quiz accuracy are separate measures.
  ///
  /// In en, this message translates to:
  /// **'Self-assessment and quiz accuracy are separate measures.'**
  String get m375;

  /// The last 7 days
  ///
  /// In en, this message translates to:
  /// **'The last 7 days'**
  String get m376;

  /// {p0}/{p1}: {p2} cards
  ///
  /// In en, this message translates to:
  /// **'{p0}/{p1}: {p2} cards'**
  String m377(String p0, String p1, String p2);

  /// Your learning diary
  ///
  /// In en, this message translates to:
  /// **'Your learning diary'**
  String get m378;

  /// Recent learning
  ///
  /// In en, this message translates to:
  /// **'Recent learning'**
  String get m379;

  /// {p0} recorded activities
  ///
  /// In en, this message translates to:
  /// **'{p0} recorded activities'**
  String m380(String p0);

  /// Your first learning activity will appear here.
  ///
  /// In en, this message translates to:
  /// **'Your first learning activity will appear here.'**
  String get m381;

  /// Recent quizzes
  ///
  /// In en, this message translates to:
  /// **'Recent quizzes'**
  String get m384;

  /// Your quiz results will appear here.
  ///
  /// In en, this message translates to:
  /// **'Your quiz results will appear here.'**
  String get m385;

  /// By situation
  ///
  /// In en, this message translates to:
  /// **'By situation'**
  String get m386;

  /// {p0} signs · {p1} known
  ///
  /// In en, this message translates to:
  /// **'{p0} signs · {p1} known'**
  String m387(String p0, String p1);

  /// {p0} of {p1} completed
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1} completed'**
  String m388(String p0, String p1);

  /// Start learning
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get m389;

  /// Question {p0} / {p1}
  ///
  /// In en, this message translates to:
  /// **'Question {p0} / {p1}'**
  String m390(String p0, String p1);

  /// Sign lesson
  ///
  /// In en, this message translates to:
  /// **'Sign lesson'**
  String get m391;

  /// Save and exit
  ///
  /// In en, this message translates to:
  /// **'Save and exit'**
  String get m392;

  /// Lesson complete
  ///
  /// In en, this message translates to:
  /// **'Lesson complete'**
  String get m393;

  /// Practice this sentence
  ///
  /// In en, this message translates to:
  /// **'Practice this sentence'**
  String get m394;

  /// Review again
  ///
  /// In en, this message translates to:
  /// **'Review again'**
  String get m395;

  /// I know
  ///
  /// In en, this message translates to:
  /// **'I know'**
  String get m396;

  /// I know this
  ///
  /// In en, this message translates to:
  /// **'I know this'**
  String get m397;

  /// Judgment saved · 5s to undo
  ///
  /// In en, this message translates to:
  /// **'Judgment saved · 5s to undo'**
  String get m398;

  /// Undo
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get m399;

  /// No cards in this lesson.
  ///
  /// In en, this message translates to:
  /// **'No cards in this lesson.'**
  String get m400;

  /// A little win today.
  ///
  /// In en, this message translates to:
  /// **'A little win today.'**
  String get m401;

  /// {p0} cards practiced
  ///
  /// In en, this message translates to:
  /// **'{p0} cards practiced'**
  String m402(String p0);

  /// {p0} to review
  ///
  /// In en, this message translates to:
  /// **'{p0} to review'**
  String m403(String p0);

  /// Done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get m404;

  /// A little memory check
  ///
  /// In en, this message translates to:
  /// **'A little memory check'**
  String get m405;

  /// A word for your journey
  ///
  /// In en, this message translates to:
  /// **'A word for your journey'**
  String get m406;

  /// I KNOW →
  ///
  /// In en, this message translates to:
  /// **'I KNOW →'**
  String get m407;

  /// ← REVIEW AGAIN
  ///
  /// In en, this message translates to:
  /// **'← REVIEW AGAIN'**
  String get m408;

  /// Listen to word
  ///
  /// In en, this message translates to:
  /// **'Listen to word'**
  String get m409;

  /// Try saying
  ///
  /// In en, this message translates to:
  /// **'Try saying'**
  String get m410;

  /// Reveal meaning
  ///
  /// In en, this message translates to:
  /// **'Reveal meaning'**
  String get m411;

  /// Swipe right to remember · left to review
  ///
  /// In en, this message translates to:
  /// **'Swipe right to remember · left to review'**
  String get m412;

  /// Word quiz
  ///
  /// In en, this message translates to:
  /// **'Word quiz'**
  String get m413;

  /// Learn a card first, then return to quiz the meanings you have practiced.
  ///
  /// In en, this message translates to:
  /// **'Learn a card first, then return to quiz the meanings you have practiced.'**
  String get m414;

  /// Retry missed questions
  ///
  /// In en, this message translates to:
  /// **'Retry missed questions'**
  String get m415;

  /// This saved quiz is unavailable.
  ///
  /// In en, this message translates to:
  /// **'This saved quiz is unavailable.'**
  String get m416;

  /// Quiz result saved separately from self-assessment. Missed cards need review. A correct retry schedules a later review; it does not permanently mark a card as known.
  ///
  /// In en, this message translates to:
  /// **'Quiz result saved separately from self-assessment. Missed cards need review. A correct retry schedules a later review; it does not permanently mark a card as known.'**
  String get m417;

  /// QUESTION {p0} / {p1}
  ///
  /// In en, this message translates to:
  /// **'QUESTION {p0} / {p1}'**
  String m418(String p0, String p1);

  /// What does this sign or word mean?
  ///
  /// In en, this message translates to:
  /// **'What does this sign or word mean?'**
  String get m419;

  /// Not quite. Correct answer: {p0}
  ///
  /// In en, this message translates to:
  /// **'Not quite. Correct answer: {p0}'**
  String m420(String p0);

  /// See results
  ///
  /// In en, this message translates to:
  /// **'See results'**
  String get m421;

  /// Next question
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get m422;

  /// Your question order and answers are saved. To resume, open Collection → Free practice decks → Continue free practice, then select this quiz.
  ///
  /// In en, this message translates to:
  /// **'Your question order and answers are saved. To resume, open Collection → Free practice decks → Continue free practice, then select this quiz.'**
  String get m423;

  /// Settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get m424;

  /// Reset learning data?
  ///
  /// In en, this message translates to:
  /// **'Reset learning data?'**
  String get m425;

  /// This starts a fresh learning record on this device. Your preferences stay unchanged. Existing stored data is kept as a recovery backup.
  ///
  /// In en, this message translates to:
  /// **'This starts a fresh learning record on this device. Your preferences stay unchanged. Existing stored data is kept as a recovery backup.'**
  String get m426;

  /// Reset learning data
  ///
  /// In en, this message translates to:
  /// **'Reset learning data'**
  String get m427;

  /// Make it yours
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get m428;

  /// A comfortable pace for your Korean journey.
  ///
  /// In en, this message translates to:
  /// **'A comfortable pace for your Korean journey.'**
  String get m429;

  /// Learning
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get m430;

  /// Romanization
  ///
  /// In en, this message translates to:
  /// **'Romanization'**
  String get m431;

  /// Reading hints after revealing a meaning
  ///
  /// In en, this message translates to:
  /// **'Reading hints after revealing a meaning'**
  String get m432;

  /// Daily goal
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get m433;

  /// Voice
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get m434;

  /// Korean voice speed
  ///
  /// In en, this message translates to:
  /// **'Korean voice speed'**
  String get m435;

  /// {p0}× learning speed
  ///
  /// In en, this message translates to:
  /// **'{p0}× learning speed'**
  String m436(String p0);

  /// Slow
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get m437;

  /// Normal
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get m438;

  /// Fast
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get m439;

  /// Preview Korean voice
  ///
  /// In en, this message translates to:
  /// **'Preview Korean voice'**
  String get m440;

  /// Interests
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get m441;

  /// Comfort
  ///
  /// In en, this message translates to:
  /// **'Comfort'**
  String get m442;

  /// Reduce motion
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get m443;

  /// Simpler card transitions
  ///
  /// In en, this message translates to:
  /// **'Simpler card transitions'**
  String get m444;

  /// About Ganpan
  ///
  /// In en, this message translates to:
  /// **'About Ganpan'**
  String get m445;

  /// Photo-based Korean learning · v1.0
  /// AI-generated sign examples.
  /// Records stay on this device. No account or cloud sync.
  ///
  /// In en, this message translates to:
  /// **'Photo-based Korean learning · v1.0\nAI-generated sign examples.\nRecords stay on this device. No account or cloud sync.'**
  String get m446;

  /// Korean ↔ English · On-device translation on Android
  ///
  /// In en, this message translates to:
  /// **'Korean ↔ English · On-device translation on Android'**
  String get m447;

  /// Stored data needs recovery. Confirm a fresh start to enable saving.
  ///
  /// In en, this message translates to:
  /// **'Stored data needs recovery. Confirm a fresh start to enable saving.'**
  String get m448;

  /// Resets card records only. Stage progress and preferences are retained.
  ///
  /// In en, this message translates to:
  /// **'Resets card records only. Stage progress and preferences are retained.'**
  String get m449;

  /// Korean ↔ English · Android on-device
  ///
  /// In en, this message translates to:
  /// **'Korean ↔ English · Android on-device'**
  String get m450;

  /// Travel Vocabulary
  ///
  /// In en, this message translates to:
  /// **'Travel Vocabulary'**
  String get m451;

  /// 30 basics and your saved expressions
  ///
  /// In en, this message translates to:
  /// **'30 basics and your saved expressions'**
  String get m452;

  /// Free practice outside the learning path
  ///
  /// In en, this message translates to:
  /// **'Free practice outside the learning path'**
  String get m453;

  /// Recognition comparison
  ///
  /// In en, this message translates to:
  /// **'Recognition comparison'**
  String get m454;

  /// Listen, speak and compare the text
  ///
  /// In en, this message translates to:
  /// **'Listen, speak and compare the text'**
  String get m455;

  /// Retry missed stage questions
  ///
  /// In en, this message translates to:
  /// **'Retry missed stage questions'**
  String get m456;

  /// {p0} items to revisit · {p1}
  ///
  /// In en, this message translates to:
  /// **'{p0} items to revisit · {p1}'**
  String m457(String p0, String p1);

  /// Reset stage progress?
  ///
  /// In en, this message translates to:
  /// **'Reset stage progress?'**
  String get m458;

  /// Stages and attempts will be reset. Card learning, review records and preferences are retained. A local backup is kept.
  ///
  /// In en, this message translates to:
  /// **'Stages and attempts will be reset. Card learning, review records and preferences are retained. A local backup is kept.'**
  String get m459;

  /// Reset stages
  ///
  /// In en, this message translates to:
  /// **'Reset stages'**
  String get m460;

  /// MY GANPAN
  ///
  /// In en, this message translates to:
  /// **'MY GANPAN'**
  String get m461;

  /// Your Korean journey
  ///
  /// In en, this message translates to:
  /// **'Your Korean journey'**
  String get m462;

  /// Little steps. Real discoveries. Saved on this device.
  ///
  /// In en, this message translates to:
  /// **'Little steps. Real discoveries. Saved on this device.'**
  String get m463;

  /// {p0} / {p1} stages complete
  ///
  /// In en, this message translates to:
  /// **'{p0} / {p1} stages complete'**
  String m464(String p0, String p1);

  /// {p0} signs · {p1} travel words learned
  ///
  /// In en, this message translates to:
  /// **'{p0} signs · {p1} travel words learned'**
  String m465(String p0, String p1);

  /// Your learning path
  ///
  /// In en, this message translates to:
  /// **'Your learning path'**
  String get m466;

  /// Completed stages
  ///
  /// In en, this message translates to:
  /// **'Completed stages'**
  String get m467;

  /// Your first milestone is ahead
  ///
  /// In en, this message translates to:
  /// **'Your first milestone is ahead'**
  String get m468;

  /// Pass a stage to see it in your journey.
  ///
  /// In en, this message translates to:
  /// **'Pass a stage to see it in your journey.'**
  String get m469;

  /// Your toolkit
  ///
  /// In en, this message translates to:
  /// **'Your toolkit'**
  String get m470;

  /// On this device
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get m471;

  /// AI sign examples · Local learning records · No account or cloud sync
  ///
  /// In en, this message translates to:
  /// **'AI sign examples · Local learning records · No account or cloud sync'**
  String get m472;

  /// Reset stage progress
  ///
  /// In en, this message translates to:
  /// **'Reset stage progress'**
  String get m473;

  /// Learn
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get m474;

  /// Collection
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get m475;

  /// My
  ///
  /// In en, this message translates to:
  /// **'My'**
  String get m476;

  /// My learning
  ///
  /// In en, this message translates to:
  /// **'My learning'**
  String get m477;

  /// Home
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get m478;

  /// Travel words
  ///
  /// In en, this message translates to:
  /// **'Travel words'**
  String get m479;

  /// Situations
  ///
  /// In en, this message translates to:
  /// **'Situations'**
  String get m480;

  /// Quiz learned travel words
  ///
  /// In en, this message translates to:
  /// **'Quiz learned travel words'**
  String get m481;

  /// Travel practice
  ///
  /// In en, this message translates to:
  /// **'Travel practice'**
  String get m482;

  /// No expressions to practice
  ///
  /// In en, this message translates to:
  /// **'No expressions to practice'**
  String get m483;

  /// A little progress!
  ///
  /// In en, this message translates to:
  /// **'A little progress!'**
  String get m484;

  /// Each answer is saved. Wrong answers enter your review list. Memorized is your own assessment, separate from quiz results.
  ///
  /// In en, this message translates to:
  /// **'Each answer is saved. Wrong answers enter your review list. Memorized is your own assessment, separate from quiz results.'**
  String get m485;

  /// Retry missed expressions
  ///
  /// In en, this message translates to:
  /// **'Retry missed expressions'**
  String get m486;

  /// Back to vocabulary
  ///
  /// In en, this message translates to:
  /// **'Back to vocabulary'**
  String get m487;

  /// Choose the English meaning
  ///
  /// In en, this message translates to:
  /// **'Choose the English meaning'**
  String get m488;

  /// Listen and choose the meaning
  ///
  /// In en, this message translates to:
  /// **'Listen and choose the meaning'**
  String get m489;

  /// Choose the Korean expression
  ///
  /// In en, this message translates to:
  /// **'Choose the Korean expression'**
  String get m490;

  /// Marked memorized
  ///
  /// In en, this message translates to:
  /// **'Marked memorized'**
  String get m491;

  /// Mark memorized
  ///
  /// In en, this message translates to:
  /// **'Mark memorized'**
  String get m492;

  /// Your travel wordbook
  ///
  /// In en, this message translates to:
  /// **'Your travel wordbook'**
  String get m493;

  /// {p0} basics · {p1} saved translations
  ///
  /// In en, this message translates to:
  /// **'{p0} basics · {p1} saved translations'**
  String m494(String p0, String p1);

  /// Open interpreter
  ///
  /// In en, this message translates to:
  /// **'Open interpreter'**
  String get m495;

  /// Saved expressions are machine translations you chose to keep. Verify important wording. Learning here is separate from the 28-stage path.
  ///
  /// In en, this message translates to:
  /// **'Saved expressions are machine translations you chose to keep. Verify important wording. Learning here is separate from the 28-stage path.'**
  String get m496;

  /// Saved only
  ///
  /// In en, this message translates to:
  /// **'Saved only'**
  String get m497;

  /// Practice these expressions
  ///
  /// In en, this message translates to:
  /// **'Practice these expressions'**
  String get m498;

  /// Meaning quiz
  ///
  /// In en, this message translates to:
  /// **'Meaning quiz'**
  String get m499;

  /// Korean listening
  ///
  /// In en, this message translates to:
  /// **'Korean listening'**
  String get m500;

  /// Expression practice
  ///
  /// In en, this message translates to:
  /// **'Expression practice'**
  String get m501;

  /// No expressions here yet
  ///
  /// In en, this message translates to:
  /// **'No expressions here yet'**
  String get m502;

  /// Save a translation or choose another filter.
  ///
  /// In en, this message translates to:
  /// **'Save a translation or choose another filter.'**
  String get m503;

  /// Listen to {p0}
  ///
  /// In en, this message translates to:
  /// **'Listen to {p0}'**
  String m505(String p0);

  /// Review later
  ///
  /// In en, this message translates to:
  /// **'Review later'**
  String get m506;

  /// Original category practice
  ///
  /// In en, this message translates to:
  /// **'Original category practice'**
  String get m507;

  /// Tap the microphone when you are ready.
  ///
  /// In en, this message translates to:
  /// **'Tap the microphone when you are ready.'**
  String get m508;

  /// Voice interpreter
  ///
  /// In en, this message translates to:
  /// **'Voice interpreter'**
  String get m509;

  /// Translation unavailable
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable'**
  String get m510;

  /// A translation API and secure backend are not configured. You can transcribe Korean or English below. No translated result will be generated.
  ///
  /// In en, this message translates to:
  /// **'A translation API and secure backend are not configured. You can transcribe Korean or English below. No translated result will be generated.'**
  String get m511;

  /// Speech input language
  ///
  /// In en, this message translates to:
  /// **'Speech input language'**
  String get m512;

  /// Korean → English (unavailable)
  ///
  /// In en, this message translates to:
  /// **'Korean → English (unavailable)'**
  String get m513;

  /// English → Korean (unavailable)
  ///
  /// In en, this message translates to:
  /// **'English → Korean (unavailable)'**
  String get m514;

  /// Listen and repeat
  ///
  /// In en, this message translates to:
  /// **'Listen and repeat'**
  String get m515;

  /// This compares recognized text with the sentence. It does not measure pronunciation accuracy. Spacing and punctuation are ignored.
  ///
  /// In en, this message translates to:
  /// **'This compares recognized text with the sentence. It does not measure pronunciation accuracy. Spacing and punctuation are ignored.'**
  String get m516;

  /// Practice word
  ///
  /// In en, this message translates to:
  /// **'Practice word'**
  String get m517;

  /// Listen first
  ///
  /// In en, this message translates to:
  /// **'Listen first'**
  String get m518;

  /// Microphone audio may be processed by your device’s speech provider. Internet and permission may be required.
  ///
  /// In en, this message translates to:
  /// **'Microphone audio may be processed by your device’s speech provider. Internet and permission may be required.'**
  String get m519;

  /// Preparing…
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get m520;

  /// Start microphone
  ///
  /// In en, this message translates to:
  /// **'Start microphone'**
  String get m521;

  /// Recognized text
  ///
  /// In en, this message translates to:
  /// **'Recognized text'**
  String get m522;

  /// Your speech will appear here.
  ///
  /// In en, this message translates to:
  /// **'Your speech will appear here.'**
  String get m523;

  /// The recognized text matches the target sentence.
  ///
  /// In en, this message translates to:
  /// **'The recognized text matches the target sentence.'**
  String get m524;

  /// The recognized text differs. Listen again and try once more.
  ///
  /// In en, this message translates to:
  /// **'The recognized text differs. Listen again and try once more.'**
  String get m525;

  /// Target: {p0}
  ///
  /// In en, this message translates to:
  /// **'Target: {p0}'**
  String m526(String p0);

  /// Unavailable — no translation service connected.
  ///
  /// In en, this message translates to:
  /// **'Unavailable — no translation service connected.'**
  String get m527;

  /// For essential phrases, use a lesson or the emergency phrasebook.
  ///
  /// In en, this message translates to:
  /// **'For essential phrases, use a lesson or the emergency phrasebook.'**
  String get m528;

  /// Android only
  ///
  /// In en, this message translates to:
  /// **'Android only'**
  String get m529;

  /// Downloading {p0} model over Wi-Fi…
  ///
  /// In en, this message translates to:
  /// **'Downloading {p0} model over Wi-Fi…'**
  String m530(String p0);

  /// Translating on this device…
  ///
  /// In en, this message translates to:
  /// **'Translating on this device…'**
  String get m532;

  /// Enter 1–1000 characters.
  ///
  /// In en, this message translates to:
  /// **'Enter 1–1000 characters.'**
  String get m534;

  /// Translation unavailable — requires the Android app. Web and other platforms are not supported.
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable — requires the Android app. Web and other platforms are not supported.'**
  String get m535;

  /// Checking language models…
  ///
  /// In en, this message translates to:
  /// **'Checking language models…'**
  String get m536;

  /// Translated on device. Machine translation may contain mistakes.
  ///
  /// In en, this message translates to:
  /// **'Translated on device. Machine translation may contain mistakes.'**
  String get m537;

  /// Translation failed. Connect to Wi-Fi, check storage and retry. No result was saved.
  ///
  /// In en, this message translates to:
  /// **'Translation failed. Connect to Wi-Fi, check storage and retry. No result was saved.'**
  String get m538;

  /// Please help me
  ///
  /// In en, this message translates to:
  /// **'Please help me'**
  String get m539;

  /// Please speak slowly
  ///
  /// In en, this message translates to:
  /// **'Please speak slowly'**
  String get m540;

  /// Please speak slowly.
  ///
  /// In en, this message translates to:
  /// **'Please speak slowly.'**
  String get m542;

  /// I will pay by card
  ///
  /// In en, this message translates to:
  /// **'I will pay by card'**
  String get m543;

  /// I will pay by card.
  ///
  /// In en, this message translates to:
  /// **'I will pay by card.'**
  String get m545;

  /// I would like to go to the airport
  ///
  /// In en, this message translates to:
  /// **'I would like to go to the airport'**
  String get m546;

  /// I would like to go to the airport.
  ///
  /// In en, this message translates to:
  /// **'I would like to go to the airport.'**
  String get m548;

  /// Saved translations
  ///
  /// In en, this message translates to:
  /// **'Saved translations'**
  String get m549;

  /// Travel records could not be read. Existing data is preserved; saving is disabled.
  ///
  /// In en, this message translates to:
  /// **'Travel records could not be read. Existing data is preserved; saving is disabled.'**
  String get m555;

  /// Could not save travel records. Please retry.
  ///
  /// In en, this message translates to:
  /// **'Could not save travel records. Please retry.'**
  String get m557;

  /// Could not save travel records.
  ///
  /// In en, this message translates to:
  /// **'Could not save travel records.'**
  String get m558;

  /// All fields
  ///
  /// In en, this message translates to:
  /// **'All fields'**
  String get m559;

  /// Preparing Korean audio
  ///
  /// In en, this message translates to:
  /// **'Preparing Korean audio'**
  String get m560;

  /// Stop Korean audio
  ///
  /// In en, this message translates to:
  /// **'Stop Korean audio'**
  String get m561;

  /// AI sign example. Korean text: {p0}
  ///
  /// In en, this message translates to:
  /// **'AI sign example. Korean text: {p0}'**
  String m562(String p0);

  /// Photo unavailable
  ///
  /// In en, this message translates to:
  /// **'Photo unavailable'**
  String get m563;

  /// AI SIGN EXAMPLE
  ///
  /// In en, this message translates to:
  /// **'AI SIGN EXAMPLE'**
  String get m564;

  /// Powered by Google Translate
  ///
  /// In en, this message translates to:
  /// **'Powered by Google Translate'**
  String get m565;

  /// Ganpan Interpreter
  ///
  /// In en, this message translates to:
  /// **'Ganpan Interpreter'**
  String get m566;

  /// On-device translation
  ///
  /// In en, this message translates to:
  /// **'On-device translation'**
  String get m567;

  /// Translation is powered by Google ML Kit. The Flutter bridge is maintained by flutter-ml.dev. Language models are downloaded over Wi-Fi. Translation text is processed on your device. Microphone input uses a separate device speech provider.
  ///
  /// In en, this message translates to:
  /// **'Translation is powered by Google ML Kit. The Flutter bridge is maintained by flutter-ml.dev. Language models are downloaded over Wi-Fi. Translation text is processed on your device. Microphone input uses a separate device speech provider.'**
  String get m568;

  /// Automatic translations may contain errors. Google provides no translation warranties, including accuracy, reliability, merchantability, fitness for a particular purpose or noninfringement. Verify important expressions.
  ///
  /// In en, this message translates to:
  /// **'Automatic translations may contain errors. Google provides no translation warranties, including accuracy, reliability, merchantability, fitness for a particular purpose or noninfringement. Verify important expressions.'**
  String get m569;

  /// Street
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get m127;

  /// BUS
  ///
  /// In en, this message translates to:
  /// **'BUS'**
  String get xa308a9a7de;

  /// next {p0}
  ///
  /// In en, this message translates to:
  /// **'next {p0}'**
  String xa4baf2fca0(String p0);

  /// REVISIT
  ///
  /// In en, this message translates to:
  /// **'REVISIT'**
  String get x1eccdd18dd;

  /// CONTINUE
  ///
  /// In en, this message translates to:
  /// **'CONTINUE'**
  String get xff3dbb4248;

  /// START
  ///
  /// In en, this message translates to:
  /// **'START'**
  String get x7196e7c29d;

  /// {p0} / {p1} stages
  ///
  /// In en, this message translates to:
  /// **'{p0} / {p1} stages'**
  String xf31d169d42(String p0, String p1);

  /// {p0} milestones
  ///
  /// In en, this message translates to:
  /// **'{p0} milestones'**
  String xcbc27cf12e(String p0);

  /// {p0} cards
  ///
  /// In en, this message translates to:
  /// **'{p0} cards'**
  String xaed5f348ff(String p0);

  /// {p0} items
  ///
  /// In en, this message translates to:
  /// **'{p0} items'**
  String xd7d8262b09(String p0);

  /// {p0} words
  ///
  /// In en, this message translates to:
  /// **'{p0} words'**
  String xe7fb629260(String p0);

  /// {p0} known
  ///
  /// In en, this message translates to:
  /// **'{p0} known'**
  String x8d63c8636f(String p0);

  /// {p0} signs · about {p1} min
  ///
  /// In en, this message translates to:
  /// **'{p0} signs · about {p1} min'**
  String x4cc68c3d94(String p0, String p1);

  /// {p0} sign · {p1} word
  ///
  /// In en, this message translates to:
  /// **'{p0} sign · {p1} word'**
  String x0b68704153(String p0, String p1);

  /// {p0} sign · {p1} words
  ///
  /// In en, this message translates to:
  /// **'{p0} sign · {p1} words'**
  String x82bd422d6f(String p0, String p1);

  /// {p0} signs · {p1} word
  ///
  /// In en, this message translates to:
  /// **'{p0} signs · {p1} word'**
  String x035216cb98(String p0, String p1);

  /// {p0} signs · {p1} words
  ///
  /// In en, this message translates to:
  /// **'{p0} signs · {p1} words'**
  String xe22a963a5c(String p0, String p1);

  /// 112 · Police
  ///
  /// In en, this message translates to:
  /// **'112 · Police'**
  String get x08c0455146;

  /// 119 · Fire & ambulance
  ///
  /// In en, this message translates to:
  /// **'119 · Fire & ambulance'**
  String get x9457b51248;

  /// {p0} results
  ///
  /// In en, this message translates to:
  /// **'{p0} results'**
  String x13fde597a4(String p0);

  /// {p0} / {p1} correct
  ///
  /// In en, this message translates to:
  /// **'{p0} / {p1} correct'**
  String x148785e164(String p0, String p1);

  /// Language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get x89b86ab0e6;

  /// Language could not be saved. Please retry.
  ///
  /// In en, this message translates to:
  /// **'Language could not be saved. Please retry.'**
  String get x44fae7aa9e;

  /// Complete the Korean phrase.
  ///
  /// In en, this message translates to:
  /// **'Complete the Korean phrase.'**
  String get x6f840f9af7;

  /// Correct answer
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get xd670c2f759;

  /// Learning
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get x1016fcb2b4;

  /// Saved {p0}
  ///
  /// In en, this message translates to:
  /// **'Saved {p0}'**
  String xee3995e4e5(String p0);

  /// {p0} of {p1}
  ///
  /// In en, this message translates to:
  /// **'{p0} of {p1}'**
  String x0fc1616dd1(String p0, String p1);

  /// {p0} / {p1} complete
  ///
  /// In en, this message translates to:
  /// **'{p0} / {p1} complete'**
  String x3d348238cf(String p0, String p1);

  /// {p0}% · {p1} / {p2} correct
  ///
  /// In en, this message translates to:
  /// **'{p0}% · {p1} / {p2} correct'**
  String x6207decc7c(String p0, String p1, String p2);

  /// locked
  ///
  /// In en, this message translates to:
  /// **'locked'**
  String get xadec79fd87;

  /// available
  ///
  /// In en, this message translates to:
  /// **'available'**
  String get x7b231a50a4;

  /// inProgress
  ///
  /// In en, this message translates to:
  /// **'inProgress'**
  String get xa6cff91303;

  /// completed
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get x231e564db4;

  /// learn
  ///
  /// In en, this message translates to:
  /// **'learn'**
  String get x7dca5d4cdd;

  /// review
  ///
  /// In en, this message translates to:
  /// **'review'**
  String get x61e62b213a;

  /// quiz
  ///
  /// In en, this message translates to:
  /// **'quiz'**
  String get xd501d3ec02;

  /// My Learning
  ///
  /// In en, this message translates to:
  /// **'My Learning'**
  String get myLearning;

  /// Learning Settings
  ///
  /// In en, this message translates to:
  /// **'Learning Settings'**
  String get learningSettings;

  /// Audio Settings
  ///
  /// In en, this message translates to:
  /// **'Audio Settings'**
  String get audioSettings;

  /// Privacy & About
  ///
  /// In en, this message translates to:
  /// **'Privacy & About'**
  String get privacyAbout;

  /// Exam pass threshold
  ///
  /// In en, this message translates to:
  /// **'Exam pass threshold'**
  String get examPass;

  /// Applies to new field checkpoint attempts only. Regular stages stay at 80%. Existing attempts and unlocked stages keep their original rules.
  ///
  /// In en, this message translates to:
  /// **'Applies to new field checkpoint attempts only. Regular stages stay at 80%. Existing attempts and unlocked stages keep their original rules.'**
  String get examHint;

  /// {p0}% is needed to pass. Completed stages stay unlocked.
  ///
  /// In en, this message translates to:
  /// **'{p0}% is needed to pass. Completed stages stay unlocked.'**
  String passRequired(String p0);

  /// This attempt: {p0}% to pass
  ///
  /// In en, this message translates to:
  /// **'This attempt: {p0}% to pass'**
  String attemptThreshold(String p0);

  /// Speech volume
  ///
  /// In en, this message translates to:
  /// **'Speech volume'**
  String get ttsVolume;

  /// App speech only; device media volume and microphone levels stay unchanged. Changing volume restarts current speech from the beginning.
  ///
  /// In en, this message translates to:
  /// **'App speech only; device media volume and microphone levels stay unchanged. Changing volume restarts current speech from the beginning.'**
  String get ttsVolumeHint;

  /// Speech volume control is unavailable. Playback paused. Check your device voice engine and retry.
  ///
  /// In en, this message translates to:
  /// **'Speech volume control is unavailable. Playback paused. Check your device voice engine and retry.'**
  String get volumeUnavailable;

  /// Preview English voice
  ///
  /// In en, this message translates to:
  /// **'Preview English voice'**
  String get previewEnglish;

  /// Privacy policy
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyTitle;

  /// Draft · Before public release
  ///
  /// In en, this message translates to:
  /// **'Draft · Before public release'**
  String get privacyDraft;

  /// This draft describes the current Ganpan prototype. Legal review and release-specific verification are still required. It is available offline. No operator or contact details have been invented.
  ///
  /// In en, this message translates to:
  /// **'This draft describes the current Ganpan prototype. Legal review and release-specific verification are still required. It is available offline. No operator or contact details have been invented.'**
  String get privacyIntro;

  /// Learning records and settings
  ///
  /// In en, this message translates to:
  /// **'Learning records and settings'**
  String get privacyLocalTitle;

  /// Ganpan stores card judgments, review dates, stage answers and results, learning events, preferences and UI language in local app storage (SharedPreferences). The current app has no account or app-managed cloud sync. Device backup, browser storage and shared-device access follow platform settings; this storage is not a secure vault.
  ///
  /// In en, this message translates to:
  /// **'Ganpan stores card judgments, review dates, stage answers and results, learning events, preferences and UI language in local app storage (SharedPreferences). The current app has no account or app-managed cloud sync. Device backup, browser storage and shared-device access follow platform settings; this storage is not a secure vault.'**
  String get privacyLocal;

  /// Microphone and speech recognition
  ///
  /// In en, this message translates to:
  /// **'Microphone and speech recognition'**
  String get privacyMicTitle;

  /// The microphone is used when you start voice input. Recognition uses the device or browser speech provider, which may send audio to remote servers depending on provider settings and may require internet. Ganpan displays the transcript and does not implement recording audio files. Permission can be revoked in system or browser settings. Recognition comparison checks text, not pronunciation accuracy.
  ///
  /// In en, this message translates to:
  /// **'The microphone is used when you start voice input. Recognition uses the device or browser speech provider, which may send audio to remote servers depending on provider settings and may require internet. Ganpan displays the transcript and does not implement recording audio files. Permission can be revoked in system or browser settings. Recognition comparison checks text, not pronunciation accuracy.'**
  String get privacyMic;

  /// Device text-to-speech
  ///
  /// In en, this message translates to:
  /// **'Device text-to-speech'**
  String get privacyVoiceTitle;

  /// Learning text and requested translation results are passed to the selected device or browser TTS engine. Installed and network voices differ by engine. Network voices may require internet; the engine provider determines its processing and retention. Speech volume is an app-level request, not a change to system media volume.
  ///
  /// In en, this message translates to:
  /// **'Learning text and requested translation results are passed to the selected device or browser TTS engine. Installed and network voices differ by engine. Network voices may require internet; the engine provider determines its processing and retention. Speech volume is an app-level request, not a change to system media volume.'**
  String get privacyVoice;

  /// Translation and model downloads
  ///
  /// In en, this message translates to:
  /// **'Translation and model downloads'**
  String get privacyTranslationTitle;

  /// Korean–English text translation uses Google ML Kit on Android. Language models are downloaded over Wi-Fi; once installed, translation text is processed on the device. Web translation is unavailable. Google documents SDK diagnostics involving device/app information, identifiers and performance; confirm the installed SDK and its disclosures before release.
  ///
  /// In en, this message translates to:
  /// **'Korean–English text translation uses Google ML Kit on Android. Language models are downloaded over Wi-Fi; once installed, translation text is processed on the device. Web translation is unavailable. Google documents SDK diagnostics involving device/app information, identifiers and performance; confirm the installed SDK and its disclosures before release.'**
  String get privacyTranslation;

  /// Saved expressions and clipboard
  ///
  /// In en, this message translates to:
  /// **'Saved expressions and clipboard'**
  String get privacySavedTitle;

  /// Interpreter input and results are held in the current screen. Save expression stores the Korean/English pair and date in the local travel wordbook; its learning/review state is also local. Saved expressions are machine translations. Copy writes the result to the system clipboard, where other software and clipboard history may have access.
  ///
  /// In en, this message translates to:
  /// **'Interpreter input and results are held in the current screen. Save expression stores the Korean/English pair and date in the local travel wordbook; its learning/review state is also local. Saved expressions are machine translations. Copy writes the result to the system clipboard, where other software and clipboard history may have access.'**
  String get privacySaved;

  /// Deletion and recovery copies
  ///
  /// In en, this message translates to:
  /// **'Deletion and recovery copies'**
  String get privacyDeleteTitle;

  /// Reset learning data clears active card records, sessions and quizzes while retaining preferences, stages, saved travel expressions and a recovery copy. Reset stages clears stage attempts/completion and keeps card records, preferences and a recovery copy. These resets are not full erasure. For all local Ganpan data, including saved expressions and backups, clear the app’s storage in OS settings or this site’s browser data. Platform backups and downloaded models may need separate management.
  ///
  /// In en, this message translates to:
  /// **'Reset learning data clears active card records, sessions and quizzes while retaining preferences, stages, saved travel expressions and a recovery copy. Reset stages clears stage attempts/completion and keeps card records, preferences and a recovery copy. These resets are not full erasure. For all local Ganpan data, including saved expressions and backups, clear the app’s storage in OS settings or this site’s browser data. Platform backups and downloaded models may need separate management.'**
  String get privacyDelete;

  /// External services and internet
  ///
  /// In en, this message translates to:
  /// **'External services and internet'**
  String get privacyExternalTitle;

  /// Model downloads, some speech providers and external links may need internet. Emergency calls open a confirmed number in the device dialer. Google attribution links open an external service only when tapped. Platform and provider policies apply to their processing; this prototype has not been audited to prove zero network traffic or zero SDK telemetry.
  ///
  /// In en, this message translates to:
  /// **'Model downloads, some speech providers and external links may need internet. Emergency calls open a confirmed number in the device dialer. Google attribution links open an external service only when tapped. Platform and provider policies apply to their processing; this prototype has not been audited to prove zero network traffic or zero SDK telemetry.'**
  String get privacyExternal;

  /// Before release
  ///
  /// In en, this message translates to:
  /// **'Before release'**
  String get privacyReleaseTitle;

  /// Confirm the operator/contact, legal basis and jurisdiction, retention/deletion commitments, platform backups, exact SDK versions and provider policies, store privacy disclosures, and reviewed translations. Do not publish this draft as a final legal policy without that review.
  ///
  /// In en, this message translates to:
  /// **'Confirm the operator/contact, legal basis and jurisdiction, retention/deletion commitments, platform backups, exact SDK versions and provider policies, store privacy disclosures, and reviewed translations. Do not publish this draft as a final legal policy without that review.'**
  String get privacyRelease;

  /// Learning data management
  ///
  /// In en, this message translates to:
  /// **'Learning data management'**
  String get dataManagement;

  /// App information
  ///
  /// In en, this message translates to:
  /// **'App information'**
  String get appInfo;

  /// Learn Korean from signs and everyday travel expressions. Learning records stay on this device.
  ///
  /// In en, this message translates to:
  /// **'Learn Korean from signs and everyday travel expressions. Learning records stay on this device.'**
  String get appDescription;

  /// Open-source licenses
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get licenses;

  /// App version could not be read. Please retry.
  ///
  /// In en, this message translates to:
  /// **'App version could not be read. Please retry.'**
  String get versionUnavailable;

  /// Words to review
  ///
  /// In en, this message translates to:
  /// **'Words to review'**
  String get reviewCollection;

  /// Review list and filters
  ///
  /// In en, this message translates to:
  /// **'Review list and filters'**
  String get reviewFilters;

  /// {p0} due · {p1} marked for review
  ///
  /// In en, this message translates to:
  /// **'{p0} due · {p1} marked for review'**
  String reviewSummary(String p0, String p1);

  /// Auto-play translation
  ///
  /// In en, this message translates to:
  /// **'Auto-play translation'**
  String get cAutoSpeak;

  /// Speech recognition network error. Check your connection and try again.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition network error. Check your connection and try again.'**
  String get speechNetwork;

  /// Speech recognition service is unavailable. Check your device speech service and try again.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition service is unavailable. Check your device speech service and try again.'**
  String get speechUnavailable;

  /// Speech recognition failed. Please try again.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition failed. Please try again.'**
  String get speechFailed;

  /// Clear conversation
  ///
  /// In en, this message translates to:
  /// **'Clear conversation'**
  String get cClear;

  /// Clear this conversation?
  ///
  /// In en, this message translates to:
  /// **'Clear this conversation?'**
  String get cClearTitle;

  /// Messages will be removed from this screen. Saved expressions will stay in Travel Vocabulary.
  ///
  /// In en, this message translates to:
  /// **'Messages will be removed from this screen. Saved expressions will stay in Travel Vocabulary.'**
  String get cClearBody;

  /// Ready for a conversation
  ///
  /// In en, this message translates to:
  /// **'Ready for a conversation'**
  String get cEmptyTitle;

  /// Tap either microphone, or type a message.
  ///
  /// In en, this message translates to:
  /// **'Tap either microphone, or type a message.'**
  String get cEmptyBody;

  /// Conversation stays here until you leave this session. Save expressions to keep them.
  ///
  /// In en, this message translates to:
  /// **'Conversation stays here until you leave this session. Save expressions to keep them.'**
  String get cTransient;

  /// Translation unavailable · Android app required.
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable · Android app required.'**
  String get cUnavailable;

  /// Speak Korean
  ///
  /// In en, this message translates to:
  /// **'Speak Korean'**
  String get cSpeakKo;

  /// Speak English
  ///
  /// In en, this message translates to:
  /// **'Speak English'**
  String get cSpeakEn;

  /// Keyboard input
  ///
  /// In en, this message translates to:
  /// **'Keyboard input'**
  String get cKeyboard;

  /// Close text input
  ///
  /// In en, this message translates to:
  /// **'Close text input'**
  String get cCloseKeyboard;

  /// Input language
  ///
  /// In en, this message translates to:
  /// **'Input language'**
  String get cInputLanguage;

  /// Listening…
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get cListening;

  /// Recognizing…
  ///
  /// In en, this message translates to:
  /// **'Recognizing…'**
  String get cRecognizing;

  /// Translating…
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get cTranslating;

  /// Speaking…
  ///
  /// In en, this message translates to:
  /// **'Speaking…'**
  String get cSpeaking;

  /// Error
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get cError;

  /// Stop recording
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get cFinish;

  /// Stop audio and microphone
  ///
  /// In en, this message translates to:
  /// **'Stop audio and microphone'**
  String get cStop;

  /// Retry translation
  ///
  /// In en, this message translates to:
  /// **'Retry translation'**
  String get cRetry;

  /// Could not translate. Your original message is kept. Check Wi-Fi and storage, then retry.
  ///
  /// In en, this message translates to:
  /// **'Could not translate. Your original message is kept. Check Wi-Fi and storage, then retry.'**
  String get cFailed;

  /// Could not save auto-play setting. Please retry.
  ///
  /// In en, this message translates to:
  /// **'Could not save auto-play setting. Please retry.'**
  String get cAutoSaveFailed;

  /// Read original
  ///
  /// In en, this message translates to:
  /// **'Read original'**
  String get cReadSource;

  /// Type a short message
  ///
  /// In en, this message translates to:
  /// **'Type a short message'**
  String get cTextHint;

  /// Machine translation may contain mistakes.
  ///
  /// In en, this message translates to:
  /// **'Machine translation may contain mistakes.'**
  String get cMachineNote;

  /// Waiting to send translation…
  ///
  /// In en, this message translates to:
  /// **'Waiting to send translation…'**
  String get serverWaiting;

  /// Translation in progress · waiting for the server…
  ///
  /// In en, this message translates to:
  /// **'Translation in progress · waiting for the server…'**
  String get serverTranslating;

  /// Server translation complete.
  ///
  /// In en, this message translates to:
  /// **'Server translation complete.'**
  String get serverComplete;

  /// Server translation is not configured.
  ///
  /// In en, this message translates to:
  /// **'Server translation is not configured.'**
  String get serverNotConfigured;

  /// Server translation supports Korean and English only.
  ///
  /// In en, this message translates to:
  /// **'Server translation supports Korean and English only.'**
  String get serverUnsupportedLanguage;

  /// Could not connect to the translation server. Your original message is kept. Offline travel expressions are still available.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the translation server. Your original message is kept. Offline travel expressions are still available.'**
  String get serverConnectionFailed;

  /// Server translation timed out. Your message is kept. Retry when ready.
  ///
  /// In en, this message translates to:
  /// **'Server translation timed out. Your message is kept. Retry when ready.'**
  String get serverTimeout;

  /// The translation server is busy. Your message is kept. Try again later.
  ///
  /// In en, this message translates to:
  /// **'The translation server is busy. Your message is kept. Try again later.'**
  String get serverBusy;

  /// The translation server returned an invalid response. Please retry later.
  ///
  /// In en, this message translates to:
  /// **'The translation server returned an invalid response. Please retry later.'**
  String get serverInvalidResponse;

  /// The translation server could not accept this request. Your message is kept.
  ///
  /// In en, this message translates to:
  /// **'The translation server could not accept this request. Your message is kept.'**
  String get serverRejected;

  /// Translation server authentication failed. Please check your session.
  ///
  /// In en, this message translates to:
  /// **'Translation server authentication failed. Please check your session.'**
  String get serverAuthentication;

  /// Your translation server session has expired or requires sign-in.
  ///
  /// In en, this message translates to:
  /// **'Your translation server session has expired or requires sign-in.'**
  String get serverAuthenticationExpired;

  /// Could not renew translation server authentication. Please try signing in again when available.
  ///
  /// In en, this message translates to:
  /// **'Could not renew translation server authentication. Please try signing in again when available.'**
  String get serverAuthenticationRefreshFailed;

  /// Server translation cancelled. Your original message is kept.
  ///
  /// In en, this message translates to:
  /// **'Server translation cancelled. Your original message is kept.'**
  String get serverCancelled;

  /// Server translation
  ///
  /// In en, this message translates to:
  /// **'Server translation'**
  String get serverOnline;

  /// Device translation
  ///
  /// In en, this message translates to:
  /// **'Device translation'**
  String get serverDevice;

  /// Korean ⇄ English · your text is sent to the translation server.
  ///
  /// In en, this message translates to:
  /// **'Korean ⇄ English · your text is sent to the translation server.'**
  String get serverPrivacy;

  /// On-device translation may change the meaning. Reviewed travel expressions remain available offline.
  ///
  /// In en, this message translates to:
  /// **'On-device translation may change the meaning. Reviewed travel expressions remain available offline.'**
  String get serverOfflineCaution;

  /// Server machine translation · not reviewed
  ///
  /// In en, this message translates to:
  /// **'Server machine translation · not reviewed'**
  String get serverUnverified;

  /// Server reports this translation as verified.
  ///
  /// In en, this message translates to:
  /// **'Server reports this translation as verified.'**
  String get serverVerified;

  /// Cancel server translation
  ///
  /// In en, this message translates to:
  /// **'Cancel server translation'**
  String get serverCancel;

  /// Tester authentication
  ///
  /// In en, this message translates to:
  /// **'Tester authentication'**
  String get testerAuthTitle;

  /// Register your personal token issued by server administration. Never enter it as a translation.
  ///
  /// In en, this message translates to:
  /// **'Register your personal token issued by server administration. Never enter it as a translation.'**
  String get testerAuthHelp;

  /// Personal server token
  ///
  /// In en, this message translates to:
  /// **'Personal server token'**
  String get testerTokenLabel;

  /// Save token
  ///
  /// In en, this message translates to:
  /// **'Save token'**
  String get testerTokenRegister;

  /// Delete token
  ///
  /// In en, this message translates to:
  /// **'Delete token'**
  String get testerTokenDelete;

  /// Token saved on this device. Server validation is pending.
  ///
  /// In en, this message translates to:
  /// **'Token saved on this device. Server validation is pending.'**
  String get testerTokenSaved;

  /// Register a personal tester token before server translation.
  ///
  /// In en, this message translates to:
  /// **'Register a personal tester token before server translation.'**
  String get testerTokenMissing;

  /// The token was rejected or is no longer valid. Register a newly issued token.
  ///
  /// In en, this message translates to:
  /// **'The token was rejected or is no longer valid. Register a newly issued token.'**
  String get testerTokenRejected;

  /// Token storage could not be confirmed. Wait for pending work to finish, then retry Delete token before saving again.
  ///
  /// In en, this message translates to:
  /// **'Token storage could not be confirmed. Wait for pending work to finish, then retry Delete token before saving again.'**
  String get testerTokenStorageError;

  /// Enter only the token value, without Bearer, spaces or line breaks.
  ///
  /// In en, this message translates to:
  /// **'Enter only the token value, without Bearer, spaces or line breaks.'**
  String get testerTokenInvalid;

  /// No token registered on this device.
  ///
  /// In en, this message translates to:
  /// **'No token registered on this device.'**
  String get testerTokenAbsent;

  /// Token deleted from this device.
  ///
  /// In en, this message translates to:
  /// **'Token deleted from this device.'**
  String get testerTokenDeleted;

  /// Checking saved token…
  ///
  /// In en, this message translates to:
  /// **'Checking saved token…'**
  String get testerTokenChecking;

  /// Server: {p0}
  ///
  /// In en, this message translates to:
  /// **'Server: {p0}'**
  String testerTokenAudience(String p0);

  /// Translation server connection
  ///
  /// In en, this message translates to:
  /// **'Translation server connection'**
  String get pairTitle;

  /// Enter the 8-digit connection code issued by your home server.
  ///
  /// In en, this message translates to:
  /// **'Enter the 8-digit connection code issued by your home server.'**
  String get pairHelp;

  /// 8-digit connection code
  ///
  /// In en, this message translates to:
  /// **'8-digit connection code'**
  String get pairCodeLabel;

  /// Connect
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get pairConnect;

  /// Connecting to the server…
  ///
  /// In en, this message translates to:
  /// **'Connecting to the server…'**
  String get pairConnecting;

  /// Translation server connected
  ///
  /// In en, this message translates to:
  /// **'Translation server connected'**
  String get pairConnected;

  /// Expires: {p0} (device time)
  ///
  /// In en, this message translates to:
  /// **'Expires: {p0} (device time)'**
  String pairExpiresAt(String p0);

  /// Disconnect
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get pairDisconnect;

  /// Stopping local access and checking server revocation…
  ///
  /// In en, this message translates to:
  /// **'Stopping local access and checking server revocation…'**
  String get pairDisconnecting;

  /// Checking server connection…
  ///
  /// In en, this message translates to:
  /// **'Checking server connection…'**
  String get pairChecking;

  /// Authentication expired or was revoked. Connect with a new code.
  ///
  /// In en, this message translates to:
  /// **'Authentication expired or was revoked. Connect with a new code.'**
  String get pairExpired;

  /// A previous tester token has no expiry information. Disconnect it before connecting with a code.
  ///
  /// In en, this message translates to:
  /// **'A previous tester token has no expiry information. Disconnect it before connecting with a code.'**
  String get pairLegacy;

  /// Local translation access is stopped. Server revocation is unconfirmed. Retry disconnecting.
  ///
  /// In en, this message translates to:
  /// **'Local translation access is stopped. Server revocation is unconfirmed. Retry disconnecting.'**
  String get pairLocallyStopped;

  /// Retry disconnect
  ///
  /// In en, this message translates to:
  /// **'Retry disconnect'**
  String get pairRetryDisconnect;

  /// Clear this device's credentials only
  ///
  /// In en, this message translates to:
  /// **'Clear this device\'s credentials only'**
  String get pairForgetLocal;

  /// This clears local credentials only. It does not confirm server revocation.
  ///
  /// In en, this message translates to:
  /// **'This clears local credentials only. It does not confirm server revocation.'**
  String get pairLocalWarning;

  /// Secure storage could not be confirmed. Wait for pending work to finish, clear this device's credentials, then reconnect.
  ///
  /// In en, this message translates to:
  /// **'Secure storage could not be confirmed. Wait for pending work to finish, clear this device\'s credentials, then reconnect.'**
  String get pairStorageError;

  /// The code is invalid, expired or already used. Request a new code.
  ///
  /// In en, this message translates to:
  /// **'The code is invalid, expired or already used. Request a new code.'**
  String get pairInvalidCode;

  /// Please wait before trying again.
  ///
  /// In en, this message translates to:
  /// **'Please wait before trying again.'**
  String get pairLimited;

  /// The translation server is unavailable. Try again later.
  ///
  /// In en, this message translates to:
  /// **'The translation server is unavailable. Try again later.'**
  String get pairUnavailable;

  /// Could not connect to the translation server. Check your network.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the translation server. Check your network.'**
  String get pairConnectionFailed;

  /// The server response timed out. Check the connection state before retrying.
  ///
  /// In en, this message translates to:
  /// **'The server response timed out. Check the connection state before retrying.'**
  String get pairTimeout;

  /// The server response could not be verified. Please try again later.
  ///
  /// In en, this message translates to:
  /// **'The server response could not be verified. Please try again later.'**
  String get pairInvalidResponse;

  /// Server disconnection was not confirmed. Local access is stopped; retry disconnecting.
  ///
  /// In en, this message translates to:
  /// **'Server disconnection was not confirmed. Local access is stopped; retry disconnecting.'**
  String get pairRevokeFailed;

  /// Connection cancelled. Request a new code if the previous code was used.
  ///
  /// In en, this message translates to:
  /// **'Connection cancelled. Request a new code if the previous code was used.'**
  String get pairCancelled;

  /// Server connection revoked and this device's credentials deleted.
  ///
  /// In en, this message translates to:
  /// **'Server connection revoked and this device\'s credentials deleted.'**
  String get pairDisconnected;

  /// Credentials removed from this device. Server revocation is not confirmed.
  ///
  /// In en, this message translates to:
  /// **'Credentials removed from this device. Server revocation is not confirmed.'**
  String get pairLocalCleared;

  /// Server connection revoked, but local cleanup is unconfirmed. Clear this device's credentials.
  ///
  /// In en, this message translates to:
  /// **'Server connection revoked, but local cleanup is unconfirmed. Clear this device\'s credentials.'**
  String get pairRemoteRevokedLocalError;

  /// Connect to the translation server with an 8-digit code first.
  ///
  /// In en, this message translates to:
  /// **'Connect to the translation server with an 8-digit code first.'**
  String get pairRequired;

  /// Vocabulary
  ///
  /// In en, this message translates to:
  /// **'Vocabulary'**
  String get tVocabulary;

  /// Directions
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get tDirections;

  /// Order food and understand the menu.
  ///
  /// In en, this message translates to:
  /// **'Order food and understand the menu.'**
  String get tRestaurantDescription;

  /// Take a coffee break.
  ///
  /// In en, this message translates to:
  /// **'Take a coffee break.'**
  String get tCafeDescription;

  /// Use public transport and find an exit.
  ///
  /// In en, this message translates to:
  /// **'Use public transport and find an exit.'**
  String get tTransportDescription;

  /// Find shops and pay for essentials.
  ///
  /// In en, this message translates to:
  /// **'Find shops and pay for essentials.'**
  String get tShoppingDescription;

  /// Check in and ask about your room.
  ///
  /// In en, this message translates to:
  /// **'Check in and ask about your room.'**
  String get tStayDescription;

  /// Find entrances, exits and nearby places.
  ///
  /// In en, this message translates to:
  /// **'Find entrances, exits and nearby places.'**
  String get tDirectionsDescription;

  /// Explore and ask before taking photos.
  ///
  /// In en, this message translates to:
  /// **'Explore and ask before taking photos.'**
  String get tSightseeingDescription;

  /// Greet people and ask for help.
  ///
  /// In en, this message translates to:
  /// **'Greet people and ask for help.'**
  String get tEverydayDescription;

  /// Choose a situation. Read, listen and understand.
  ///
  /// In en, this message translates to:
  /// **'Choose a situation. Read, listen and understand.'**
  String get tLearnIntro;

  /// Find the words you need for your trip.
  ///
  /// In en, this message translates to:
  /// **'Find the words you need for your trip.'**
  String get tVocabularyIntro;

  /// Explore signs by travel situation.
  ///
  /// In en, this message translates to:
  /// **'Explore signs by travel situation.'**
  String get tSignsIntro;

  /// Korean for your trip
  ///
  /// In en, this message translates to:
  /// **'Korean for your trip'**
  String get tKoreanForTrip;

  /// {p0} words · {p1} signs
  ///
  /// In en, this message translates to:
  /// **'{p0} words · {p1} signs'**
  String tCategoryCounts(String p0, String p1);

  /// {p0} signs
  ///
  /// In en, this message translates to:
  /// **'{p0} signs'**
  String tSignCount(String p0);

  /// Nothing here yet
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get tEmptyTitle;

  /// This category could not be found.
  ///
  /// In en, this message translates to:
  /// **'This category could not be found.'**
  String get tCategoryMissing;

  /// Content unavailable
  ///
  /// In en, this message translates to:
  /// **'Content unavailable'**
  String get tContentMissing;

  /// Search signs
  ///
  /// In en, this message translates to:
  /// **'Search signs'**
  String get tSearchSigns;

  /// Search words
  ///
  /// In en, this message translates to:
  /// **'Search words'**
  String get tSearchWords;

  /// Try another search in this category.
  ///
  /// In en, this message translates to:
  /// **'Try another search in this category.'**
  String get tSearchEmpty;

  /// No sign images in this category yet. You can still explore its words and sentences.
  ///
  /// In en, this message translates to:
  /// **'No sign images in this category yet. You can still explore its words and sentences.'**
  String get tSignsEmpty;

  /// No words in this category yet.
  ///
  /// In en, this message translates to:
  /// **'No words in this category yet.'**
  String get tWordsEmpty;

  /// No sentences in this category yet.
  ///
  /// In en, this message translates to:
  /// **'No sentences in this category yet.'**
  String get tSentencesEmpty;

  /// No conversations in this category yet.
  ///
  /// In en, this message translates to:
  /// **'No conversations in this category yet.'**
  String get tConversationEmpty;

  /// Word details
  ///
  /// In en, this message translates to:
  /// **'Word details'**
  String get tWordDetails;

  /// This word could not be found.
  ///
  /// In en, this message translates to:
  /// **'This word could not be found.'**
  String get tWordMissing;

  /// Example sentence
  ///
  /// In en, this message translates to:
  /// **'Example sentence'**
  String get tExampleSentence;

  /// Marked as learned
  ///
  /// In en, this message translates to:
  /// **'Marked as learned'**
  String get tMarkedLearned;

  /// Mark as learned
  ///
  /// In en, this message translates to:
  /// **'Mark as learned'**
  String get tMarkLearned;

  /// Sign details
  ///
  /// In en, this message translates to:
  /// **'Sign details'**
  String get tSignDetails;

  /// This sign is not available in this category.
  ///
  /// In en, this message translates to:
  /// **'This sign is not available in this category.'**
  String get tSignMissing;

  /// Learn this sign
  ///
  /// In en, this message translates to:
  /// **'Learn this sign'**
  String get tLearnSign;

  /// Sentences
  ///
  /// In en, this message translates to:
  /// **'Sentences'**
  String get tSentences;

  /// Conversation
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get tConversation;

  /// Learning example dialogue
  ///
  /// In en, this message translates to:
  /// **'Learning example dialogue'**
  String get tSampleDialogue;

  /// Previous step
  ///
  /// In en, this message translates to:
  /// **'Previous step'**
  String get tPreviousStep;

  /// Staff
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get tStaff;

  /// Traveler
  ///
  /// In en, this message translates to:
  /// **'Traveler'**
  String get tTraveler;

  /// Local
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get tLocal;

  /// Ordering to go
  ///
  /// In en, this message translates to:
  /// **'Ordering to go'**
  String get tOrderingToGo;

  /// Will you eat here?
  ///
  /// In en, this message translates to:
  /// **'Will you eat here?'**
  String get tEatHere;

  /// Ordering a coffee
  ///
  /// In en, this message translates to:
  /// **'Ordering a coffee'**
  String get tOrderingCoffee;

  /// What would you like?
  ///
  /// In en, this message translates to:
  /// **'What would you like?'**
  String get tWhatWouldYouLike;

  /// Finding an exit
  ///
  /// In en, this message translates to:
  /// **'Finding an exit'**
  String get tFindingExit;

  /// It is over there.
  ///
  /// In en, this message translates to:
  /// **'It is over there.'**
  String get tOverThere;

  /// Paying in a shop
  ///
  /// In en, this message translates to:
  /// **'Paying in a shop'**
  String get tPayingShop;

  /// Would you like to pay by card?
  ///
  /// In en, this message translates to:
  /// **'Would you like to pay by card?'**
  String get tWouldPayCard;

  /// Checking in
  ///
  /// In en, this message translates to:
  /// **'Checking in'**
  String get tCheckingIn;

  /// Do you have a reservation?
  ///
  /// In en, this message translates to:
  /// **'Do you have a reservation?'**
  String get tHaveReservation;

  /// Asking for directions
  ///
  /// In en, this message translates to:
  /// **'Asking for directions'**
  String get tAskingDirections;

  /// Asking to take a photo
  ///
  /// In en, this message translates to:
  /// **'Asking to take a photo'**
  String get tAskingPhoto;

  /// Yes, that is fine.
  ///
  /// In en, this message translates to:
  /// **'Yes, that is fine.'**
  String get tYesFine;

  /// A simple greeting
  ///
  /// In en, this message translates to:
  /// **'A simple greeting'**
  String get tSimpleGreeting;

  /// Ready to explore Korea?
  ///
  /// In en, this message translates to:
  /// **'Ready to explore Korea?'**
  String get tTravelHero;

  /// Travel tools and useful Korean, close at hand.
  ///
  /// In en, this message translates to:
  /// **'Travel tools and useful Korean, close at hand.'**
  String get tTravelHeroBody;

  /// Korean ↔ English · voice and text
  ///
  /// In en, this message translates to:
  /// **'Korean ↔ English · voice and text'**
  String get tInterpreterSubtitle;

  /// Camera · coming soon
  ///
  /// In en, this message translates to:
  /// **'Camera · coming soon'**
  String get tCameraComing;

  /// Photo capture and sign recognition are not available yet.
  ///
  /// In en, this message translates to:
  /// **'Photo capture and sign recognition are not available yet.'**
  String get tCameraUnavailable;

  /// View contacts and phrases. Confirm before opening the dialer.
  ///
  /// In en, this message translates to:
  /// **'View contacts and phrases. Confirm before opening the dialer.'**
  String get tEmergencyHint;

  /// A little Korean for your trip
  ///
  /// In en, this message translates to:
  /// **'A little Korean for your trip'**
  String get tLearnShortcutTitle;

  /// Explore learning categories
  ///
  /// In en, this message translates to:
  /// **'Explore learning categories'**
  String get tExploreCategories;

  /// Camera
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get tCamera;

  /// Browse the included sign examples, or type the Korean text into the interpreter.
  ///
  /// In en, this message translates to:
  /// **'Browse the included sign examples, or type the Korean text into the interpreter.'**
  String get tCameraAlternative;

  /// Browse signs
  ///
  /// In en, this message translates to:
  /// **'Browse signs'**
  String get tBrowseSigns;

  /// Stage practice
  ///
  /// In en, this message translates to:
  /// **'Stage practice'**
  String get tStagePractice;

  /// Learning collection
  ///
  /// In en, this message translates to:
  /// **'Learning collection'**
  String get tCollection;

  /// Saved translations & practice
  ///
  /// In en, this message translates to:
  /// **'Saved translations & practice'**
  String get tSavedPractice;

  /// Make Ganpan feel right for your trip.
  ///
  /// In en, this message translates to:
  /// **'Make Ganpan feel right for your trip.'**
  String get tSettingsHint;

  /// Learning history
  ///
  /// In en, this message translates to:
  /// **'Learning history'**
  String get tHistory;

  /// Learning dashboard
  ///
  /// In en, this message translates to:
  /// **'Learning dashboard'**
  String get tDashboard;

  /// Translation supports Korean ↔ English. Display language does not change translation languages.
  ///
  /// In en, this message translates to:
  /// **'Translation supports Korean ↔ English. Display language does not change translation languages.'**
  String get tTranslationLanguages;

  /// Step {p0}
  ///
  /// In en, this message translates to:
  /// **'Step {p0}'**
  String tStep(String p0);

  /// Meaning
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get tMeaning;

  /// Start learning
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get uStartLearning;

  /// Continue learning
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get uContinueLearning;

  /// Learn Korean
  ///
  /// In en, this message translates to:
  /// **'Learn Korean'**
  String get uLearnKorean;

  /// Categories
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get uCategories;

  /// Travel tools
  ///
  /// In en, this message translates to:
  /// **'Travel tools'**
  String get uTravelTools;

  /// Coming soon
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get uComingSoon;

  /// General
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get uGeneral;

  /// Speech
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get uSpeech;

  /// Learning
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get uLearning;

  /// Learning preferences
  ///
  /// In en, this message translates to:
  /// **'Learning preferences'**
  String get uLearningPreferences;

  /// Advanced settings
  ///
  /// In en, this message translates to:
  /// **'Advanced settings'**
  String get uAdvancedSettings;

  /// About
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get uAbout;

  /// Previous category
  ///
  /// In en, this message translates to:
  /// **'Previous category'**
  String get uPreviousCategory;

  /// Next category
  ///
  /// In en, this message translates to:
  /// **'Next category'**
  String get uNextCategory;

  /// Category {p0} of {p1}
  ///
  /// In en, this message translates to:
  /// **'Category {p0} of {p1}'**
  String uCategoryPosition(String p0, String p1);

  /// Learning position could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Learning position could not be saved.'**
  String get uPositionSaveFailed;

  /// Open phone app for {p0}?
  ///
  /// In en, this message translates to:
  /// **'Open phone app for {p0}?'**
  String rEmergencyPhoneTitle(String p0);

  /// This opens your phone app with {p0} ({p1}) ready to dial. Nothing is called until you press call there.
  ///
  /// In en, this message translates to:
  /// **'This opens your phone app with {p0} ({p1}) ready to dial. Nothing is called until you press call there.'**
  String rEmergencyPhoneBody(String p0, String p1);

  /// No phone dialer available. Dial {p0} manually in Korea.
  ///
  /// In en, this message translates to:
  /// **'No phone dialer available. Dial {p0} manually in Korea.'**
  String rEmergencyDialerUnavailable(String p0);

  /// {p0} {p1}
  ///
  /// In en, this message translates to:
  /// **'{p0} {p1}'**
  String rEmergencyContact(String p0, String p1);

  /// Police
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get rEmergencyPolice;

  /// Fire · Ambulance
  ///
  /// In en, this message translates to:
  /// **'Fire · Ambulance'**
  String get rEmergencyFireAmbulance;

  /// Help me!
  ///
  /// In en, this message translates to:
  /// **'Help me!'**
  String get rEmergencyHelpMe;

  /// I'm lost.
  ///
  /// In en, this message translates to:
  /// **'I\'m lost.'**
  String get rEmergencyLost;

  /// Please call an ambulance.
  ///
  /// In en, this message translates to:
  /// **'Please call an ambulance.'**
  String get rEmergencyAmbulance;

  /// Where am I?
  ///
  /// In en, this message translates to:
  /// **'Where am I?'**
  String get rEmergencyWhereAmI;

  /// Does anyone speak English?
  ///
  /// In en, this message translates to:
  /// **'Does anyone speak English?'**
  String get rEmergencyEnglish;

  /// No signs for {p0} yet
  ///
  /// In en, this message translates to:
  /// **'No signs for {p0} yet'**
  String rSignsEmptyCategory(String p0);

  /// Learn {p0}
  ///
  /// In en, this message translates to:
  /// **'Learn {p0}'**
  String rLearnCategory(String p0);

  /// Learn with {p0}
  ///
  /// In en, this message translates to:
  /// **'Learn with {p0}'**
  String rLearnWithCategory(String p0);

  /// Sign
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get rSign;

  /// Closed
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get rClosed;

  /// Translates on device · Korean ⇄ English
  ///
  /// In en, this message translates to:
  /// **'Translates on device · Korean ⇄ English'**
  String get rOnDevice;

  /// Translation unavailable · Android app required.
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable · Android app required.'**
  String get rTranslationUnavailable;

  /// Type in English
  ///
  /// In en, this message translates to:
  /// **'Type in English'**
  String get rTypeEnglish;

  /// Type in Korean
  ///
  /// In en, this message translates to:
  /// **'Type in Korean'**
  String get rTypeKorean;

  /// Photo cards
  ///
  /// In en, this message translates to:
  /// **'Photo cards'**
  String get rPhotoCards;

  /// Saved phrases
  ///
  /// In en, this message translates to:
  /// **'Saved phrases'**
  String get rSavedPhrases;

  /// Quiz
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get rQuiz;

  /// Speaking practice
  ///
  /// In en, this message translates to:
  /// **'Speaking practice'**
  String get rSpeakingPractice;

  /// Could not save automatic playback setting.
  ///
  /// In en, this message translates to:
  /// **'Could not save automatic playback setting.'**
  String get rAutoSaveFailed;

  /// Phrase saved.
  ///
  /// In en, this message translates to:
  /// **'Phrase saved.'**
  String get rPhraseSaved;

  /// Already saved.
  ///
  /// In en, this message translates to:
  /// **'Already saved.'**
  String get rPhraseDuplicate;

  /// Could not save this phrase.
  ///
  /// In en, this message translates to:
  /// **'Could not save this phrase.'**
  String get rPhraseSaveFailed;

  /// Translation failed.
  ///
  /// In en, this message translates to:
  /// **'Translation failed.'**
  String get rTranslationFailed;

  /// e.g. 안녕하세요 · annyeonghaseyo
  ///
  /// In en, this message translates to:
  /// **'e.g. 안녕하세요 · annyeonghaseyo'**
  String get rRomanizationExample;

  /// Mark as known
  ///
  /// In en, this message translates to:
  /// **'Mark as known'**
  String get rLessonKnown;

  /// Mark as known and continue
  ///
  /// In en, this message translates to:
  /// **'Mark as known and continue'**
  String get rLessonKnownContinue;

  /// Next word
  ///
  /// In en, this message translates to:
  /// **'Next word'**
  String get rLessonNextWord;

  /// Previous word
  ///
  /// In en, this message translates to:
  /// **'Previous word'**
  String get rLessonPreviousWord;

  /// Next sign
  ///
  /// In en, this message translates to:
  /// **'Next sign'**
  String get rLessonNextSign;

  /// Previous sign
  ///
  /// In en, this message translates to:
  /// **'Previous sign'**
  String get rLessonPreviousSign;

  /// Previous step
  ///
  /// In en, this message translates to:
  /// **'Previous step'**
  String get rLessonPreviousStep;

  /// Go to Signs
  ///
  /// In en, this message translates to:
  /// **'Go to Signs'**
  String get rLessonGoSigns;

  /// Go to Sentences
  ///
  /// In en, this message translates to:
  /// **'Go to Sentences'**
  String get rLessonGoSentences;

  /// Go to Dialogue
  ///
  /// In en, this message translates to:
  /// **'Go to Dialogue'**
  String get rLessonGoDialogue;

  /// Finish lesson
  ///
  /// In en, this message translates to:
  /// **'Finish lesson'**
  String get rLessonFinish;

  /// Close lesson and keep reading position
  ///
  /// In en, this message translates to:
  /// **'Close lesson and keep reading position'**
  String get rFinishLessonHint;

  /// Listen slowly
  ///
  /// In en, this message translates to:
  /// **'Listen slowly'**
  String get rLessonSlow;

  /// Play whole dialogue
  ///
  /// In en, this message translates to:
  /// **'Play whole dialogue'**
  String get rLessonWholeDialogue;

  /// Previous topic
  ///
  /// In en, this message translates to:
  /// **'Previous topic'**
  String get rLessonPreviousTopic;

  /// Next topic
  ///
  /// In en, this message translates to:
  /// **'Next topic'**
  String get rLessonNextTopic;

  /// Back
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get rLessonBack;

  /// Save sign
  ///
  /// In en, this message translates to:
  /// **'Save sign'**
  String get rLessonSaveSign;

  /// Example image
  ///
  /// In en, this message translates to:
  /// **'Example image'**
  String get rLessonExampleImage;

  /// Reading position: {p0}
  ///
  /// In en, this message translates to:
  /// **'Reading position: {p0}'**
  String rReadingStage(String p0);

  /// Reading word {p0} of {p1}
  ///
  /// In en, this message translates to:
  /// **'Reading word {p0} of {p1}'**
  String rWordPosition(String p0, String p1);

  /// Topic {p0} of {p1}
  ///
  /// In en, this message translates to:
  /// **'Topic {p0} of {p1}'**
  String rTopicPosition(String p0, String p1);

  /// Words
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get rLessonStepWords;

  /// Signs
  ///
  /// In en, this message translates to:
  /// **'Signs'**
  String get rLessonStepSigns;

  /// Sentences
  ///
  /// In en, this message translates to:
  /// **'Sentences'**
  String get rLessonStepSentences;

  /// Dialogue
  ///
  /// In en, this message translates to:
  /// **'Dialogue'**
  String get rLessonStepDialogue;

  /// Learn Korean with sign examples
  ///
  /// In en, this message translates to:
  /// **'Learn Korean with sign examples'**
  String get rHomeSignIntro;

  /// Display language: {p0}
  ///
  /// In en, this message translates to:
  /// **'Display language: {p0}'**
  String rDisplayLanguageSelected(String p0);

  /// {p0, plural, one{1 word} other{{p0} words}}
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, one{1 word} other{{p0} words}}'**
  String rWordCount(num p0);

  /// {p0, plural, one{1 sign} other{{p0} signs}}
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, one{1 sign} other{{p0} signs}}'**
  String rSignCount(num p0);

  /// {p0, plural, one{1 result} other{{p0} results}}
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, one{1 result} other{{p0} results}}'**
  String rResultCount(num p0);

  /// {p0, plural, one{1 word} other{{p0} words}} · {p1, plural, one{1 sign} other{{p1} signs}}
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, one{1 word} other{{p0} words}} · {p1, plural, one{1 sign} other{{p1} signs}}'**
  String rCategoryCounts(num p0, num p1);

  /// {p0, plural, one{1 sign} other{{p0} signs}} · offline examples
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, one{1 sign} other{{p0} signs}} · offline examples'**
  String rSignExamplesCount(num p0);

  /// {p0, plural, one{1 sign} other{{p0} signs}} · {p1} known
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, one{1 sign} other{{p0} signs}} · {p1} known'**
  String rSignsKnownCount(num p0, String p1);

  /// {p0, plural, one{1 sign} other{{p0} signs}} · about {p1} min
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, one{1 sign} other{{p0} signs}} · about {p1} min'**
  String rSignsMinutesCount(num p0, String p1);

  /// {p0, plural, one{1 sign} other{{p0} signs}} · {p1, plural, one{1 travel word learned} other{{p1} travel words learned}}
  ///
  /// In en, this message translates to:
  /// **'{p0, plural, one{1 sign} other{{p0} signs}} · {p1, plural, one{1 travel word learned} other{{p1} travel words learned}}'**
  String rLearnedCounts(num p0, num p1);

  /// {p0} / {p1, plural, one{1 sign learned} other{{p1} signs learned}} · {p2, plural, one{1 word or sign collected} other{{p2} words & signs collected}}
  ///
  /// In en, this message translates to:
  /// **'{p0} / {p1, plural, one{1 sign learned} other{{p1} signs learned}} · {p2, plural, one{1 word or sign collected} other{{p2} words & signs collected}}'**
  String rCollectionCounts(String p0, num p1, num p2);

  /// Choose a topic to begin.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic to begin.'**
  String get rHomeChooseTopic;

  /// AI-generated example photo
  ///
  /// In en, this message translates to:
  /// **'AI-generated example photo'**
  String get rSignPhotoCaption;

  /// Listen to {p0}
  ///
  /// In en, this message translates to:
  /// **'Listen to {p0}'**
  String rWordListen(String p0);

  /// Developer tools
  ///
  /// In en, this message translates to:
  /// **'Developer tools'**
  String get rDevelopment;

  /// Scenery · {p0}
  ///
  /// In en, this message translates to:
  /// **'Scenery · {p0}'**
  String rActiveScenery(String p0);

  /// Coffee
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get content_coffee_meaning;

  /// One coffee, please.
  ///
  /// In en, this message translates to:
  /// **'One coffee, please.'**
  String get content_coffee_exampleMeaning;

  /// Takeaway / to go
  ///
  /// In en, this message translates to:
  /// **'Takeaway / to go'**
  String get content_takeaway_meaning;

  /// To go, please.
  ///
  /// In en, this message translates to:
  /// **'To go, please.'**
  String get content_takeaway_exampleMeaning;

  /// Gimbap
  ///
  /// In en, this message translates to:
  /// **'Gimbap'**
  String get content_gimbap_meaning;

  /// One gimbap, please.
  ///
  /// In en, this message translates to:
  /// **'One gimbap, please.'**
  String get content_gimbap_exampleMeaning;

  /// Menu
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get content_menu_meaning;

  /// Could I see the menu?
  ///
  /// In en, this message translates to:
  /// **'Could I see the menu?'**
  String get content_menu_exampleMeaning;

  /// Water
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get content_water_meaning;

  /// Some water, please.
  ///
  /// In en, this message translates to:
  /// **'Some water, please.'**
  String get content_water_exampleMeaning;

  /// Exit
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get content_exit_meaning;

  /// Where is the exit?
  ///
  /// In en, this message translates to:
  /// **'Where is the exit?'**
  String get content_exit_exampleMeaning;

  /// Parking
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get content_parking_meaning;

  /// Can I park here?
  ///
  /// In en, this message translates to:
  /// **'Can I park here?'**
  String get content_parking_exampleMeaning;

  /// Subway
  ///
  /// In en, this message translates to:
  /// **'Subway'**
  String get content_subway_meaning;

  /// Where is the subway station?
  ///
  /// In en, this message translates to:
  /// **'Where is the subway station?'**
  String get content_subway_exampleMeaning;

  /// Ticket
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get content_ticket_meaning;

  /// One ticket, please.
  ///
  /// In en, this message translates to:
  /// **'One ticket, please.'**
  String get content_ticket_exampleMeaning;

  /// Reservation
  ///
  /// In en, this message translates to:
  /// **'Reservation'**
  String get content_reservation_meaning;

  /// I have a reservation.
  ///
  /// In en, this message translates to:
  /// **'I have a reservation.'**
  String get content_reservation_exampleMeaning;

  /// Room
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get content_room_meaning;

  /// Do you have a room available?
  ///
  /// In en, this message translates to:
  /// **'Do you have a room available?'**
  String get content_room_exampleMeaning;

  /// Luggage
  ///
  /// In en, this message translates to:
  /// **'Luggage'**
  String get content_luggage_meaning;

  /// Could I leave my luggage here?
  ///
  /// In en, this message translates to:
  /// **'Could I leave my luggage here?'**
  String get content_luggage_exampleMeaning;

  /// Key
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get content_key_meaning;

  /// I lost my key.
  ///
  /// In en, this message translates to:
  /// **'I lost my key.'**
  String get content_key_exampleMeaning;

  /// Pharmacy
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get content_pharmacy_meaning;

  /// Is there a pharmacy nearby?
  ///
  /// In en, this message translates to:
  /// **'Is there a pharmacy nearby?'**
  String get content_pharmacy_exampleMeaning;

  /// Open for business
  ///
  /// In en, this message translates to:
  /// **'Open for business'**
  String get content_open_meaning;

  /// We are open now.
  ///
  /// In en, this message translates to:
  /// **'We are open now.'**
  String get content_open_exampleMeaning;

  /// Convenience store
  ///
  /// In en, this message translates to:
  /// **'Convenience store'**
  String get content_store_meaning;

  /// I am going to the convenience store.
  ///
  /// In en, this message translates to:
  /// **'I am going to the convenience store.'**
  String get content_store_exampleMeaning;

  /// Payment / checkout
  ///
  /// In en, this message translates to:
  /// **'Payment / checkout'**
  String get content_checkout_meaning;

  /// I would like to pay, please.
  ///
  /// In en, this message translates to:
  /// **'I would like to pay, please.'**
  String get content_checkout_exampleMeaning;

  /// Price
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get content_price_meaning;

  /// How much is it?
  ///
  /// In en, this message translates to:
  /// **'How much is it?'**
  String get content_price_exampleMeaning;

  /// Entrance
  ///
  /// In en, this message translates to:
  /// **'Entrance'**
  String get content_entrance_meaning;

  /// Where is the entrance?
  ///
  /// In en, this message translates to:
  /// **'Where is the entrance?'**
  String get content_entrance_exampleMeaning;

  /// Photo
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get content_photo_meaning;

  /// May I take a photo?
  ///
  /// In en, this message translates to:
  /// **'May I take a photo?'**
  String get content_photo_exampleMeaning;

  /// Museum
  ///
  /// In en, this message translates to:
  /// **'Museum'**
  String get content_museum_meaning;

  /// I would like to go to the museum.
  ///
  /// In en, this message translates to:
  /// **'I would like to go to the museum.'**
  String get content_museum_exampleMeaning;

  /// Map
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get content_map_meaning;

  /// Could I see a map?
  ///
  /// In en, this message translates to:
  /// **'Could I see a map?'**
  String get content_map_exampleMeaning;

  /// Hello
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get content_hello_meaning;

  /// Hello.
  ///
  /// In en, this message translates to:
  /// **'Hello.'**
  String get content_hello_exampleMeaning;

  /// Thank you
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get content_thanks_meaning;

  /// Thank you.
  ///
  /// In en, this message translates to:
  /// **'Thank you.'**
  String get content_thanks_exampleMeaning;

  /// I am sorry
  ///
  /// In en, this message translates to:
  /// **'I am sorry'**
  String get content_sorry_meaning;

  /// I am sorry.
  ///
  /// In en, this message translates to:
  /// **'I am sorry.'**
  String get content_sorry_exampleMeaning;

  /// Restroom
  ///
  /// In en, this message translates to:
  /// **'Restroom'**
  String get content_restroom_meaning;

  /// Where is the restroom?
  ///
  /// In en, this message translates to:
  /// **'Where is the restroom?'**
  String get content_restroom_exampleMeaning;

  /// Coffee
  ///
  /// In en, this message translates to:
  /// **'Coffee'**
  String get content_sign_coffee_meaning;

  /// One coffee, please.
  ///
  /// In en, this message translates to:
  /// **'One coffee, please.'**
  String get content_sign_coffee_exampleMeaning;

  /// A neighborhood café
  ///
  /// In en, this message translates to:
  /// **'A neighborhood café'**
  String get content_sign_coffee_context;

  /// Look for this word when you need a coffee stop. Often paired with the name of the café.
  ///
  /// In en, this message translates to:
  /// **'Look for this word when you need a coffee stop. Often paired with the name of the café.'**
  String get content_sign_coffee_note;

  /// Takeaway / to go
  ///
  /// In en, this message translates to:
  /// **'Takeaway / to go'**
  String get content_sign_takeaway_meaning;

  /// To go, please.
  ///
  /// In en, this message translates to:
  /// **'To go, please.'**
  String get content_sign_takeaway_exampleMeaning;

  /// On the café window
  ///
  /// In en, this message translates to:
  /// **'On the café window'**
  String get content_sign_takeaway_context;

  /// On a food or café sign, 포장 means you can take your order away. It can also mean packaging in other contexts.
  ///
  /// In en, this message translates to:
  /// **'On a food or café sign, 포장 means you can take your order away. It can also mean packaging in other contexts.'**
  String get content_sign_takeaway_note;

  /// Gimbap
  ///
  /// In en, this message translates to:
  /// **'Gimbap'**
  String get content_sign_gimbap_meaning;

  /// One gimbap, please.
  ///
  /// In en, this message translates to:
  /// **'One gimbap, please.'**
  String get content_sign_gimbap_exampleMeaning;

  /// A small food shop
  ///
  /// In en, this message translates to:
  /// **'A small food shop'**
  String get content_sign_gimbap_context;

  /// A Korean seaweed rice roll with fillings. This sign usually means a quick, casual place to eat.
  ///
  /// In en, this message translates to:
  /// **'A Korean seaweed rice roll with fillings. This sign usually means a quick, casual place to eat.'**
  String get content_sign_gimbap_note;

  /// Menu
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get content_sign_menu_meaning;

  /// Could I see the menu?
  ///
  /// In en, this message translates to:
  /// **'Could I see the menu?'**
  String get content_sign_menu_exampleMeaning;

  /// Outside a restaurant
  ///
  /// In en, this message translates to:
  /// **'Outside a restaurant'**
  String get content_sign_menu_context;

  /// A familiar loanword. Look for 메뉴 near the entrance to check what a restaurant serves.
  ///
  /// In en, this message translates to:
  /// **'A familiar loanword. Look for 메뉴 near the entrance to check what a restaurant serves.'**
  String get content_sign_menu_note;

  /// Pharmacy
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get content_sign_pharmacy_meaning;

  /// Is there a pharmacy nearby?
  ///
  /// In en, this message translates to:
  /// **'Is there a pharmacy nearby?'**
  String get content_sign_pharmacy_exampleMeaning;

  /// A green pharmacy sign
  ///
  /// In en, this message translates to:
  /// **'A green pharmacy sign'**
  String get content_sign_pharmacy_context;

  /// 약 means medicine. The green cross is a common visual clue for a pharmacy.
  ///
  /// In en, this message translates to:
  /// **'약 means medicine. The green cross is a common visual clue for a pharmacy.'**
  String get content_sign_pharmacy_note;

  /// Open for business
  ///
  /// In en, this message translates to:
  /// **'Open for business'**
  String get content_sign_open_meaning;

  /// We are open now.
  ///
  /// In en, this message translates to:
  /// **'We are open now.'**
  String get content_sign_open_exampleMeaning;

  /// A shop window
  ///
  /// In en, this message translates to:
  /// **'A shop window'**
  String get content_sign_open_context;

  /// The business is currently open. 중 means an activity is in progress.
  ///
  /// In en, this message translates to:
  /// **'The business is currently open. 중 means an activity is in progress.'**
  String get content_sign_open_note;

  /// Convenience store
  ///
  /// In en, this message translates to:
  /// **'Convenience store'**
  String get content_sign_store_meaning;

  /// I’m going to the convenience store.
  ///
  /// In en, this message translates to:
  /// **'I’m going to the convenience store.'**
  String get content_sign_store_exampleMeaning;

  /// An everyday convenience store
  ///
  /// In en, this message translates to:
  /// **'An everyday convenience store'**
  String get content_sign_store_context;

  /// A small store for snacks, drinks and daily essentials. Many are open late or around the clock.
  ///
  /// In en, this message translates to:
  /// **'A small store for snacks, drinks and daily essentials. Many are open late or around the clock.'**
  String get content_sign_store_note;

  /// Payment / checkout
  ///
  /// In en, this message translates to:
  /// **'Payment / checkout'**
  String get content_sign_checkout_meaning;

  /// I’d like to pay, please.
  ///
  /// In en, this message translates to:
  /// **'I’d like to pay, please.'**
  String get content_sign_checkout_exampleMeaning;

  /// At the checkout counter
  ///
  /// In en, this message translates to:
  /// **'At the checkout counter'**
  String get content_sign_checkout_context;

  /// In a shop, 계산 marks where to pay. In other contexts, it can mean calculation.
  ///
  /// In en, this message translates to:
  /// **'In a shop, 계산 marks where to pay. In other contexts, it can mean calculation.'**
  String get content_sign_checkout_note;

  /// Exit
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get content_sign_exit_meaning;

  /// Where is the exit?
  ///
  /// In en, this message translates to:
  /// **'Where is the exit?'**
  String get content_sign_exit_exampleMeaning;

  /// In a subway station
  ///
  /// In en, this message translates to:
  /// **'In a subway station'**
  String get content_sign_exit_context;

  /// Look for 출구 and an exit number to find your way out. The opposite is 입구, entrance.
  ///
  /// In en, this message translates to:
  /// **'Look for 출구 and an exit number to find your way out. The opposite is 입구, entrance.'**
  String get content_sign_exit_note;

  /// Parking
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get content_sign_parking_meaning;

  /// Can I park here?
  ///
  /// In en, this message translates to:
  /// **'Can I park here?'**
  String get content_sign_parking_exampleMeaning;

  /// At a parking entrance
  ///
  /// In en, this message translates to:
  /// **'At a parking entrance'**
  String get content_sign_parking_context;

  /// 주차 indicates parking. 주차금지 means no parking, so look carefully for the full expression.
  ///
  /// In en, this message translates to:
  /// **'주차 indicates parking. 주차금지 means no parking, so look carefully for the full expression.'**
  String get content_sign_parking_note;

  /// Please help me
  ///
  /// In en, this message translates to:
  /// **'Please help me'**
  String get content_travel_help_meaning;

  /// Please help me.
  ///
  /// In en, this message translates to:
  /// **'Please help me.'**
  String get content_travel_help_exampleMeaning;

  /// Please speak slowly
  ///
  /// In en, this message translates to:
  /// **'Please speak slowly'**
  String get content_travel_slowly_meaning;

  /// Please speak slowly.
  ///
  /// In en, this message translates to:
  /// **'Please speak slowly.'**
  String get content_travel_slowly_exampleMeaning;

  /// I will pay by card
  ///
  /// In en, this message translates to:
  /// **'I will pay by card'**
  String get content_travel_card_meaning;

  /// I will pay by card.
  ///
  /// In en, this message translates to:
  /// **'I will pay by card.'**
  String get content_travel_card_exampleMeaning;

  /// I would like to go to the airport
  ///
  /// In en, this message translates to:
  /// **'I would like to go to the airport'**
  String get content_travel_airport_meaning;

  /// I would like to go to the airport.
  ///
  /// In en, this message translates to:
  /// **'I would like to go to the airport.'**
  String get content_travel_airport_exampleMeaning;

  /// Restaurant
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get content_category_restaurant_name;

  /// Order food and understand the menu.
  ///
  /// In en, this message translates to:
  /// **'Order food and understand the menu.'**
  String get content_category_restaurant_description;

  /// Cafe
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get content_category_cafe_name;

  /// Take a coffee break.
  ///
  /// In en, this message translates to:
  /// **'Take a coffee break.'**
  String get content_category_cafe_description;

  /// Transport
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get content_category_transport_name;

  /// Use public transport and find an exit.
  ///
  /// In en, this message translates to:
  /// **'Use public transport and find an exit.'**
  String get content_category_transport_description;

  /// Shopping
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get content_category_shopping_name;

  /// Find shops and pay for essentials.
  ///
  /// In en, this message translates to:
  /// **'Find shops and pay for essentials.'**
  String get content_category_shopping_description;

  /// Stay
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get content_category_stay_name;

  /// Check in and ask about your room.
  ///
  /// In en, this message translates to:
  /// **'Check in and ask about your room.'**
  String get content_category_stay_description;

  /// Directions
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get content_category_directions_name;

  /// Find entrances, exits and nearby places.
  ///
  /// In en, this message translates to:
  /// **'Find entrances, exits and nearby places.'**
  String get content_category_directions_description;

  /// Sightseeing
  ///
  /// In en, this message translates to:
  /// **'Sightseeing'**
  String get content_category_sightseeing_name;

  /// Explore and ask before taking photos.
  ///
  /// In en, this message translates to:
  /// **'Explore and ask before taking photos.'**
  String get content_category_sightseeing_description;

  /// Everyday
  ///
  /// In en, this message translates to:
  /// **'Everyday'**
  String get content_category_everyday_name;

  /// Greet people and ask for help.
  ///
  /// In en, this message translates to:
  /// **'Greet people and ask for help.'**
  String get content_category_everyday_description;

  /// Ordering to go
  ///
  /// In en, this message translates to:
  /// **'Ordering to go'**
  String get content_dialogue_takeaway_title;

  /// Ordering a coffee
  ///
  /// In en, this message translates to:
  /// **'Ordering a coffee'**
  String get content_dialogue_coffee_title;

  /// Finding an exit
  ///
  /// In en, this message translates to:
  /// **'Finding an exit'**
  String get content_dialogue_transport_title;

  /// Paying in a shop
  ///
  /// In en, this message translates to:
  /// **'Paying in a shop'**
  String get content_dialogue_shopping_title;

  /// Checking in
  ///
  /// In en, this message translates to:
  /// **'Checking in'**
  String get content_dialogue_stay_title;

  /// Asking for directions
  ///
  /// In en, this message translates to:
  /// **'Asking for directions'**
  String get content_dialogue_directions_title;

  /// Asking to take a photo
  ///
  /// In en, this message translates to:
  /// **'Asking to take a photo'**
  String get content_dialogue_photo_title;

  /// A simple greeting
  ///
  /// In en, this message translates to:
  /// **'A simple greeting'**
  String get content_dialogue_greeting_title;

  /// Will you eat here?
  ///
  /// In en, this message translates to:
  /// **'Will you eat here?'**
  String get content_dialogue_takeaway_prompt_meaning;

  /// What would you like?
  ///
  /// In en, this message translates to:
  /// **'What would you like?'**
  String get content_dialogue_coffee_prompt_meaning;

  /// It is over there.
  ///
  /// In en, this message translates to:
  /// **'It is over there.'**
  String get content_dialogue_transport_reply_meaning;

  /// Would you like to pay by card?
  ///
  /// In en, this message translates to:
  /// **'Would you like to pay by card?'**
  String get content_dialogue_shopping_prompt_meaning;

  /// Do you have a reservation?
  ///
  /// In en, this message translates to:
  /// **'Do you have a reservation?'**
  String get content_dialogue_stay_prompt_meaning;

  /// It is over there.
  ///
  /// In en, this message translates to:
  /// **'It is over there.'**
  String get content_dialogue_directions_reply_meaning;

  /// Yes, that is fine.
  ///
  /// In en, this message translates to:
  /// **'Yes, that is fine.'**
  String get content_dialogue_photo_reply_meaning;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script+country codes are specified.
  switch (locale.toString()) {
    case 'zh_Hans_CN':
      return AppLocalizationsZhHansCn();
    case 'zh_Hant_HK':
      return AppLocalizationsZhHantHk();
    case 'zh_Hant_TW':
      return AppLocalizationsZhHantTw();
  }

  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'ja':
      {
        switch (locale.countryCode) {
          case 'JP':
            return AppLocalizationsJaJp();
        }
        break;
      }
    case 'ko':
      {
        switch (locale.countryCode) {
          case 'KR':
            return AppLocalizationsKoKr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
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
