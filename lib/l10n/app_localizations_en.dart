// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String capsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count caps',
      one: '1 cap',
      zero: 'No caps',
    );
    return '$_temp0';
  }

  @override
  String get search => 'Search';

  @override
  String get statistics => 'Statistics';

  @override
  String get settings => 'Settings';

  @override
  String get addCap => 'Add cap';

  @override
  String get newCap => 'New cap';

  @override
  String get editCap => 'Edit cap';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortAdded => 'Last added';

  @override
  String get viewGrid => 'View as grid';

  @override
  String get viewList => 'View as list';

  @override
  String get emptyTitle => 'Your collection starts here';

  @override
  String get emptyBody => 'Add your first cap with a photo.';

  @override
  String get loadError => 'The collection could not be opened';

  @override
  String optimizing(int done, int total) {
    return 'Optimising photos: $done of $total';
  }

  @override
  String get noName => 'Unnamed';

  @override
  String get brewery => 'Brewery';

  @override
  String get model => 'Model or text';

  @override
  String get country => 'Country';

  @override
  String get type => 'Type';

  @override
  String get color => 'Colour';

  @override
  String get date => 'Date';

  @override
  String get place => 'Place';

  @override
  String get rating => 'Rating';

  @override
  String get favourite => 'Favourite';

  @override
  String get favourites => 'Favourites';

  @override
  String get addFavourite => 'Add to favourites';

  @override
  String get removeFavourite => 'Remove from favourites';

  @override
  String get none => 'None';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get clear => 'Clear';

  @override
  String get clearAll => 'Clear all';

  @override
  String get deleteCapTitle => 'Delete this cap?';

  @override
  String get deleteCapBody => 'This cannot be undone.';

  @override
  String get photoAdd => 'Add photo';

  @override
  String get photoChange => 'Change photo';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get crop => 'Crop';

  @override
  String get photoRequired => 'Add a photo to save the cap';

  @override
  String get photoError => 'The photo could not be loaded';

  @override
  String get saveError => 'The change could not be saved';

  @override
  String alreadyHave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You already have $count like this',
      one: 'You already have 1 like this',
    );
    return '$_temp0';
  }

  @override
  String get findCountry => 'Look up the brewery on Google';

  @override
  String get breweryRequired => 'Enter the brewery first';

  @override
  String get useLocation => 'Use my location';

  @override
  String get locationError => 'The location could not be found';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get searchHint => 'Brewery, model, place…';

  @override
  String get year => 'Year';

  @override
  String get noResults => 'No caps match your search';

  @override
  String get countries => 'Countries';

  @override
  String get breweries => 'Breweries';

  @override
  String get colors => 'Colours';

  @override
  String get types => 'Types';

  @override
  String get years => 'Years';

  @override
  String get places => 'Places';

  @override
  String get caps => 'Caps';

  @override
  String get seeAll => 'See all';

  @override
  String get statsEmpty => 'Add caps to see your statistics';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get backup => 'Backup';

  @override
  String get exportTitle => 'Export collection';

  @override
  String get exportBody => 'Save a copy wherever you choose';

  @override
  String get importTitle => 'Import collection';

  @override
  String get importBody => 'Replaces the current collection with a copy';

  @override
  String importConfirm(int count) {
    return 'Your current $count caps will be replaced by those in the file.';
  }

  @override
  String get importAction => 'Choose file';

  @override
  String get exportDone => 'Collection exported';

  @override
  String get exportError => 'The collection could not be exported';

  @override
  String get importDone => 'Collection imported';

  @override
  String get importError => 'The file is not a valid backup';

  @override
  String get dangerZone => 'Danger zone';

  @override
  String get deleteAll => 'Delete the whole collection';

  @override
  String deleteAllBody(int count) {
    return 'All $count caps will be deleted. Export a copy first if you want to keep them.';
  }

  @override
  String get deleteAllAgain => 'Are you completely sure?';

  @override
  String get deleteAllDone => 'Collection deleted';

  @override
  String get continueAction => 'Continue';

  @override
  String get about => 'About';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get aboutBody =>
      'Tappitas helps you catalogue and browse your bottle cap collection.';

  @override
  String get aboutPrivacy =>
      'Your collection is stored on your device: no accounts, no ads.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contact => 'Contact';

  @override
  String get licenses => 'Licences';

  @override
  String get developedBy => 'Developed by Zurdelli';

  @override
  String get linkError => 'The link could not be opened';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorRed => 'Red';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorLightBlue => 'Light blue';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorGold => 'Gold';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorBrown => 'Brown';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorWhite => 'White';

  @override
  String get colorGrey => 'Grey';

  @override
  String get colorBlack => 'Black';

  @override
  String get typeAmber => 'Amber (Dubbel, Tripel)';

  @override
  String get typeRed => 'Red';

  @override
  String get typeAlcoholFree => 'Alcohol free';

  @override
  String get typeSoftDrink => 'Soft drink';

  @override
  String get typeWater => 'Water';

  @override
  String get typeCider => 'Cider';

  @override
  String get typeOther => 'Other';
}
