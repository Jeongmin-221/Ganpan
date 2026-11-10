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

  /// Traversation · Korean, around you
  ///
  /// In en, this message translates to:
  /// **'Traversation · Korean, around you'**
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

  /// Use the existing local HY-C GGUF file. Translation text is processed on this device. No automatic model download.
  ///
  /// In en, this message translates to:
  /// **'Use the existing local HY-C GGUF file. Translation text is processed on this device. No automatic model download.'**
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

  /// Translate with HY-C
  ///
  /// In en, this message translates to:
  /// **'Translate with HY-C'**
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

  /// About Traversation
  ///
  /// In en, this message translates to:
  /// **'About Traversation'**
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

  /// Hy-MT2 · HY-C on-device translation
  ///
  /// In en, this message translates to:
  /// **'Hy-MT2 · HY-C on-device translation'**
  String get m565;

  /// Traversation Interpreter
  ///
  /// In en, this message translates to:
  /// **'Traversation Interpreter'**
  String get m566;

  /// On-device translation
  ///
  /// In en, this message translates to:
  /// **'On-device translation'**
  String get m567;

  /// Korean–English translation uses Hy-MT2 1.8B Q4_K_M with confirmed terminology on this device. Select your existing verified GGUF file. Microphone input uses a separate device speech provider.
  ///
  /// In en, this message translates to:
  /// **'Korean–English translation uses Hy-MT2 1.8B Q4_K_M with confirmed terminology on this device. Select your existing verified GGUF file. Microphone input uses a separate device speech provider.'**
  String get m568;

  /// Machine translation may contain mistakes. Verify important expressions, names, quantities, negation and medical information.
  ///
  /// In en, this message translates to:
  /// **'Machine translation may contain mistakes. Verify important expressions, names, quantities, negation and medical information.'**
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

  /// This draft describes the current Traversation prototype. Legal review and release-specific verification are still required. It is available offline. No operator or contact details have been invented.
  ///
  /// In en, this message translates to:
  /// **'This draft describes the current Traversation prototype. Legal review and release-specific verification are still required. It is available offline. No operator or contact details have been invented.'**
  String get privacyIntro;

  /// Learning records and settings
  ///
  /// In en, this message translates to:
  /// **'Learning records and settings'**
  String get privacyLocalTitle;

  /// Traversation stores card judgments, review dates, stage answers and results, learning events, preferences and UI language in local app storage (SharedPreferences). The current app has no account or app-managed cloud sync. Device backup, browser storage and shared-device access follow platform settings; this storage is not a secure vault.
  ///
  /// In en, this message translates to:
  /// **'Traversation stores card judgments, review dates, stage answers and results, learning events, preferences and UI language in local app storage (SharedPreferences). The current app has no account or app-managed cloud sync. Device backup, browser storage and shared-device access follow platform settings; this storage is not a secure vault.'**
  String get privacyLocal;

  /// Microphone and speech recognition
  ///
  /// In en, this message translates to:
  /// **'Microphone and speech recognition'**
  String get privacyMicTitle;

  /// The microphone is used when you start voice input. Recognition uses the device or browser speech provider, which may send audio to remote servers depending on provider settings and may require internet. Traversation displays the transcript and does not implement recording audio files. Permission can be revoked in system or browser settings. Recognition comparison checks text, not pronunciation accuracy.
  ///
  /// In en, this message translates to:
  /// **'The microphone is used when you start voice input. Recognition uses the device or browser speech provider, which may send audio to remote servers depending on provider settings and may require internet. Traversation displays the transcript and does not implement recording audio files. Permission can be revoked in system or browser settings. Recognition comparison checks text, not pronunciation accuracy.'**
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

  /// Korean–English text translation uses local HY-C (Hy-MT2 1.8B Q4_K_M). The app checks an existing GGUF file and does not download models or send translation text to a server. Microphone recognition and speech playback use separate device providers.
  ///
  /// In en, this message translates to:
  /// **'Korean–English text translation uses local HY-C (Hy-MT2 1.8B Q4_K_M). The app checks an existing GGUF file and does not download models or send translation text to a server. Microphone recognition and speech playback use separate device providers.'**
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

  /// Reset learning data clears active card records, sessions and quizzes while retaining preferences, stages, saved travel expressions and a recovery copy. Reset stages clears stage attempts/completion and keeps card records, preferences and a recovery copy. These resets are not full erasure. For all local Traversation data, including saved expressions and backups, clear the app’s storage in OS settings or this site’s browser data. Platform backups and downloaded models may need separate management.
  ///
  /// In en, this message translates to:
  /// **'Reset learning data clears active card records, sessions and quizzes while retaining preferences, stages, saved travel expressions and a recovery copy. Reset stages clears stage attempts/completion and keeps card records, preferences and a recovery copy. These resets are not full erasure. For all local Traversation data, including saved expressions and backups, clear the app’s storage in OS settings or this site’s browser data. Platform backups and downloaded models may need separate management.'**
  String get privacyDelete;

  /// External services and internet
  ///
  /// In en, this message translates to:
  /// **'External services and internet'**
  String get privacyExternalTitle;

  /// Some speech providers and external links may need internet. Emergency calls open a confirmed number in the device dialer. The on-device translator has no server connection. Platform and speech-provider policies apply to their own processing.
  ///
  /// In en, this message translates to:
  /// **'Some speech providers and external links may need internet. Emergency calls open a confirmed number in the device dialer. The on-device translator has no server connection. Platform and speech-provider policies apply to their own processing.'**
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

  /// Translation failed. Your original message is kept. Check the local model and storage, then retry.
  ///
  /// In en, this message translates to:
  /// **'Translation failed. Your original message is kept. Check the local model and storage, then retry.'**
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

  /// AI translation
  ///
  /// In en, this message translates to:
  /// **'AI translation'**
  String get cAiTranslation;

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

  /// Make Traversation feel right for your trip.
  ///
  /// In en, this message translates to:
  /// **'Make Traversation feel right for your trip.'**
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

  /// HY-C · On device
  ///
  /// In en, this message translates to:
  /// **'HY-C · On device'**
  String get hyDevice;

  /// HY-C · On-device translation
  ///
  /// In en, this message translates to:
  /// **'HY-C · On-device translation'**
  String get hyTitle;

  /// Checking the existing HY-C model…
  ///
  /// In en, this message translates to:
  /// **'Checking the existing HY-C model…'**
  String get hyChecking;

  /// Loading HY-C on this device…
  ///
  /// In en, this message translates to:
  /// **'Loading HY-C on this device…'**
  String get hyLoading;

  /// Translating on this device with HY-C…
  ///
  /// In en, this message translates to:
  /// **'Translating on this device with HY-C…'**
  String get hyTranslating;

  /// Translation unavailable — HY-C requires the ARM64 Android app.
  ///
  /// In en, this message translates to:
  /// **'Translation unavailable — HY-C requires the ARM64 Android app.'**
  String get hyUnsupported;

  /// HY-C supports Korean and English only.
  ///
  /// In en, this message translates to:
  /// **'HY-C supports Korean and English only.'**
  String get hyLanguages;

  /// HY-C model is missing. Open HY-C model settings and select your existing local GGUF file. No download starts automatically.
  ///
  /// In en, this message translates to:
  /// **'HY-C model is missing. Open HY-C model settings and select your existing local GGUF file. No download starts automatically.'**
  String get hyMissing;

  /// This model does not match the verified HY-C file. Select the existing Hy-MT2 1.8B Q4_K_M GGUF file again.
  ///
  /// In en, this message translates to:
  /// **'This model does not match the verified HY-C file. Select the existing Hy-MT2 1.8B Q4_K_M GGUF file again.'**
  String get hyInvalid;

  /// Could not load HY-C. Close other memory-heavy apps and retry. Your original message is kept.
  ///
  /// In en, this message translates to:
  /// **'Could not load HY-C. Close other memory-heavy apps and retry. Your original message is kept.'**
  String get hyLoadFailed;

  /// On-device translation timed out. Your original message is kept.
  ///
  /// In en, this message translates to:
  /// **'On-device translation timed out. Your original message is kept.'**
  String get hyTimeout;

  /// HY-C is finishing the previous operation. Please wait and retry.
  ///
  /// In en, this message translates to:
  /// **'HY-C is finishing the previous operation. Please wait and retry.'**
  String get hyBusy;

  /// Translation failed or was incomplete. Your original message is kept. Please retry.
  ///
  /// In en, this message translates to:
  /// **'Translation failed or was incomplete. Your original message is kept. Please retry.'**
  String get hyFailed;

  /// On-device translation cancelled. Your original message is kept.
  ///
  /// In en, this message translates to:
  /// **'On-device translation cancelled. Your original message is kept.'**
  String get hyCancelled;

  /// HY-C requires an ARM64 Android device.
  ///
  /// In en, this message translates to:
  /// **'HY-C requires an ARM64 Android device.'**
  String get hyRequired;

  /// Existing model found. Its SHA-256 is checked before loading.
  ///
  /// In en, this message translates to:
  /// **'Existing model found. Its SHA-256 is checked before loading.'**
  String get hyFound;

  /// Model missing. Select the existing local GGUF file to use HY-C.
  ///
  /// In en, this message translates to:
  /// **'Model missing. Select the existing local GGUF file to use HY-C.'**
  String get hySelectMissing;

  /// No model download starts here. Model Lab has separate private storage; use an existing file from local device storage.
  ///
  /// In en, this message translates to:
  /// **'No model download starts here. Model Lab has separate private storage; use an existing file from local device storage.'**
  String get hyLocalOnly;

  /// Checking or copying the existing model…
  ///
  /// In en, this message translates to:
  /// **'Checking or copying the existing model…'**
  String get hyImporting;

  /// Select existing GGUF file
  ///
  /// In en, this message translates to:
  /// **'Select existing GGUF file'**
  String get hySelect;

  /// Confirm terminology meanings (optional)
  ///
  /// In en, this message translates to:
  /// **'Confirm terminology meanings (optional)'**
  String get hyConfirm;

  /// Leave unchecked when unsure. Only matching expressions with a meaning you confirm are included. No place or situation is guessed. Review these choices when the topic changes.
  ///
  /// In en, this message translates to:
  /// **'Leave unchecked when unsure. Only matching expressions with a meaning you confirm are included. No place or situation is guessed. Review these choices when the topic changes.'**
  String get hyMeaningHelp;

  /// Machine translation may contain mistakes. Check names, quantities, negation and medical information.
  ///
  /// In en, this message translates to:
  /// **'Machine translation may contain mistakes. Check names, quantities, negation and medical information.'**
  String get hyReview;

  /// The file size or SHA-256 does not match the verified HY-C model.
  ///
  /// In en, this message translates to:
  /// **'The file size or SHA-256 does not match the verified HY-C model.'**
  String get hyHashError;

  /// Not enough storage to copy the existing model. About 1.2 GB is required.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage to copy the existing model. About 1.2 GB is required.'**
  String get hyStorageError;

  /// A local model operation is still finishing. Please wait.
  ///
  /// In en, this message translates to:
  /// **'A local model operation is still finishing. Please wait.'**
  String get hyOperationBusy;

  /// Could not import the local model. Your previous model is kept.
  ///
  /// In en, this message translates to:
  /// **'Could not import the local model. Your previous model is kept.'**
  String get hyImportError;

  /// Could not check the local model.
  ///
  /// In en, this message translates to:
  /// **'Could not check the local model.'**
  String get hyCheckError;

  /// Could not import the local model.
  ///
  /// In en, this message translates to:
  /// **'Could not import the local model.'**
  String get hyImportFailed;

  /// Close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get hyClose;

  /// Conversation
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get sPhaseConversation;

  /// Go to Words
  ///
  /// In en, this message translates to:
  /// **'Go to Words'**
  String get sGoWords;

  /// Go to Conversation
  ///
  /// In en, this message translates to:
  /// **'Go to Conversation'**
  String get sGoConversation;

  /// Key expressions
  ///
  /// In en, this message translates to:
  /// **'Key expressions'**
  String get sKeyExpressions;

  /// Situational conversations
  ///
  /// In en, this message translates to:
  /// **'Situational conversations'**
  String get sSituations;

  /// From this sign: {p0}
  ///
  /// In en, this message translates to:
  /// **'From this sign: {p0}'**
  String sFromSign(String p0);

  /// Study words
  ///
  /// In en, this message translates to:
  /// **'Study words'**
  String get sStudyWords;

  /// Saved translations
  ///
  /// In en, this message translates to:
  /// **'Saved translations'**
  String get sSavedTranslations;

  /// No saved translations yet.
  ///
  /// In en, this message translates to:
  /// **'No saved translations yet.'**
  String get sSavedEmpty;

  /// Save a translation to find it here.
  ///
  /// In en, this message translates to:
  /// **'Save a translation to find it here.'**
  String get sSaveHint;

  /// View saved translations
  ///
  /// In en, this message translates to:
  /// **'View saved translations'**
  String get sOpenSaved;

  /// Translation source unknown
  ///
  /// In en, this message translates to:
  /// **'Translation source unknown'**
  String get sUnknownSource;

  /// Translation engine: {p0}
  ///
  /// In en, this message translates to:
  /// **'Translation engine: {p0}'**
  String sEngineSource(String p0);

  /// Generated on this device
  ///
  /// In en, this message translates to:
  /// **'Generated on this device'**
  String get sDeviceSource;

  /// Server translation
  ///
  /// In en, this message translates to:
  /// **'Server translation'**
  String get sRemoteSource;

  /// Offline translation ready
  ///
  /// In en, this message translates to:
  /// **'Offline translation ready'**
  String get sOfflineReady;

  /// Prepare translation model
  ///
  /// In en, this message translates to:
  /// **'Prepare translation model'**
  String get sPrepareModel;

  /// Select an existing GGUF file before translating.
  ///
  /// In en, this message translates to:
  /// **'Select an existing GGUF file before translating.'**
  String get sModelNeeded;

  /// Checking translation model…
  ///
  /// In en, this message translates to:
  /// **'Checking translation model…'**
  String get sModelChecking;

  /// The APK does not include the model. Transfer the matching GGUF file separately.
  ///
  /// In en, this message translates to:
  /// **'The APK does not include the model. Transfer the matching GGUF file separately.'**
  String get sModelFileSeparate;

  /// Original practice illustration
  ///
  /// In en, this message translates to:
  /// **'Original practice illustration'**
  String get sOriginalArt;

  /// Practice sign. Korean text: {p0}
  ///
  /// In en, this message translates to:
  /// **'Practice sign. Korean text: {p0}'**
  String sPracticeSignAx(String p0);

  /// Pharmacist
  ///
  /// In en, this message translates to:
  /// **'Pharmacist'**
  String get sPharmacist;

  /// Swap languages
  ///
  /// In en, this message translates to:
  /// **'Swap languages'**
  String get sSwapLanguages;

  /// Play translation
  ///
  /// In en, this message translates to:
  /// **'Play translation'**
  String get sPlayTranslation;

  /// Save phrase
  ///
  /// In en, this message translates to:
  /// **'Save phrase'**
  String get sSavePhrase;

  /// Close emergency help
  ///
  /// In en, this message translates to:
  /// **'Close emergency help'**
  String get sCloseEmergency;

  /// Play phrase
  ///
  /// In en, this message translates to:
  /// **'Play phrase'**
  String get sPlayPhrase;

  /// SOS — emergency help
  ///
  /// In en, this message translates to:
  /// **'SOS — emergency help'**
  String get sSosAx;

  /// Translate text
  ///
  /// In en, this message translates to:
  /// **'Translate text'**
  String get sTranslateText;

  /// Reading complete
  ///
  /// In en, this message translates to:
  /// **'Reading complete'**
  String get sReadComplete;

  /// Finish lesson
  ///
  /// In en, this message translates to:
  /// **'Finish lesson'**
  String get sFinishReading;

  /// Save this lesson as read and return.
  ///
  /// In en, this message translates to:
  /// **'Save this lesson as read and return.'**
  String get sFinishReadingHint;

  /// Privacy on this device
  ///
  /// In en, this message translates to:
  /// **'Privacy on this device'**
  String get sPrivacyCurrent;

  /// Your study records and settings are stored on this device. Speech services may need a network connection.
  ///
  /// In en, this message translates to:
  /// **'Your study records and settings are stored on this device. Speech services may need a network connection.'**
  String get sPrivacyIntro;

  /// Delete saved phrase
  ///
  /// In en, this message translates to:
  /// **'Delete saved phrase'**
  String get qDeleteSaved;

  /// Delete this saved phrase?
  ///
  /// In en, this message translates to:
  /// **'Delete this saved phrase?'**
  String get qDeleteConfirm;

  /// Only this phrase and its learning status will be removed.
  ///
  /// In en, this message translates to:
  /// **'Only this phrase and its learning status will be removed.'**
  String get qDeleteBody;

  /// Delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get qDelete;

  /// Could not delete this phrase. Please retry.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this phrase. Please retry.'**
  String get qDeleteFailed;

  /// Cancel translation
  ///
  /// In en, this message translates to:
  /// **'Cancel translation'**
  String get qCancelTranslation;

  /// Learning collection
  ///
  /// In en, this message translates to:
  /// **'Learning collection'**
  String get cCollection;

  /// Pass a quick check to collect your first card.
  ///
  /// In en, this message translates to:
  /// **'Pass a quick check to collect your first card.'**
  String get cCollectionEmpty;

  /// Cards you understood and collected. Your saved translations stay separate.
  ///
  /// In en, this message translates to:
  /// **'Cards you understood and collected. Your saved translations stay separate.'**
  String get cCollectionDescription;

  /// Collected
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get cCollected;

  /// Collection · {p0}
  ///
  /// In en, this message translates to:
  /// **'Collection · {p0}'**
  String cCollectedCount(String p0);

  /// In progress
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get cInProgress;

  /// Not started
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get cNotStarted;

  /// No cards in this step yet.
  ///
  /// In en, this message translates to:
  /// **'No cards in this step yet.'**
  String get cNoCards;

  /// Quick check
  ///
  /// In en, this message translates to:
  /// **'Quick check'**
  String get cQuickCheck;

  /// Choose the meaning of this expression.
  ///
  /// In en, this message translates to:
  /// **'Choose the meaning of this expression.'**
  String get cMeaningQuestion;

  /// What does this sign mean?
  ///
  /// In en, this message translates to:
  /// **'What does this sign mean?'**
  String get cSignQuestion;

  /// Which situation matches this conversation?
  ///
  /// In en, this message translates to:
  /// **'Which situation matches this conversation?'**
  String get cSituationQuestion;

  /// You got it!
  ///
  /// In en, this message translates to:
  /// **'You got it!'**
  String get cCorrect;

  /// The answer is {p0}. Take another look.
  ///
  /// In en, this message translates to:
  /// **'The answer is {p0}. Take another look.'**
  String cWrong(String p0);

  /// Learn again
  ///
  /// In en, this message translates to:
  /// **'Learn again'**
  String get cStudyAgain;

  /// Could not save this answer. Tap your choice to retry.
  ///
  /// In en, this message translates to:
  /// **'Could not save this answer. Tap your choice to retry.'**
  String get cSaveFailed;

  /// Swipe to explore
  ///
  /// In en, this message translates to:
  /// **'Swipe to explore'**
  String get cSwipeHint;

  /// A check is not available for this card yet.
  ///
  /// In en, this message translates to:
  /// **'A check is not available for this card yet.'**
  String get cCheckUnavailable;

  /// Korean ↔ English · Hy-MT2 1.8B Q4_K_M
  ///
  /// In en, this message translates to:
  /// **'Korean ↔ English · Hy-MT2 1.8B Q4_K_M'**
  String get qTranslationPair;

  /// Traversation · Korean, around you
  ///
  /// In en, this message translates to:
  /// **'Traversation · Korean, around you'**
  String get uAppTitle;

  /// Learning progress {p0}%
  ///
  /// In en, this message translates to:
  /// **'Learning progress {p0}%'**
  String uProgress(String p0);

  /// {p0} / {p1} cards completed
  ///
  /// In en, this message translates to:
  /// **'{p0} / {p1} cards completed'**
  String uCompletedCount(String p0, String p1);

  /// Words in this situation
  ///
  /// In en, this message translates to:
  /// **'Words in this situation'**
  String get uRelatedWords;

  /// Useful expressions
  ///
  /// In en, this message translates to:
  /// **'Useful expressions'**
  String get uUsefulExpressions;

  /// I finished this card
  ///
  /// In en, this message translates to:
  /// **'I finished this card'**
  String get uCompleteCard;

  /// Completed · next card
  ///
  /// In en, this message translates to:
  /// **'Completed · next card'**
  String get uCompletedNext;

  /// Study completed
  ///
  /// In en, this message translates to:
  /// **'Study completed'**
  String get uCardCompleted;

  /// Could not save. Your progress is unchanged. Please retry.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Your progress is unchanged. Please retry.'**
  String get uSaveFailed;

  /// Category test
  ///
  /// In en, this message translates to:
  /// **'Category test'**
  String get uCategoryTest;

  /// Practice the test again
  ///
  /// In en, this message translates to:
  /// **'Practice the test again'**
  String get uPracticeTest;

  /// This test needs more verified answer choices.
  ///
  /// In en, this message translates to:
  /// **'This test needs more verified answer choices.'**
  String get uTestUnavailable;

  /// Question {p0} / {p1}
  ///
  /// In en, this message translates to:
  /// **'Question {p0} / {p1}'**
  String uTestPosition(String p0, String p1);

  /// Choose an expression for this situation.
  ///
  /// In en, this message translates to:
  /// **'Choose an expression for this situation.'**
  String get uSituationExpression;

  /// Test results
  ///
  /// In en, this message translates to:
  /// **'Test results'**
  String get uTestSummary;

  /// {p0} / {p1} answers confirmed
  ///
  /// In en, this message translates to:
  /// **'{p0} / {p1} answers confirmed'**
  String uConfirmed(String p0, String p1);

  /// Retry missed questions
  ///
  /// In en, this message translates to:
  /// **'Retry missed questions'**
  String get uRetryWrong;

  /// Collect category cards
  ///
  /// In en, this message translates to:
  /// **'Collect category cards'**
  String get uCollectCards;

  /// Category cards collected!
  ///
  /// In en, this message translates to:
  /// **'Category cards collected!'**
  String get uCategoryCollected;

  /// Back to categories
  ///
  /// In en, this message translates to:
  /// **'Back to categories'**
  String get uBackCategories;

  /// Continue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get uNextQuestion;

  /// You can leave and resume this test. Studied cards stay completed.
  ///
  /// In en, this message translates to:
  /// **'You can leave and resume this test. Studied cards stay completed.'**
  String get uTestSavedHint;

  /// Earlier collected cards
  ///
  /// In en, this message translates to:
  /// **'Earlier collected cards'**
  String get uEarlierCollection;

  /// Finish studying a category and pass its test to collect cards.
  ///
  /// In en, this message translates to:
  /// **'Finish studying a category and pass its test to collect cards.'**
  String get uCollectionEmpty;

  /// Previous card
  ///
  /// In en, this message translates to:
  /// **'Previous card'**
  String get uPreviousCard;

  /// Next card
  ///
  /// In en, this message translates to:
  /// **'Next card'**
  String get uNextCard;

  /// Saved from a sign
  ///
  /// In en, this message translates to:
  /// **'Saved from a sign'**
  String get sSignSource;

  /// {p0} cards left. Finish them to open the category test.
  ///
  /// In en, this message translates to:
  /// **'{p0} cards left. Finish them to open the category test.'**
  String uCardsLeft(String p0);

  /// Go to Learn
  ///
  /// In en, this message translates to:
  /// **'Go to Learn'**
  String get uCollectionStart;

  /// Back to all cards
  ///
  /// In en, this message translates to:
  /// **'Back to all cards'**
  String get uBackToCards;

  /// {p0}: {p1} of {p2} parts learned
  ///
  /// In en, this message translates to:
  /// **'{p0}: {p1} of {p2} parts learned'**
  String uCardParts(String p0, String p1, String p2);

  /// Sign
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get uStepSign;

  /// Word
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get uStepWord;

  /// Related words
  ///
  /// In en, this message translates to:
  /// **'Related words'**
  String get uStepWords;

  /// Useful sentences
  ///
  /// In en, this message translates to:
  /// **'Useful sentences'**
  String get uStepSentences;

  /// Step {p0} of {p1}
  ///
  /// In en, this message translates to:
  /// **'Step {p0} of {p1}'**
  String uStepOf(String p0, String p1);

  /// Next
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get uNextStep;

  /// Back
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get uPrevStep;

  /// Finish card
  ///
  /// In en, this message translates to:
  /// **'Finish card'**
  String get uFinishCard;

  /// Card complete!
  ///
  /// In en, this message translates to:
  /// **'Card complete!'**
  String get uCardDoneTitle;

  /// AI example
  ///
  /// In en, this message translates to:
  /// **'AI example'**
  String get uAiExample;

  /// Get offline translation ready
  ///
  /// In en, this message translates to:
  /// **'Get offline translation ready'**
  String get hyDlPrepTitle;

  /// To translate without internet, an AI model of about {p0} is needed.
  ///
  /// In en, this message translates to:
  /// **'To translate without internet, an AI model of about {p0} is needed.'**
  String hyDlPrepBody(String p0);

  /// Download size: {p0}
  ///
  /// In en, this message translates to:
  /// **'Download size: {p0}'**
  String hyDlPrepSize(String p0);

  /// Wi-Fi recommended
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi recommended'**
  String get hyDlPrepWifi;

  /// Needs about {p0} of free storage
  ///
  /// In en, this message translates to:
  /// **'Needs about {p0} of free storage'**
  String hyDlPrepStorage(String p0);

  /// Works offline after the download
  ///
  /// In en, this message translates to:
  /// **'Works offline after the download'**
  String get hyDlPrepOffline;

  /// Download
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get hyDlDownload;

  /// Later
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get hyDlLater;

  /// Preparing the download…
  ///
  /// In en, this message translates to:
  /// **'Preparing the download…'**
  String get hyDlPreparing;

  /// Downloading {p0} / {p1}
  ///
  /// In en, this message translates to:
  /// **'Downloading {p0} / {p1}'**
  String hyDlDownloading(String p0, String p1);

  /// Installing the model…
  ///
  /// In en, this message translates to:
  /// **'Installing the model…'**
  String get hyDlInstalling;

  /// Waiting for Wi-Fi. You can also continue with mobile data.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Wi-Fi. You can also continue with mobile data.'**
  String get hyDlWaitingWifi;

  /// Google Play needs your confirmation to continue.
  ///
  /// In en, this message translates to:
  /// **'Google Play needs your confirmation to continue.'**
  String get hyDlNeedsConfirm;

  /// Continue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get hyDlContinue;

  /// Cancel download
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get hyDlCancel;

  /// Download canceled.
  ///
  /// In en, this message translates to:
  /// **'Download canceled.'**
  String get hyDlCanceled;

  /// The download did not finish.
  ///
  /// In en, this message translates to:
  /// **'The download did not finish.'**
  String get hyDlFailed;

  /// Check your internet connection and try again.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get hyDlFailNetwork;

  /// Not enough storage. Free up about {p0} and try again.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage. Free up about {p0} and try again.'**
  String hyDlFailStorage(String p0);

  /// Google Play could not provide the model for this installation.
  ///
  /// In en, this message translates to:
  /// **'Google Play could not provide the model for this installation.'**
  String get hyDlFailPlay;

  /// Try again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get hyDlRetry;

  /// Offline translation needs the AI model.
  ///
  /// In en, this message translates to:
  /// **'Offline translation needs the AI model.'**
  String get hyDlNeedModelShort;

  /// Driver
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get sDriver;

  /// Officer
  ///
  /// In en, this message translates to:
  /// **'Officer'**
  String get sOfficer;

  /// Quick check
  ///
  /// In en, this message translates to:
  /// **'Quick check'**
  String get uStepQuiz;

  /// What does '{p0}' mean?
  ///
  /// In en, this message translates to:
  /// **'What does \'{p0}\' mean?'**
  String uQuizWord(String p0);

  /// Choose the right reply.
  ///
  /// In en, this message translates to:
  /// **'Choose the right reply.'**
  String get uQuizReply;

  /// Check
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get uQuizCheck;

  /// Correct!
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get uQuizCorrect;

  /// Not quite. Think again!
  ///
  /// In en, this message translates to:
  /// **'Not quite. Think again!'**
  String get uQuizWrong;

  /// Read the Korean on the sign again.
  ///
  /// In en, this message translates to:
  /// **'Read the Korean on the sign again.'**
  String get uQuizHintSign;

  /// You learned this word in step 2.
  ///
  /// In en, this message translates to:
  /// **'You learned this word in step 2.'**
  String get uQuizHintWord;

  /// Listen to what they said once more.
  ///
  /// In en, this message translates to:
  /// **'Listen to what they said once more.'**
  String get uQuizHintReply;

  /// The answer is marked. Choose it and check.
  ///
  /// In en, this message translates to:
  /// **'The answer is marked. Choose it and check.'**
  String get uQuizReveal;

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

  /// Rice
  ///
  /// In en, this message translates to:
  /// **'Rice'**
  String get content_vocab_rice_meaning;

  /// Side dish
  ///
  /// In en, this message translates to:
  /// **'Side dish'**
  String get content_vocab_side_dish_meaning;

  /// Spoon
  ///
  /// In en, this message translates to:
  /// **'Spoon'**
  String get content_vocab_spoon_meaning;

  /// Chopsticks
  ///
  /// In en, this message translates to:
  /// **'Chopsticks'**
  String get content_vocab_chopsticks_meaning;

  /// Table
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get content_vocab_table_meaning;

  /// Serving for one person
  ///
  /// In en, this message translates to:
  /// **'Serving for one person'**
  String get content_vocab_serving_meaning;

  /// Allergy
  ///
  /// In en, this message translates to:
  /// **'Allergy'**
  String get content_vocab_allergy_meaning;

  /// To be spicy
  ///
  /// In en, this message translates to:
  /// **'To be spicy'**
  String get content_vocab_spicy_meaning;

  /// Tea
  ///
  /// In en, this message translates to:
  /// **'Tea'**
  String get content_vocab_tea_meaning;

  /// Latte
  ///
  /// In en, this message translates to:
  /// **'Latte'**
  String get content_vocab_latte_meaning;

  /// Ice
  ///
  /// In en, this message translates to:
  /// **'Ice'**
  String get content_vocab_ice_meaning;

  /// To be hot
  ///
  /// In en, this message translates to:
  /// **'To be hot'**
  String get content_vocab_hot_meaning;

  /// Cup
  ///
  /// In en, this message translates to:
  /// **'Cup'**
  String get content_vocab_cup_meaning;

  /// Size
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get content_vocab_cup_size_meaning;

  /// Sugar
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get content_vocab_sugar_meaning;

  /// Milk
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get content_vocab_milk_meaning;

  /// Straw
  ///
  /// In en, this message translates to:
  /// **'Straw'**
  String get content_vocab_straw_meaning;

  /// Bus
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get content_vocab_bus_meaning;

  /// Station
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get content_vocab_station_meaning;

  /// Platform
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get content_vocab_platform_meaning;

  /// Transfer
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get content_vocab_transfer_meaning;

  /// Transport card
  ///
  /// In en, this message translates to:
  /// **'Transport card'**
  String get content_vocab_transport_card_meaning;

  /// Fare
  ///
  /// In en, this message translates to:
  /// **'Fare'**
  String get content_vocab_fare_meaning;

  /// Destination
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get content_vocab_destination_meaning;

  /// Route
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get content_vocab_route_meaning;

  /// First service
  ///
  /// In en, this message translates to:
  /// **'First service'**
  String get content_vocab_first_train_meaning;

  /// Last service
  ///
  /// In en, this message translates to:
  /// **'Last service'**
  String get content_vocab_last_train_meaning;

  /// Top-up
  ///
  /// In en, this message translates to:
  /// **'Top-up'**
  String get content_vocab_top_up_meaning;

  /// Discount
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get content_vocab_discount_meaning;

  /// Receipt
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get content_vocab_receipt_meaning;

  /// Exchange
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get content_vocab_exchange_meaning;

  /// Refund
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get content_vocab_refund_meaning;

  /// Cash
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get content_vocab_cash_meaning;

  /// Bag
  ///
  /// In en, this message translates to:
  /// **'Bag'**
  String get content_vocab_shopping_bag_meaning;

  /// Clothing size
  ///
  /// In en, this message translates to:
  /// **'Clothing size'**
  String get content_vocab_clothing_size_meaning;

  /// Medicine
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get content_vocab_medicine_meaning;

  /// Prescription
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get content_vocab_prescription_meaning;

  /// A cold
  ///
  /// In en, this message translates to:
  /// **'A cold'**
  String get content_vocab_cold_meaning;

  /// Headache
  ///
  /// In en, this message translates to:
  /// **'Headache'**
  String get content_vocab_headache_meaning;

  /// Pharmacist
  ///
  /// In en, this message translates to:
  /// **'Pharmacist'**
  String get content_vocab_pharmacist_meaning;

  /// Hotel
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get content_vocab_hotel_meaning;

  /// Front desk
  ///
  /// In en, this message translates to:
  /// **'Front desk'**
  String get content_vocab_front_desk_meaning;

  /// Check-in
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get content_vocab_check_in_meaning;

  /// Check-out
  ///
  /// In en, this message translates to:
  /// **'Check-out'**
  String get content_vocab_check_out_meaning;

  /// Floor of a building
  ///
  /// In en, this message translates to:
  /// **'Floor of a building'**
  String get content_vocab_floor_meaning;

  /// Elevator
  ///
  /// In en, this message translates to:
  /// **'Elevator'**
  String get content_vocab_elevator_meaning;

  /// Towel
  ///
  /// In en, this message translates to:
  /// **'Towel'**
  String get content_vocab_towel_meaning;

  /// Breakfast
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get content_vocab_breakfast_meaning;

  /// Wi-Fi
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get content_vocab_wifi_meaning;

  /// Heating
  ///
  /// In en, this message translates to:
  /// **'Heating'**
  String get content_vocab_heating_meaning;

  /// Air conditioning
  ///
  /// In en, this message translates to:
  /// **'Air conditioning'**
  String get content_vocab_air_conditioning_meaning;

  /// Password
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get content_vocab_password_meaning;

  /// Left
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get content_vocab_left_meaning;

  /// Right
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get content_vocab_right_meaning;

  /// Straight ahead
  ///
  /// In en, this message translates to:
  /// **'Straight ahead'**
  String get content_vocab_straight_meaning;

  /// Intersection
  ///
  /// In en, this message translates to:
  /// **'Intersection'**
  String get content_vocab_intersection_meaning;

  /// Crosswalk
  ///
  /// In en, this message translates to:
  /// **'Crosswalk'**
  String get content_vocab_crosswalk_meaning;

  /// Distance
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get content_vocab_distance_meaning;

  /// Nearby
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get content_vocab_nearby_meaning;

  /// Admission fee
  ///
  /// In en, this message translates to:
  /// **'Admission fee'**
  String get content_vocab_admission_meaning;

  /// Opening hours
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get content_vocab_opening_hours_meaning;

  /// Closed day
  ///
  /// In en, this message translates to:
  /// **'Closed day'**
  String get content_vocab_closed_day_meaning;

  /// Ticket office
  ///
  /// In en, this message translates to:
  /// **'Ticket office'**
  String get content_vocab_ticket_office_meaning;

  /// Exhibition
  ///
  /// In en, this message translates to:
  /// **'Exhibition'**
  String get content_vocab_exhibition_meaning;

  /// Guide
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get content_vocab_guide_meaning;

  /// Taking photos
  ///
  /// In en, this message translates to:
  /// **'Taking photos'**
  String get content_vocab_take_photo_meaning;

  /// Flash
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get content_vocab_flash_meaning;

  /// Viewpoint
  ///
  /// In en, this message translates to:
  /// **'Viewpoint'**
  String get content_vocab_viewpoint_meaning;

  /// Park
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get content_vocab_park_meaning;

  /// Bench
  ///
  /// In en, this message translates to:
  /// **'Bench'**
  String get content_vocab_bench_meaning;

  /// Information desk
  ///
  /// In en, this message translates to:
  /// **'Information desk'**
  String get content_vocab_information_meaning;

  /// Hospital
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get content_vocab_hospital_meaning;

  /// Police
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get content_vocab_police_meaning;

  /// Phone
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get content_vocab_phone_meaning;

  /// Address
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get content_vocab_address_meaning;

  /// Lost item
  ///
  /// In en, this message translates to:
  /// **'Lost item'**
  String get content_vocab_lost_item_meaning;

  /// Information / guidance
  ///
  /// In en, this message translates to:
  /// **'Information / guidance'**
  String get content_vocab_help_desk_meaning;

  /// Emergency exit
  ///
  /// In en, this message translates to:
  /// **'Emergency exit'**
  String get content_vocab_emergency_exit_meaning;

  /// Belongings / item
  ///
  /// In en, this message translates to:
  /// **'Belongings / item'**
  String get content_vocab_belongings_meaning;

  /// English
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get content_vocab_english_meaning;

  /// Korean
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get content_vocab_korean_meaning;

  /// Men / male
  ///
  /// In en, this message translates to:
  /// **'Men / male'**
  String get content_vocab_men_meaning;

  /// Women / female
  ///
  /// In en, this message translates to:
  /// **'Women / female'**
  String get content_vocab_women_meaning;

  /// Seat / table
  ///
  /// In en, this message translates to:
  /// **'Seat / table'**
  String get content_vocab_seat_meaning;

  /// Order
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get content_vocab_order_meaning;

  /// Tteokbokki (spicy rice cakes)
  ///
  /// In en, this message translates to:
  /// **'Tteokbokki (spicy rice cakes)'**
  String get content_vocab_tteokbokki_meaning;

  /// Business hours
  ///
  /// In en, this message translates to:
  /// **'Business hours'**
  String get content_vocab_business_hours_meaning;

  /// Break time (closed between lunch and dinner)
  ///
  /// In en, this message translates to:
  /// **'Break time (closed between lunch and dinner)'**
  String get content_vocab_break_time_meaning;

  /// Iced (cold drink)
  ///
  /// In en, this message translates to:
  /// **'Iced (cold drink)'**
  String get content_vocab_iced_meaning;

  /// Decaf
  ///
  /// In en, this message translates to:
  /// **'Decaf'**
  String get content_vocab_decaf_meaning;

  /// Buzzer (order pager)
  ///
  /// In en, this message translates to:
  /// **'Buzzer (order pager)'**
  String get content_vocab_pager_meaning;

  /// Direction
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get content_vocab_direction_meaning;

  /// (Subway) line number
  ///
  /// In en, this message translates to:
  /// **'(Subway) line number'**
  String get content_vocab_line_meaning;

  /// Bound for (direction of a line)
  ///
  /// In en, this message translates to:
  /// **'Bound for (direction of a line)'**
  String get content_vocab_bound_for_meaning;

  /// Airport
  ///
  /// In en, this message translates to:
  /// **'Airport'**
  String get content_vocab_airport_meaning;

  /// Taxi
  ///
  /// In en, this message translates to:
  /// **'Taxi'**
  String get content_vocab_taxi_meaning;

  /// Cold medicine
  ///
  /// In en, this message translates to:
  /// **'Cold medicine'**
  String get content_vocab_cold_medicine_meaning;

  /// Cough
  ///
  /// In en, this message translates to:
  /// **'Cough'**
  String get content_vocab_cough_meaning;

  /// How to take (medicine)
  ///
  /// In en, this message translates to:
  /// **'How to take (medicine)'**
  String get content_vocab_dosage_meaning;

  /// Card (for payment)
  ///
  /// In en, this message translates to:
  /// **'Card (for payment)'**
  String get content_vocab_card_meaning;

  /// Sale
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get content_vocab_sale_meaning;

  /// Passport
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get content_vocab_passport_meaning;

  /// Tax refund
  ///
  /// In en, this message translates to:
  /// **'Tax refund'**
  String get content_vocab_tax_refund_meaning;

  /// Traffic light
  ///
  /// In en, this message translates to:
  /// **'Traffic light'**
  String get content_vocab_traffic_light_meaning;

  /// Across the street (other side)
  ///
  /// In en, this message translates to:
  /// **'Across the street (other side)'**
  String get content_vocab_across_meaning;

  /// Stairs
  ///
  /// In en, this message translates to:
  /// **'Stairs'**
  String get content_vocab_stairs_meaning;

  /// Road / way
  ///
  /// In en, this message translates to:
  /// **'Road / way'**
  String get content_vocab_road_meaning;

  /// To go around (take a detour)
  ///
  /// In en, this message translates to:
  /// **'To go around (take a detour)'**
  String get content_vocab_detour_meaning;

  /// Tourist attraction
  ///
  /// In en, this message translates to:
  /// **'Tourist attraction'**
  String get content_vocab_tourist_spot_meaning;

  /// Recommendation
  ///
  /// In en, this message translates to:
  /// **'Recommendation'**
  String get content_vocab_recommend_meaning;

  /// Admission ticket
  ///
  /// In en, this message translates to:
  /// **'Admission ticket'**
  String get content_vocab_admission_ticket_meaning;

  /// Adult
  ///
  /// In en, this message translates to:
  /// **'Adult'**
  String get content_vocab_adult_meaning;

  /// Video
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get content_vocab_video_meaning;

  /// In use / occupied
  ///
  /// In en, this message translates to:
  /// **'In use / occupied'**
  String get content_vocab_in_use_meaning;

  /// Mobile phone
  ///
  /// In en, this message translates to:
  /// **'Mobile phone'**
  String get content_vocab_mobile_phone_meaning;

  /// Contact number
  ///
  /// In en, this message translates to:
  /// **'Contact number'**
  String get content_vocab_contact_meaning;

  /// Wallet
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get content_vocab_wallet_meaning;

  /// Report (to the police)
  ///
  /// In en, this message translates to:
  /// **'Report (to the police)'**
  String get content_vocab_report_meaning;

  /// Registration (at reception)
  ///
  /// In en, this message translates to:
  /// **'Registration (at reception)'**
  String get content_vocab_reception_meaning;

  /// To hurt
  ///
  /// In en, this message translates to:
  /// **'To hurt'**
  String get content_vocab_painful_meaning;

  /// Hallway
  ///
  /// In en, this message translates to:
  /// **'Hallway'**
  String get content_vocab_hallway_meaning;

  /// Fire (emergency)
  ///
  /// In en, this message translates to:
  /// **'Fire (emergency)'**
  String get content_vocab_fire_meaning;

  /// Cigarette
  ///
  /// In en, this message translates to:
  /// **'Cigarette'**
  String get content_vocab_cigarette_meaning;

  /// Smoking area
  ///
  /// In en, this message translates to:
  /// **'Smoking area'**
  String get content_vocab_smoking_area_meaning;

  /// To go up
  ///
  /// In en, this message translates to:
  /// **'To go up'**
  String get content_vocab_go_up_meaning;

  /// To go down
  ///
  /// In en, this message translates to:
  /// **'To go down'**
  String get content_vocab_go_down_meaning;

  /// Restaurant
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get content_sign_restaurant_meaning;

  /// Snack bar (bunsik shop)
  ///
  /// In en, this message translates to:
  /// **'Snack bar (bunsik shop)'**
  String get content_sign_snack_shop_meaning;

  /// Dine in
  ///
  /// In en, this message translates to:
  /// **'Dine in'**
  String get content_sign_dine_in_meaning;

  /// Order here
  ///
  /// In en, this message translates to:
  /// **'Order here'**
  String get content_sign_order_meaning;

  /// Self-service
  ///
  /// In en, this message translates to:
  /// **'Self-service'**
  String get content_sign_self_service_meaning;

  /// Cafe
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get content_sign_cafe_meaning;

  /// Order counter
  ///
  /// In en, this message translates to:
  /// **'Order counter'**
  String get content_sign_order_counter_meaning;

  /// Pick-up counter
  ///
  /// In en, this message translates to:
  /// **'Pick-up counter'**
  String get content_sign_pickup_meaning;

  /// Decaffeinated
  ///
  /// In en, this message translates to:
  /// **'Decaffeinated'**
  String get content_sign_decaf_meaning;

  /// Takeout
  ///
  /// In en, this message translates to:
  /// **'Takeout'**
  String get content_sign_takeout_meaning;

  /// Subway
  ///
  /// In en, this message translates to:
  /// **'Subway'**
  String get content_sign_subway_meaning;

  /// Bus stop
  ///
  /// In en, this message translates to:
  /// **'Bus stop'**
  String get content_sign_bus_stop_meaning;

  /// Platform
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get content_sign_platform_meaning;

  /// Transfer
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get content_sign_transfer_meaning;

  /// Ticket office
  ///
  /// In en, this message translates to:
  /// **'Ticket office'**
  String get content_sign_ticket_office_meaning;

  /// Transport card top-up
  ///
  /// In en, this message translates to:
  /// **'Transport card top-up'**
  String get content_sign_card_top_up_meaning;

  /// Taxi stand
  ///
  /// In en, this message translates to:
  /// **'Taxi stand'**
  String get content_sign_taxi_stand_meaning;

  /// Boarding area
  ///
  /// In en, this message translates to:
  /// **'Boarding area'**
  String get content_sign_boarding_meaning;

  /// Discount
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get content_sign_discount_meaning;

  /// Checkout counter
  ///
  /// In en, this message translates to:
  /// **'Checkout counter'**
  String get content_sign_cashier_meaning;

  /// Exchange
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get content_sign_exchange_meaning;

  /// Refund
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get content_sign_refund_meaning;

  /// Tax-free
  ///
  /// In en, this message translates to:
  /// **'Tax-free'**
  String get content_sign_tax_free_meaning;

  /// Card payment
  ///
  /// In en, this message translates to:
  /// **'Card payment'**
  String get content_sign_card_payment_meaning;

  /// Hotel
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get content_sign_hotel_meaning;

  /// Front desk
  ///
  /// In en, this message translates to:
  /// **'Front desk'**
  String get content_sign_front_desk_meaning;

  /// Check-in
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get content_sign_check_in_meaning;

  /// Check-out
  ///
  /// In en, this message translates to:
  /// **'Check-out'**
  String get content_sign_check_out_meaning;

  /// Guest room
  ///
  /// In en, this message translates to:
  /// **'Guest room'**
  String get content_sign_guest_room_meaning;

  /// Breakfast
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get content_sign_breakfast_meaning;

  /// Elevator
  ///
  /// In en, this message translates to:
  /// **'Elevator'**
  String get content_sign_elevator_meaning;

  /// Emergency stairs
  ///
  /// In en, this message translates to:
  /// **'Emergency stairs'**
  String get content_sign_emergency_stairs_meaning;

  /// Wi-Fi
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi'**
  String get content_sign_wifi_meaning;

  /// Non-smoking room
  ///
  /// In en, this message translates to:
  /// **'Non-smoking room'**
  String get content_sign_non_smoking_room_meaning;

  /// Entrance
  ///
  /// In en, this message translates to:
  /// **'Entrance'**
  String get content_sign_entrance_meaning;

  /// Information
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get content_sign_information_meaning;

  /// Crosswalk
  ///
  /// In en, this message translates to:
  /// **'Crosswalk'**
  String get content_sign_crosswalk_meaning;

  /// Underpass
  ///
  /// In en, this message translates to:
  /// **'Underpass'**
  String get content_sign_underpass_meaning;

  /// This way
  ///
  /// In en, this message translates to:
  /// **'This way'**
  String get content_sign_this_way_meaning;

  /// Under construction
  ///
  /// In en, this message translates to:
  /// **'Under construction'**
  String get content_sign_construction_meaning;

  /// Tourist information
  ///
  /// In en, this message translates to:
  /// **'Tourist information'**
  String get content_sign_tourist_information_meaning;

  /// Museum
  ///
  /// In en, this message translates to:
  /// **'Museum'**
  String get content_sign_museum_meaning;

  /// Admission ticket
  ///
  /// In en, this message translates to:
  /// **'Admission ticket'**
  String get content_sign_admission_ticket_meaning;

  /// Opening hours
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get content_sign_opening_hours_meaning;

  /// Closed today
  ///
  /// In en, this message translates to:
  /// **'Closed today'**
  String get content_sign_closed_meaning;

  /// Photography allowed
  ///
  /// In en, this message translates to:
  /// **'Photography allowed'**
  String get content_sign_photos_allowed_meaning;

  /// No photography
  ///
  /// In en, this message translates to:
  /// **'No photography'**
  String get content_sign_no_photos_meaning;

  /// Exhibition room
  ///
  /// In en, this message translates to:
  /// **'Exhibition room'**
  String get content_sign_exhibition_meaning;

  /// Park
  ///
  /// In en, this message translates to:
  /// **'Park'**
  String get content_sign_park_meaning;

  /// Restroom
  ///
  /// In en, this message translates to:
  /// **'Restroom'**
  String get content_sign_restroom_meaning;

  /// Men
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get content_sign_men_meaning;

  /// Women
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get content_sign_women_meaning;

  /// Occupied
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get content_sign_occupied_meaning;

  /// Lost property office
  ///
  /// In en, this message translates to:
  /// **'Lost property office'**
  String get content_sign_lost_property_meaning;

  /// Police station
  ///
  /// In en, this message translates to:
  /// **'Police station'**
  String get content_sign_police_station_meaning;

  /// Hospital
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get content_sign_hospital_meaning;

  /// Emergency exit
  ///
  /// In en, this message translates to:
  /// **'Emergency exit'**
  String get content_sign_emergency_exit_meaning;

  /// No smoking
  ///
  /// In en, this message translates to:
  /// **'No smoking'**
  String get content_sign_no_smoking_meaning;

  /// A table for two
  ///
  /// In en, this message translates to:
  /// **'A table for two'**
  String get content_dialogue_restaurant_dine_in_title;

  /// Is there a table for two?
  ///
  /// In en, this message translates to:
  /// **'Is there a table for two?'**
  String get content_dialogue_restaurant_dine_in_line_1_meaning;

  /// Yes, please sit at this table.
  ///
  /// In en, this message translates to:
  /// **'Yes, please sit at this table.'**
  String get content_dialogue_restaurant_dine_in_line_2_meaning;

  /// Two bowls of rice, please.
  ///
  /// In en, this message translates to:
  /// **'Two bowls of rice, please.'**
  String get content_dialogue_restaurant_dine_in_line_3_meaning;

  /// Checking ingredients
  ///
  /// In en, this message translates to:
  /// **'Checking ingredients'**
  String get content_dialogue_restaurant_allergy_title;

  /// I have a peanut allergy. Does this dish contain peanuts?
  ///
  /// In en, this message translates to:
  /// **'I have a peanut allergy. Does this dish contain peanuts?'**
  String get content_dialogue_restaurant_allergy_line_1_meaning;

  /// I will check with the kitchen.
  ///
  /// In en, this message translates to:
  /// **'I will check with the kitchen.'**
  String get content_dialogue_restaurant_allergy_line_2_meaning;

  /// Thank you. Could you make it not spicy?
  ///
  /// In en, this message translates to:
  /// **'Thank you. Could you make it not spicy?'**
  String get content_dialogue_restaurant_allergy_line_3_meaning;

  /// Ordering an iced latte
  ///
  /// In en, this message translates to:
  /// **'Ordering an iced latte'**
  String get content_dialogue_cafe_iced_latte_title;

  /// One iced latte, please.
  ///
  /// In en, this message translates to:
  /// **'One iced latte, please.'**
  String get content_dialogue_cafe_iced_latte_line_1_meaning;

  /// What size would you like?
  ///
  /// In en, this message translates to:
  /// **'What size would you like?'**
  String get content_dialogue_cafe_iced_latte_line_2_meaning;

  /// A small one. Just a little ice, please.
  ///
  /// In en, this message translates to:
  /// **'A small one. Just a little ice, please.'**
  String get content_dialogue_cafe_iced_latte_line_3_meaning;

  /// Milk and sugar
  ///
  /// In en, this message translates to:
  /// **'Milk and sugar'**
  String get content_dialogue_cafe_milk_title;

  /// Could I have the milk separately?
  ///
  /// In en, this message translates to:
  /// **'Could I have the milk separately?'**
  String get content_dialogue_cafe_milk_line_1_meaning;

  /// Yes. Would you also like sugar?
  ///
  /// In en, this message translates to:
  /// **'Yes. Would you also like sugar?'**
  String get content_dialogue_cafe_milk_line_2_meaning;

  /// No, thank you. To go, please.
  ///
  /// In en, this message translates to:
  /// **'No, thank you. To go, please.'**
  String get content_dialogue_cafe_milk_line_3_meaning;

  /// Topping up a transport card
  ///
  /// In en, this message translates to:
  /// **'Topping up a transport card'**
  String get content_dialogue_transport_top_up_title;

  /// I would like to top up my transport card.
  ///
  /// In en, this message translates to:
  /// **'I would like to top up my transport card.'**
  String get content_dialogue_transport_top_up_line_1_meaning;

  /// How much would you like to add?
  ///
  /// In en, this message translates to:
  /// **'How much would you like to add?'**
  String get content_dialogue_transport_top_up_line_2_meaning;

  /// Please add ten thousand won.
  ///
  /// In en, this message translates to:
  /// **'Please add ten thousand won.'**
  String get content_dialogue_transport_top_up_line_3_meaning;

  /// Finding a transfer platform
  ///
  /// In en, this message translates to:
  /// **'Finding a transfer platform'**
  String get content_dialogue_transport_transfer_title;

  /// Where should I go to transfer to Line 2?
  ///
  /// In en, this message translates to:
  /// **'Where should I go to transfer to Line 2?'**
  String get content_dialogue_transport_transfer_line_1_meaning;

  /// Please follow the transfer signs.
  ///
  /// In en, this message translates to:
  /// **'Please follow the transfer signs.'**
  String get content_dialogue_transport_transfer_line_2_meaning;

  /// Thank you. Is the platform downstairs?
  ///
  /// In en, this message translates to:
  /// **'Thank you. Is the platform downstairs?'**
  String get content_dialogue_transport_transfer_line_3_meaning;

  /// Exchanging a size
  ///
  /// In en, this message translates to:
  /// **'Exchanging a size'**
  String get content_dialogue_shopping_exchange_title;

  /// Can I exchange this for another size?
  ///
  /// In en, this message translates to:
  /// **'Can I exchange this for another size?'**
  String get content_dialogue_shopping_exchange_line_1_meaning;

  /// Could you show me the receipt?
  ///
  /// In en, this message translates to:
  /// **'Could you show me the receipt?'**
  String get content_dialogue_shopping_exchange_line_2_meaning;

  /// Yes, here it is.
  ///
  /// In en, this message translates to:
  /// **'Yes, here it is.'**
  String get content_dialogue_shopping_exchange_line_3_meaning;

  /// At a pharmacy
  ///
  /// In en, this message translates to:
  /// **'At a pharmacy'**
  String get content_dialogue_shopping_pharmacy_title;

  /// Do you have medicine for a cold?
  ///
  /// In en, this message translates to:
  /// **'Do you have medicine for a cold?'**
  String get content_dialogue_shopping_pharmacy_line_1_meaning;

  /// Do you have a prescription?
  ///
  /// In en, this message translates to:
  /// **'Do you have a prescription?'**
  String get content_dialogue_shopping_pharmacy_line_2_meaning;

  /// No, I don't. I have a cough.
  ///
  /// In en, this message translates to:
  /// **'No, I don\'t. I have a cough.'**
  String get content_dialogue_shopping_pharmacy_line_3_meaning;

  /// Then take this medicine three times a day after meals.
  ///
  /// In en, this message translates to:
  /// **'Then take this medicine three times a day after meals.'**
  String get content_dialogue_shopping_pharmacy_line_4_meaning;

  /// Checking in at the front desk
  ///
  /// In en, this message translates to:
  /// **'Checking in at the front desk'**
  String get content_dialogue_stay_check_in_title;

  /// I would like to check in. I have a reservation.
  ///
  /// In en, this message translates to:
  /// **'I would like to check in. I have a reservation.'**
  String get content_dialogue_stay_check_in_line_1_meaning;

  /// Please tell me the name on the reservation.
  ///
  /// In en, this message translates to:
  /// **'Please tell me the name on the reservation.'**
  String get content_dialogue_stay_check_in_line_2_meaning;

  /// It is Kim Minsu. What floor is the room on?
  ///
  /// In en, this message translates to:
  /// **'It is Kim Minsu. What floor is the room on?'**
  String get content_dialogue_stay_check_in_line_3_meaning;

  /// Asking for room essentials
  ///
  /// In en, this message translates to:
  /// **'Asking for room essentials'**
  String get content_dialogue_stay_wifi_towels_title;

  /// Could I have one more towel?
  ///
  /// In en, this message translates to:
  /// **'Could I have one more towel?'**
  String get content_dialogue_stay_wifi_towels_line_1_meaning;

  /// Yes, I will bring one to you.
  ///
  /// In en, this message translates to:
  /// **'Yes, I will bring one to you.'**
  String get content_dialogue_stay_wifi_towels_line_2_meaning;

  /// Thank you. Please also tell me the Wi-Fi password.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Please also tell me the Wi-Fi password.'**
  String get content_dialogue_stay_wifi_towels_line_3_meaning;

  /// Finding the crosswalk
  ///
  /// In en, this message translates to:
  /// **'Finding the crosswalk'**
  String get content_dialogue_directions_crosswalk_title;

  /// I would like to cross the road. Where is the crosswalk?
  ///
  /// In en, this message translates to:
  /// **'I would like to cross the road. Where is the crosswalk?'**
  String get content_dialogue_directions_crosswalk_line_1_meaning;

  /// Turn left at the intersection ahead.
  ///
  /// In en, this message translates to:
  /// **'Turn left at the intersection ahead.'**
  String get content_dialogue_directions_crosswalk_line_2_meaning;

  /// Over there? Thank you.
  ///
  /// In en, this message translates to:
  /// **'Over there? Thank you.'**
  String get content_dialogue_directions_crosswalk_line_3_meaning;

  /// Walking around construction
  ///
  /// In en, this message translates to:
  /// **'Walking around construction'**
  String get content_dialogue_directions_construction_title;

  /// There is construction. Can I use this path?
  ///
  /// In en, this message translates to:
  /// **'There is construction. Can I use this path?'**
  String get content_dialogue_directions_construction_line_1_meaning;

  /// Please go around using the path on the right.
  ///
  /// In en, this message translates to:
  /// **'Please go around using the path on the right.'**
  String get content_dialogue_directions_construction_line_2_meaning;

  /// Should I go straight after that?
  ///
  /// In en, this message translates to:
  /// **'Should I go straight after that?'**
  String get content_dialogue_directions_construction_line_3_meaning;

  /// Buying museum tickets
  ///
  /// In en, this message translates to:
  /// **'Buying museum tickets'**
  String get content_dialogue_sightseeing_tickets_title;

  /// Two tickets, please. How much is admission?
  ///
  /// In en, this message translates to:
  /// **'Two tickets, please. How much is admission?'**
  String get content_dialogue_sightseeing_tickets_line_1_meaning;

  /// It is ten thousand won per adult.
  ///
  /// In en, this message translates to:
  /// **'It is ten thousand won per adult.'**
  String get content_dialogue_sightseeing_tickets_line_2_meaning;

  /// Until what time are you open?
  ///
  /// In en, this message translates to:
  /// **'Until what time are you open?'**
  String get content_dialogue_sightseeing_tickets_line_3_meaning;

  /// Asking about photography
  ///
  /// In en, this message translates to:
  /// **'Asking about photography'**
  String get content_dialogue_sightseeing_photos_title;

  /// May I take photos in this exhibition room?
  ///
  /// In en, this message translates to:
  /// **'May I take photos in this exhibition room?'**
  String get content_dialogue_sightseeing_photos_line_1_meaning;

  /// Yes, but please do not use flash.
  ///
  /// In en, this message translates to:
  /// **'Yes, but please do not use flash.'**
  String get content_dialogue_sightseeing_photos_line_2_meaning;

  /// Understood. Thank you.
  ///
  /// In en, this message translates to:
  /// **'Understood. Thank you.'**
  String get content_dialogue_sightseeing_photos_line_3_meaning;

  /// A lost phone
  ///
  /// In en, this message translates to:
  /// **'A lost phone'**
  String get content_dialogue_everyday_lost_phone_title;

  /// I lost my phone. Where is the lost property office?
  ///
  /// In en, this message translates to:
  /// **'I lost my phone. Where is the lost property office?'**
  String get content_dialogue_everyday_lost_phone_line_1_meaning;

  /// Please ask at the information desk.
  ///
  /// In en, this message translates to:
  /// **'Please ask at the information desk.'**
  String get content_dialogue_everyday_lost_phone_line_2_meaning;

  /// Could you explain in English?
  ///
  /// In en, this message translates to:
  /// **'Could you explain in English?'**
  String get content_dialogue_everyday_lost_phone_line_3_meaning;

  /// Finding an available restroom
  ///
  /// In en, this message translates to:
  /// **'Finding an available restroom'**
  String get content_dialogue_everyday_restroom_title;

  /// Excuse me. May I use the restroom?
  ///
  /// In en, this message translates to:
  /// **'Excuse me. May I use the restroom?'**
  String get content_dialogue_everyday_restroom_line_1_meaning;

  /// It is occupied now. Please wait a moment.
  ///
  /// In en, this message translates to:
  /// **'It is occupied now. Please wait a moment.'**
  String get content_dialogue_everyday_restroom_line_2_meaning;

  /// All right. Thank you.
  ///
  /// In en, this message translates to:
  /// **'All right. Thank you.'**
  String get content_dialogue_everyday_restroom_line_3_meaning;

  /// Getting a table
  ///
  /// In en, this message translates to:
  /// **'Getting a table'**
  String get content_dialogue_card_restaurant_title;

  /// There are two of us. Do you have a table?
  ///
  /// In en, this message translates to:
  /// **'There are two of us. Do you have a table?'**
  String get content_dialogue_card_restaurant_line_1_meaning;

  /// Yes, please sit over here.
  ///
  /// In en, this message translates to:
  /// **'Yes, please sit over here.'**
  String get content_dialogue_card_restaurant_line_2_meaning;

  /// Could I have the menu, please?
  ///
  /// In en, this message translates to:
  /// **'Could I have the menu, please?'**
  String get content_dialogue_card_restaurant_line_3_meaning;

  /// Ordering at a snack bar
  ///
  /// In en, this message translates to:
  /// **'Ordering at a snack bar'**
  String get content_dialogue_card_snack_shop_title;

  /// One roll of gimbap and one serving of tteokbokki, please.
  ///
  /// In en, this message translates to:
  /// **'One roll of gimbap and one serving of tteokbokki, please.'**
  String get content_dialogue_card_snack_shop_line_1_meaning;

  /// Will you eat here?
  ///
  /// In en, this message translates to:
  /// **'Will you eat here?'**
  String get content_dialogue_card_snack_shop_line_2_meaning;

  /// No, to go, please.
  ///
  /// In en, this message translates to:
  /// **'No, to go, please.'**
  String get content_dialogue_card_snack_shop_line_3_meaning;

  /// Self-service water and side dishes
  ///
  /// In en, this message translates to:
  /// **'Self-service water and side dishes'**
  String get content_dialogue_card_self_service_title;

  /// Where is the water?
  ///
  /// In en, this message translates to:
  /// **'Where is the water?'**
  String get content_dialogue_card_self_service_line_1_meaning;

  /// Water is self-service. It's over there.
  ///
  /// In en, this message translates to:
  /// **'Water is self-service. It\'s over there.'**
  String get content_dialogue_card_self_service_line_2_meaning;

  /// Can I take more side dishes too?
  ///
  /// In en, this message translates to:
  /// **'Can I take more side dishes too?'**
  String get content_dialogue_card_self_service_line_3_meaning;

  /// Yes, take as much as you'll eat.
  ///
  /// In en, this message translates to:
  /// **'Yes, take as much as you\'ll eat.'**
  String get content_dialogue_card_self_service_line_4_meaning;

  /// Asking if it's open
  ///
  /// In en, this message translates to:
  /// **'Asking if it\'s open'**
  String get content_dialogue_card_open_title;

  /// Are you open now?
  ///
  /// In en, this message translates to:
  /// **'Are you open now?'**
  String get content_dialogue_card_open_line_1_meaning;

  /// Yes, come on in.
  ///
  /// In en, this message translates to:
  /// **'Yes, come on in.'**
  String get content_dialogue_card_open_line_2_meaning;

  /// What are your business hours?
  ///
  /// In en, this message translates to:
  /// **'What are your business hours?'**
  String get content_dialogue_card_open_line_3_meaning;

  /// We're open until 10 p.m. Break time is from 3 to 5.
  ///
  /// In en, this message translates to:
  /// **'We\'re open until 10 p.m. Break time is from 3 to 5.'**
  String get content_dialogue_card_open_line_4_meaning;

  /// Ordering a decaf to go
  ///
  /// In en, this message translates to:
  /// **'Ordering a decaf to go'**
  String get content_dialogue_card_cafe_title;

  /// One iced decaf americano, please.
  ///
  /// In en, this message translates to:
  /// **'One iced decaf americano, please.'**
  String get content_dialogue_card_cafe_line_1_meaning;

  /// Will you have it here?
  ///
  /// In en, this message translates to:
  /// **'Will you have it here?'**
  String get content_dialogue_card_cafe_line_2_meaning;

  /// No, to go. And the receipt too, please.
  ///
  /// In en, this message translates to:
  /// **'No, to go. And the receipt too, please.'**
  String get content_dialogue_card_cafe_line_3_meaning;

  /// Picking up a drink
  ///
  /// In en, this message translates to:
  /// **'Picking up a drink'**
  String get content_dialogue_card_pickup_title;

  /// Your drink is ready.
  ///
  /// In en, this message translates to:
  /// **'Your drink is ready.'**
  String get content_dialogue_card_pickup_line_1_meaning;

  /// Thank you. Where are the straws?
  ///
  /// In en, this message translates to:
  /// **'Thank you. Where are the straws?'**
  String get content_dialogue_card_pickup_line_2_meaning;

  /// They're on the shelf to the left.
  ///
  /// In en, this message translates to:
  /// **'They\'re on the shelf to the left.'**
  String get content_dialogue_card_pickup_line_3_meaning;

  /// Finding exit 2
  ///
  /// In en, this message translates to:
  /// **'Finding exit 2'**
  String get content_dialogue_card_exit_title;

  /// Where is exit 2 of City Hall Station?
  ///
  /// In en, this message translates to:
  /// **'Where is exit 2 of City Hall Station?'**
  String get content_dialogue_card_exit_line_1_meaning;

  /// Go straight in this direction.
  ///
  /// In en, this message translates to:
  /// **'Go straight in this direction.'**
  String get content_dialogue_card_exit_line_2_meaning;

  /// Thank you.
  ///
  /// In en, this message translates to:
  /// **'Thank you.'**
  String get content_dialogue_card_exit_line_3_meaning;

  /// Which subway line?
  ///
  /// In en, this message translates to:
  /// **'Which subway line?'**
  String get content_dialogue_card_subway_title;

  /// Which line do I take to get to Seoul Station?
  ///
  /// In en, this message translates to:
  /// **'Which line do I take to get to Seoul Station?'**
  String get content_dialogue_card_subway_line_1_meaning;

  /// Take Line 4.
  ///
  /// In en, this message translates to:
  /// **'Take Line 4.'**
  String get content_dialogue_card_subway_line_2_meaning;

  /// Where is the route map?
  ///
  /// In en, this message translates to:
  /// **'Where is the route map?'**
  String get content_dialogue_card_subway_line_3_meaning;

  /// It's next to the ticket gates.
  ///
  /// In en, this message translates to:
  /// **'It\'s next to the ticket gates.'**
  String get content_dialogue_card_subway_line_4_meaning;

  /// Finding the boarding area
  ///
  /// In en, this message translates to:
  /// **'Finding the boarding area'**
  String get content_dialogue_card_boarding_title;

  /// Where do I board for Gangnam?
  ///
  /// In en, this message translates to:
  /// **'Where do I board for Gangnam?'**
  String get content_dialogue_card_boarding_line_1_meaning;

  /// Go down the stairs; it's on the right.
  ///
  /// In en, this message translates to:
  /// **'Go down the stairs; it\'s on the right.'**
  String get content_dialogue_card_boarding_line_2_meaning;

  /// What time is the last train?
  ///
  /// In en, this message translates to:
  /// **'What time is the last train?'**
  String get content_dialogue_card_boarding_line_3_meaning;

  /// Around midnight.
  ///
  /// In en, this message translates to:
  /// **'Around midnight.'**
  String get content_dialogue_card_boarding_line_4_meaning;

  /// Taking the airport bus
  ///
  /// In en, this message translates to:
  /// **'Taking the airport bus'**
  String get content_dialogue_card_bus_stop_title;

  /// I want to go to the airport. Do I take the airport bus here?
  ///
  /// In en, this message translates to:
  /// **'I want to go to the airport. Do I take the airport bus here?'**
  String get content_dialogue_card_bus_stop_line_1_meaning;

  /// Yes, take bus number 6001.
  ///
  /// In en, this message translates to:
  /// **'Yes, take bus number 6001.'**
  String get content_dialogue_card_bus_stop_line_2_meaning;

  /// Thank you.
  ///
  /// In en, this message translates to:
  /// **'Thank you.'**
  String get content_dialogue_card_bus_stop_line_3_meaning;

  /// Taking a taxi
  ///
  /// In en, this message translates to:
  /// **'Taking a taxi'**
  String get content_dialogue_card_taxi_stand_title;

  /// To Myeongdong, please.
  ///
  /// In en, this message translates to:
  /// **'To Myeongdong, please.'**
  String get content_dialogue_card_taxi_stand_line_1_meaning;

  /// Sure. Please fasten your seat belt.
  ///
  /// In en, this message translates to:
  /// **'Sure. Please fasten your seat belt.'**
  String get content_dialogue_card_taxi_stand_line_2_meaning;

  /// Can I pay the fare by card?
  ///
  /// In en, this message translates to:
  /// **'Can I pay the fare by card?'**
  String get content_dialogue_card_taxi_stand_line_3_meaning;

  /// Yes, you can.
  ///
  /// In en, this message translates to:
  /// **'Yes, you can.'**
  String get content_dialogue_card_taxi_stand_line_4_meaning;

  /// Paying at a convenience store
  ///
  /// In en, this message translates to:
  /// **'Paying at a convenience store'**
  String get content_dialogue_card_store_title;

  /// Do you need a bag?
  ///
  /// In en, this message translates to:
  /// **'Do you need a bag?'**
  String get content_dialogue_card_store_line_1_meaning;

  /// Yes, one please.
  ///
  /// In en, this message translates to:
  /// **'Yes, one please.'**
  String get content_dialogue_card_store_line_2_meaning;

  /// Would you like the receipt?
  ///
  /// In en, this message translates to:
  /// **'Would you like the receipt?'**
  String get content_dialogue_card_store_line_3_meaning;

  /// No, that's fine.
  ///
  /// In en, this message translates to:
  /// **'No, that\'s fine.'**
  String get content_dialogue_card_store_line_4_meaning;

  /// Asking about a sale
  ///
  /// In en, this message translates to:
  /// **'Asking about a sale'**
  String get content_dialogue_card_discount_title;

  /// Is this discounted too?
  ///
  /// In en, this message translates to:
  /// **'Is this discounted too?'**
  String get content_dialogue_card_discount_line_1_meaning;

  /// Yes, it's on sale, so it's 30% off.
  ///
  /// In en, this message translates to:
  /// **'Yes, it\'s on sale, so it\'s 30% off.'**
  String get content_dialogue_card_discount_line_2_meaning;

  /// Do you have it in another size?
  ///
  /// In en, this message translates to:
  /// **'Do you have it in another size?'**
  String get content_dialogue_card_discount_line_3_meaning;

  /// Yes, just a moment, please.
  ///
  /// In en, this message translates to:
  /// **'Yes, just a moment, please.'**
  String get content_dialogue_card_discount_line_4_meaning;

  /// Shopping tax-free
  ///
  /// In en, this message translates to:
  /// **'Shopping tax-free'**
  String get content_dialogue_card_tax_free_title;

  /// Can I buy tax-free here?
  ///
  /// In en, this message translates to:
  /// **'Can I buy tax-free here?'**
  String get content_dialogue_card_tax_free_line_1_meaning;

  /// Yes. Do you have your passport?
  ///
  /// In en, this message translates to:
  /// **'Yes. Do you have your passport?'**
  String get content_dialogue_card_tax_free_line_2_meaning;

  /// Yes, here it is.
  ///
  /// In en, this message translates to:
  /// **'Yes, here it is.'**
  String get content_dialogue_card_tax_free_line_3_meaning;

  /// You can get the tax refund at the airport.
  ///
  /// In en, this message translates to:
  /// **'You can get the tax refund at the airport.'**
  String get content_dialogue_card_tax_free_line_4_meaning;

  /// Checking in at a hotel
  ///
  /// In en, this message translates to:
  /// **'Checking in at a hotel'**
  String get content_dialogue_card_hotel_title;

  /// Hello. I'd like to check in. I have a reservation.
  ///
  /// In en, this message translates to:
  /// **'Hello. I\'d like to check in. I have a reservation.'**
  String get content_dialogue_card_hotel_line_1_meaning;

  /// May I see your passport?
  ///
  /// In en, this message translates to:
  /// **'May I see your passport?'**
  String get content_dialogue_card_hotel_line_2_meaning;

  /// Sure, here. What time does breakfast start?
  ///
  /// In en, this message translates to:
  /// **'Sure, here. What time does breakfast start?'**
  String get content_dialogue_card_hotel_line_3_meaning;

  /// From 7 a.m. Check-out is at 11.
  ///
  /// In en, this message translates to:
  /// **'From 7 a.m. Check-out is at 11.'**
  String get content_dialogue_card_hotel_line_4_meaning;

  /// Taking the elevator
  ///
  /// In en, this message translates to:
  /// **'Taking the elevator'**
  String get content_dialogue_card_elevator_title;

  /// Excuse me. Where is the elevator?
  ///
  /// In en, this message translates to:
  /// **'Excuse me. Where is the elevator?'**
  String get content_dialogue_card_elevator_line_1_meaning;

  /// It's at the end of that hallway.
  ///
  /// In en, this message translates to:
  /// **'It\'s at the end of that hallway.'**
  String get content_dialogue_card_elevator_line_2_meaning;

  /// My room is on the 7th floor. Do I take this up?
  ///
  /// In en, this message translates to:
  /// **'My room is on the 7th floor. Do I take this up?'**
  String get content_dialogue_card_elevator_line_3_meaning;

  /// Yes, that's right. When you go down to the lobby, press 1.
  ///
  /// In en, this message translates to:
  /// **'Yes, that\'s right. When you go down to the lobby, press 1.'**
  String get content_dialogue_card_elevator_line_4_meaning;

  /// Finding an entrance
  ///
  /// In en, this message translates to:
  /// **'Finding an entrance'**
  String get content_dialogue_card_entrance_title;

  /// Excuse me, where is the museum entrance?
  ///
  /// In en, this message translates to:
  /// **'Excuse me, where is the museum entrance?'**
  String get content_dialogue_card_entrance_line_1_meaning;

  /// Go straight along this road and it's on your right.
  ///
  /// In en, this message translates to:
  /// **'Go straight along this road and it\'s on your right.'**
  String get content_dialogue_card_entrance_line_2_meaning;

  /// Is it nearby?
  ///
  /// In en, this message translates to:
  /// **'Is it nearby?'**
  String get content_dialogue_card_entrance_line_3_meaning;

  /// Yes, it's a five-minute walk.
  ///
  /// In en, this message translates to:
  /// **'Yes, it\'s a five-minute walk.'**
  String get content_dialogue_card_entrance_line_4_meaning;

  /// Crossing by underpass
  ///
  /// In en, this message translates to:
  /// **'Crossing by underpass'**
  String get content_dialogue_card_underpass_title;

  /// How do I get to the other side of the street?
  ///
  /// In en, this message translates to:
  /// **'How do I get to the other side of the street?'**
  String get content_dialogue_card_underpass_line_1_meaning;

  /// Go down into that underpass over there.
  ///
  /// In en, this message translates to:
  /// **'Go down into that underpass over there.'**
  String get content_dialogue_card_underpass_line_2_meaning;

  /// Are there only stairs?
  ///
  /// In en, this message translates to:
  /// **'Are there only stairs?'**
  String get content_dialogue_card_underpass_line_3_meaning;

  /// No, there's an elevator next to it too.
  ///
  /// In en, this message translates to:
  /// **'No, there\'s an elevator next to it too.'**
  String get content_dialogue_card_underpass_line_4_meaning;

  /// Asking the way to an address
  ///
  /// In en, this message translates to:
  /// **'Asking the way to an address'**
  String get content_dialogue_card_information_title;

  /// Excuse me, how do I get to this address?
  ///
  /// In en, this message translates to:
  /// **'Excuse me, how do I get to this address?'**
  String get content_dialogue_card_information_line_1_meaning;

  /// It's about a 10-minute walk from here. I'll mark it on a map for you.
  ///
  /// In en, this message translates to:
  /// **'It\'s about a 10-minute walk from here. I\'ll mark it on a map for you.'**
  String get content_dialogue_card_information_line_2_meaning;

  /// Do you have an English map too?
  ///
  /// In en, this message translates to:
  /// **'Do you have an English map too?'**
  String get content_dialogue_card_information_line_3_meaning;

  /// Yes, here you are.
  ///
  /// In en, this message translates to:
  /// **'Yes, here you are.'**
  String get content_dialogue_card_information_line_4_meaning;

  /// Asking for a recommendation
  ///
  /// In en, this message translates to:
  /// **'Asking for a recommendation'**
  String get content_dialogue_card_tourist_information_title;

  /// Could you recommend a sight worth visiting near here?
  ///
  /// In en, this message translates to:
  /// **'Could you recommend a sight worth visiting near here?'**
  String get content_dialogue_card_tourist_information_line_1_meaning;

  /// Gyeongbokgung Palace is close. It's a 10-minute walk.
  ///
  /// In en, this message translates to:
  /// **'Gyeongbokgung Palace is close. It\'s a 10-minute walk.'**
  String get content_dialogue_card_tourist_information_line_2_meaning;

  /// Sorry, could you speak slowly, please?
  ///
  /// In en, this message translates to:
  /// **'Sorry, could you speak slowly, please?'**
  String get content_dialogue_card_tourist_information_line_3_meaning;

  /// Gyeongbokgung. Ten minutes on foot.
  ///
  /// In en, this message translates to:
  /// **'Gyeongbokgung. Ten minutes on foot.'**
  String get content_dialogue_card_tourist_information_line_4_meaning;

  /// Buying admission tickets
  ///
  /// In en, this message translates to:
  /// **'Buying admission tickets'**
  String get content_dialogue_card_ticket_office_title;

  /// Two admission tickets, please.
  ///
  /// In en, this message translates to:
  /// **'Two admission tickets, please.'**
  String get content_dialogue_card_ticket_office_line_1_meaning;

  /// Two adults?
  ///
  /// In en, this message translates to:
  /// **'Two adults?'**
  String get content_dialogue_card_ticket_office_line_2_meaning;

  /// Yes. How much is admission?
  ///
  /// In en, this message translates to:
  /// **'Yes. How much is admission?'**
  String get content_dialogue_card_ticket_office_line_3_meaning;

  /// It's 3,000 won per person.
  ///
  /// In en, this message translates to:
  /// **'It\'s 3,000 won per person.'**
  String get content_dialogue_card_ticket_office_line_4_meaning;

  /// Museum hours
  ///
  /// In en, this message translates to:
  /// **'Museum hours'**
  String get content_dialogue_card_museum_title;

  /// Until what time is the museum open?
  ///
  /// In en, this message translates to:
  /// **'Until what time is the museum open?'**
  String get content_dialogue_card_museum_line_1_meaning;

  /// Until 6 p.m. It's closed on Mondays.
  ///
  /// In en, this message translates to:
  /// **'Until 6 p.m. It\'s closed on Mondays.'**
  String get content_dialogue_card_museum_line_2_meaning;

  /// Is there a special exhibition now?
  ///
  /// In en, this message translates to:
  /// **'Is there a special exhibition now?'**
  String get content_dialogue_card_museum_line_3_meaning;

  /// Yes, it's on the 2nd floor.
  ///
  /// In en, this message translates to:
  /// **'Yes, it\'s on the 2nd floor.'**
  String get content_dialogue_card_museum_line_4_meaning;

  /// Where photos are not allowed
  ///
  /// In en, this message translates to:
  /// **'Where photos are not allowed'**
  String get content_dialogue_card_no_photos_title;

  /// May I take photos here?
  ///
  /// In en, this message translates to:
  /// **'May I take photos here?'**
  String get content_dialogue_card_no_photos_line_1_meaning;

  /// I'm sorry, but photography isn't allowed here.
  ///
  /// In en, this message translates to:
  /// **'I\'m sorry, but photography isn\'t allowed here.'**
  String get content_dialogue_card_no_photos_line_2_meaning;

  /// Not video either?
  ///
  /// In en, this message translates to:
  /// **'Not video either?'**
  String get content_dialogue_card_no_photos_line_3_meaning;

  /// That's right, no video either.
  ///
  /// In en, this message translates to:
  /// **'That\'s right, no video either.'**
  String get content_dialogue_card_no_photos_line_4_meaning;

  /// Reporting a lost phone
  ///
  /// In en, this message translates to:
  /// **'Reporting a lost phone'**
  String get content_dialogue_card_lost_property_title;

  /// I lost my mobile phone.
  ///
  /// In en, this message translates to:
  /// **'I lost my mobile phone.'**
  String get content_dialogue_card_lost_property_line_1_meaning;

  /// Where did you lose it?
  ///
  /// In en, this message translates to:
  /// **'Where did you lose it?'**
  String get content_dialogue_card_lost_property_line_2_meaning;

  /// On a Line 2 subway train.
  ///
  /// In en, this message translates to:
  /// **'On a Line 2 subway train.'**
  String get content_dialogue_card_lost_property_line_3_meaning;

  /// Please write your contact number here.
  ///
  /// In en, this message translates to:
  /// **'Please write your contact number here.'**
  String get content_dialogue_card_lost_property_line_4_meaning;

  /// Lost wallet at the police station
  ///
  /// In en, this message translates to:
  /// **'Lost wallet at the police station'**
  String get content_dialogue_card_police_station_title;

  /// Please help me. I lost my wallet.
  ///
  /// In en, this message translates to:
  /// **'Please help me. I lost my wallet.'**
  String get content_dialogue_card_police_station_line_1_meaning;

  /// When and where did you lose it?
  ///
  /// In en, this message translates to:
  /// **'When and where did you lose it?'**
  String get content_dialogue_card_police_station_line_2_meaning;

  /// On a bus, about an hour ago.
  ///
  /// In en, this message translates to:
  /// **'On a bus, about an hour ago.'**
  String get content_dialogue_card_police_station_line_3_meaning;

  /// Please fill out this lost-item report.
  ///
  /// In en, this message translates to:
  /// **'Please fill out this lost-item report.'**
  String get content_dialogue_card_police_station_line_4_meaning;

  /// Seeing a doctor
  ///
  /// In en, this message translates to:
  /// **'Seeing a doctor'**
  String get content_dialogue_card_hospital_title;

  /// My stomach hurts a lot. Can I see a doctor?
  ///
  /// In en, this message translates to:
  /// **'My stomach hurts a lot. Can I see a doctor?'**
  String get content_dialogue_card_hospital_line_1_meaning;

  /// Yes, please register first. Do you have your passport?
  ///
  /// In en, this message translates to:
  /// **'Yes, please register first. Do you have your passport?'**
  String get content_dialogue_card_hospital_line_2_meaning;

  /// Yes, here it is.
  ///
  /// In en, this message translates to:
  /// **'Yes, here it is.'**
  String get content_dialogue_card_hospital_line_3_meaning;

  /// Finding the emergency exit
  ///
  /// In en, this message translates to:
  /// **'Finding the emergency exit'**
  String get content_dialogue_card_emergency_exit_title;

  /// Where is the emergency exit?
  ///
  /// In en, this message translates to:
  /// **'Where is the emergency exit?'**
  String get content_dialogue_card_emergency_exit_line_1_meaning;

  /// It's at the end of the hallway.
  ///
  /// In en, this message translates to:
  /// **'It\'s at the end of the hallway.'**
  String get content_dialogue_card_emergency_exit_line_2_meaning;

  /// If there's a fire, can I use the elevator?
  ///
  /// In en, this message translates to:
  /// **'If there\'s a fire, can I use the elevator?'**
  String get content_dialogue_card_emergency_exit_line_3_meaning;

  /// No, be sure to use the stairs.
  ///
  /// In en, this message translates to:
  /// **'No, be sure to use the stairs.'**
  String get content_dialogue_card_emergency_exit_line_4_meaning;

  /// Finding a smoking area
  ///
  /// In en, this message translates to:
  /// **'Finding a smoking area'**
  String get content_dialogue_card_no_smoking_title;

  /// Can I smoke here?
  ///
  /// In en, this message translates to:
  /// **'Can I smoke here?'**
  String get content_dialogue_card_no_smoking_line_1_meaning;

  /// No, this is a no-smoking area.
  ///
  /// In en, this message translates to:
  /// **'No, this is a no-smoking area.'**
  String get content_dialogue_card_no_smoking_line_2_meaning;

  /// Where is the smoking area?
  ///
  /// In en, this message translates to:
  /// **'Where is the smoking area?'**
  String get content_dialogue_card_no_smoking_line_3_meaning;

  /// It's behind the building.
  ///
  /// In en, this message translates to:
  /// **'It\'s behind the building.'**
  String get content_dialogue_card_no_smoking_line_4_meaning;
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
