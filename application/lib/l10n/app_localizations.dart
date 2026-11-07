import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_sa.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('bn'),
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('mr'),
    Locale('sa'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Bhakti Vani'**
  String get appName;

  /// No description provided for @appNameSub.
  ///
  /// In en, this message translates to:
  /// **'Sacred Hymns'**
  String get appNameSub;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Eternal Mantras, Stotras and Aarti Treasury'**
  String get appTagline;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabDeities.
  ///
  /// In en, this message translates to:
  /// **'Deities'**
  String get tabDeities;

  /// No description provided for @tabLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get tabLibrary;

  /// No description provided for @tabNiyam.
  ///
  /// In en, this message translates to:
  /// **'Nitya Niyam'**
  String get tabNiyam;

  /// No description provided for @tabSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get tabSearch;

  /// No description provided for @tabSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// No description provided for @startChanting.
  ///
  /// In en, this message translates to:
  /// **'Start Chanting'**
  String get startChanting;

  /// No description provided for @recite.
  ///
  /// In en, this message translates to:
  /// **'Recite'**
  String get recite;

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'45 Works Offline'**
  String get offlineReady;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Sacred Categories'**
  String get categories;

  /// No description provided for @allWorks.
  ///
  /// In en, this message translates to:
  /// **'Complete Library'**
  String get allWorks;

  /// No description provided for @masterStotras.
  ///
  /// In en, this message translates to:
  /// **'Master Stotras'**
  String get masterStotras;

  /// No description provided for @dualScript.
  ///
  /// In en, this message translates to:
  /// **'Dual Script'**
  String get dualScript;

  /// No description provided for @morningRoutine.
  ///
  /// In en, this message translates to:
  /// **'Morning Routine'**
  String get morningRoutine;

  /// No description provided for @eveningRoutine.
  ///
  /// In en, this message translates to:
  /// **'Evening Routine'**
  String get eveningRoutine;

  /// No description provided for @offlineStatus.
  ///
  /// In en, this message translates to:
  /// **'Offline Packs Status'**
  String get offlineStatus;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search: Shiv Tandav, Hanuman Chalisa, Ashtak...'**
  String get searchHint;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get noResults;

  /// No description provided for @languageSettings.
  ///
  /// In en, this message translates to:
  /// **'Language & Reading Preferences'**
  String get languageSettings;

  /// No description provided for @interfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Interface Language'**
  String get interfaceLanguage;

  /// No description provided for @scriptDisplay.
  ///
  /// In en, this message translates to:
  /// **'Sacred Reader Script Display'**
  String get scriptDisplay;

  /// No description provided for @keepAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep Screen Awake'**
  String get keepAwake;

  /// No description provided for @autoScroll.
  ///
  /// In en, this message translates to:
  /// **'Auto-Scroll Chanting'**
  String get autoScroll;

  /// No description provided for @autoSync.
  ///
  /// In en, this message translates to:
  /// **'Auto-Sync 16 Bundled Packs'**
  String get autoSync;

  /// No description provided for @poojaMode.
  ///
  /// In en, this message translates to:
  /// **'Pooja Mode'**
  String get poojaMode;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Server connection error'**
  String get serverError;

  /// No description provided for @cacheError.
  ///
  /// In en, this message translates to:
  /// **'Offline cache unavailable'**
  String get cacheError;

  /// No description provided for @notFoundError.
  ///
  /// In en, this message translates to:
  /// **'Requested item not found'**
  String get notFoundError;

  /// No description provided for @workNotFound.
  ///
  /// In en, this message translates to:
  /// **'Work not found'**
  String get workNotFound;

  /// No description provided for @deityNotFound.
  ///
  /// In en, this message translates to:
  /// **'Deity not found'**
  String get deityNotFound;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @unableToLoadWork.
  ///
  /// In en, this message translates to:
  /// **'Unable to load work'**
  String get unableToLoadWork;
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
    'bn',
    'en',
    'gu',
    'hi',
    'mr',
    'sa',
    'ta',
    'te',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
    case 'sa':
      return AppLocalizationsSa();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
