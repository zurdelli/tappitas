import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @capsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No caps} =1{1 cap} other{{count} caps}}'**
  String capsCount(int count);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @addCap.
  ///
  /// In en, this message translates to:
  /// **'Add cap'**
  String get addCap;

  /// No description provided for @newCap.
  ///
  /// In en, this message translates to:
  /// **'New cap'**
  String get newCap;

  /// No description provided for @editCap.
  ///
  /// In en, this message translates to:
  /// **'Edit cap'**
  String get editCap;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortAdded.
  ///
  /// In en, this message translates to:
  /// **'Last added'**
  String get sortAdded;

  /// No description provided for @viewGrid.
  ///
  /// In en, this message translates to:
  /// **'View as grid'**
  String get viewGrid;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'View as list'**
  String get viewList;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your collection starts here'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first cap with a photo.'**
  String get emptyBody;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'The collection could not be opened'**
  String get loadError;

  /// No description provided for @optimizing.
  ///
  /// In en, this message translates to:
  /// **'Optimising photos: {done} of {total}'**
  String optimizing(int done, int total);

  /// No description provided for @noName.
  ///
  /// In en, this message translates to:
  /// **'Unnamed'**
  String get noName;

  /// No description provided for @brewery.
  ///
  /// In en, this message translates to:
  /// **'Brewery'**
  String get brewery;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model or text'**
  String get model;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get color;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @place.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get place;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @favourite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get favourite;

  /// No description provided for @favourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favourites;

  /// No description provided for @addFavourite.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get addFavourite;

  /// No description provided for @removeFavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get removeFavourite;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @deleteCapTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this cap?'**
  String get deleteCapTitle;

  /// No description provided for @deleteCapBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteCapBody;

  /// No description provided for @photoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get photoAdd;

  /// No description provided for @photoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get photoChange;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @crop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// No description provided for @photoRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a photo to save the cap'**
  String get photoRequired;

  /// No description provided for @photoError.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be loaded'**
  String get photoError;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'The change could not be saved'**
  String get saveError;

  /// No description provided for @alreadyHave.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You already have 1 like this} other{You already have {count} like this}}'**
  String alreadyHave(int count);

  /// No description provided for @findCountry.
  ///
  /// In en, this message translates to:
  /// **'Look up the brewery on Google'**
  String get findCountry;

  /// No description provided for @breweryRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the brewery first'**
  String get breweryRequired;

  /// No description provided for @useLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useLocation;

  /// No description provided for @locationError.
  ///
  /// In en, this message translates to:
  /// **'The location could not be found'**
  String get locationError;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Brewery, model, place…'**
  String get searchHint;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No caps match your search'**
  String get noResults;

  /// No description provided for @countries.
  ///
  /// In en, this message translates to:
  /// **'Countries'**
  String get countries;

  /// No description provided for @breweries.
  ///
  /// In en, this message translates to:
  /// **'Breweries'**
  String get breweries;

  /// No description provided for @colors.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get colors;

  /// No description provided for @types.
  ///
  /// In en, this message translates to:
  /// **'Types'**
  String get types;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'Years'**
  String get years;

  /// No description provided for @places.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get places;

  /// No description provided for @caps.
  ///
  /// In en, this message translates to:
  /// **'Caps'**
  String get caps;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @statsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add caps to see your statistics'**
  String get statsEmpty;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export collection'**
  String get exportTitle;

  /// No description provided for @exportBody.
  ///
  /// In en, this message translates to:
  /// **'Save a copy wherever you choose'**
  String get exportBody;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import collection'**
  String get importTitle;

  /// No description provided for @importBody.
  ///
  /// In en, this message translates to:
  /// **'Replaces the current collection with a copy'**
  String get importBody;

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'Your current {count} caps will be replaced by those in the file.'**
  String importConfirm(int count);

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get importAction;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Collection exported'**
  String get exportDone;

  /// No description provided for @exportError.
  ///
  /// In en, this message translates to:
  /// **'The collection could not be exported'**
  String get exportError;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Collection imported'**
  String get importDone;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'The file is not a valid backup'**
  String get importError;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get dangerZone;

  /// No description provided for @deleteAll.
  ///
  /// In en, this message translates to:
  /// **'Delete the whole collection'**
  String get deleteAll;

  /// No description provided for @deleteAllBody.
  ///
  /// In en, this message translates to:
  /// **'All {count} caps will be deleted. Export a copy first if you want to keep them.'**
  String deleteAllBody(int count);

  /// No description provided for @deleteAllAgain.
  ///
  /// In en, this message translates to:
  /// **'Are you completely sure?'**
  String get deleteAllAgain;

  /// No description provided for @deleteAllDone.
  ///
  /// In en, this message translates to:
  /// **'Collection deleted'**
  String get deleteAllDone;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Tappitas helps you catalogue and browse your bottle cap collection.'**
  String get aboutBody;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your collection is stored on your device: no accounts, no ads.'**
  String get aboutPrivacy;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licenses;

  /// No description provided for @developedBy.
  ///
  /// In en, this message translates to:
  /// **'Developed by Zurdelli'**
  String get developedBy;

  /// No description provided for @linkError.
  ///
  /// In en, this message translates to:
  /// **'The link could not be opened'**
  String get linkError;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorLightBlue.
  ///
  /// In en, this message translates to:
  /// **'Light blue'**
  String get colorLightBlue;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// No description provided for @colorGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get colorGold;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorBrown;

  /// No description provided for @colorBeige.
  ///
  /// In en, this message translates to:
  /// **'Beige'**
  String get colorBeige;

  /// No description provided for @colorWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorWhite;

  /// No description provided for @colorGrey.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get colorGrey;

  /// No description provided for @colorBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorBlack;

  /// No description provided for @typeAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber (Dubbel, Tripel)'**
  String get typeAmber;

  /// No description provided for @typeRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get typeRed;

  /// No description provided for @typeAlcoholFree.
  ///
  /// In en, this message translates to:
  /// **'Alcohol free'**
  String get typeAlcoholFree;

  /// No description provided for @typeSoftDrink.
  ///
  /// In en, this message translates to:
  /// **'Soft drink'**
  String get typeSoftDrink;

  /// No description provided for @typeWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get typeWater;

  /// No description provided for @typeCider.
  ///
  /// In en, this message translates to:
  /// **'Cider'**
  String get typeCider;

  /// No description provided for @typeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get typeOther;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
