import 'package:flutter/material.dart';
import 'package:tappitas/l10n/app_localizations.dart';
import 'package:tappitas/models/tapa.dart';

/// Colours of a cap. The keys are what the database stores: do not rename them.
const Map<String, Color> capColors = {
  'Pink': Color(0xFFFF6599),
  'Red': Colors.red,
  'Purple': Colors.purple,
  'Blue': Colors.indigo,
  'LightBlue': Colors.lightBlue,
  'Green': Colors.green,
  'Yellow': Colors.yellow,
  'Gold': Colors.amber,
  'Orange': Colors.orange,
  'Brown': Colors.brown,
  'Beige': Color(0xFFE8C39E),
  'White': Colors.white,
  'Grey': Colors.grey,
  'Black': Colors.black,
};

/// Types of drink, as the database stores them: do not rename them.
const List<String> drinkTypes = [
  'Lager',
  'Ale',
  'Amber (Doubel, Tripel)',
  'Weiss',
  'IPA/APA',
  'Stout',
  'Red',
  'Alcohol Free',
  'Soft Drink',
  'Water',
  'Cider',
  'Alcopop',
  'Other',
];

String colorLabel(AppLocalizations l10n, String key) => switch (key) {
      'Pink' => l10n.colorPink,
      'Red' => l10n.colorRed,
      'Purple' => l10n.colorPurple,
      'Blue' => l10n.colorBlue,
      'LightBlue' => l10n.colorLightBlue,
      'Green' => l10n.colorGreen,
      'Yellow' => l10n.colorYellow,
      'Gold' => l10n.colorGold,
      'Orange' => l10n.colorOrange,
      'Brown' => l10n.colorBrown,
      'Beige' => l10n.colorBeige,
      'White' => l10n.colorWhite,
      'Grey' => l10n.colorGrey,
      'Black' => l10n.colorBlack,
      _ => key,
    };

String typeLabel(AppLocalizations l10n, String key) => switch (key) {
      'Amber (Doubel, Tripel)' => l10n.typeAmber,
      'Red' => l10n.typeRed,
      'Alcohol Free' => l10n.typeAlcoholFree,
      'Soft Drink' => l10n.typeSoftDrink,
      'Water' => l10n.typeWater,
      'Cider' => l10n.typeCider,
      'Other' => l10n.typeOther,
      _ => key,
    };

/// Reads a stored date. Old versions saved them as dd-MM-yyyy.
DateTime? parseCapDate(String? text) {
  if (text == null || text.isEmpty) return null;
  final old = RegExp(r'^(\d{1,2})-(\d{1,2})-(\d{4})$').firstMatch(text);
  if (old != null) {
    return DateTime(int.parse(old[3]!), int.parse(old[2]!), int.parse(old[1]!));
  }
  return DateTime.tryParse(text);
}

String countryCodeToEmoji(String code) {
  if (!RegExp(r'^[A-Z]{2}$').hasMatch(code)) return '';
  return String.fromCharCodes(code.codeUnits.map((c) => c - 0x41 + 0x1F1E6));
}

String _clean(String? value) {
  final text = (value ?? '').trim();
  return text == '?' ? '' : text;
}

/// Null-safe access to the stored values. An empty string means "not set".
extension CapValues on Tapa {
  String get breweryText => _clean(brewery);
  String get modelText => _clean(model);
  String get typeKey => _clean(type);
  String get colorKey => _clean(primColor);
  String get placeText => _clean(place);
  String get countryText => _clean(brewCountry);
  DateTime? get dateValue => parseCapDate(date);
  bool get favourite => isFavorited == 1;
}

/// Lower case and without accents, to compare what people type.
String normalize(String text) {
  const from = 'áàäâãåéèëêíìïîóòöôõøúùüûñç';
  const to = 'aaaaaaeeeeiiiioooooouuuunc';
  final buffer = StringBuffer();
  for (final char in text.trim().toLowerCase().split('')) {
    final i = from.indexOf(char);
    buffer.write(i < 0 ? char : to[i]);
  }
  return buffer.toString();
}
