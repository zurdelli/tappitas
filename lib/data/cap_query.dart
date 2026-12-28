import 'package:tappitas/data/cap_values.dart';
import 'package:tappitas/models/tapa.dart';

enum SortOrder { brewery, country, date, color, place, added }

/// Conditions of a search. All of them must be met.
class CapFilter {
  const CapFilter({
    this.text = '',
    this.country,
    this.brewery,
    this.type,
    this.color,
    this.year,
    this.place,
    this.favourites = false,
  });

  final String text;
  final String? country;
  final String? brewery;
  final String? type;
  final String? color;
  final int? year;
  final String? place;
  final bool favourites;

  /// [labels] adds words to search in, such as the translated country.
  bool matches(Tapa cap, {String Function(Tapa)? labels}) {
    if (favourites && !cap.favourite) return false;
    if (country != null && cap.countryText != country) return false;
    if (brewery != null &&
        normalize(cap.breweryText) != normalize(brewery!)) {
      return false;
    }
    if (type != null && cap.typeKey != type) return false;
    if (color != null && cap.colorKey != color) return false;
    if (year != null && cap.dateValue?.year != year) return false;
    if (place != null && cap.placeText != place) return false;
    if (text.trim().isEmpty) return true;

    final content = normalize('${cap.breweryText} ${cap.modelText} '
        '${cap.countryText} ${cap.placeText} ${cap.typeKey} '
        '${labels?.call(cap) ?? ''}');
    return normalize(text).split(RegExp(r'\s+')).every(content.contains);
  }
}

List<Tapa> sortCaps(List<Tapa> caps, SortOrder order) {
  // Caps without the value go last.
  int byText(String a, String b) {
    if (a.isEmpty != b.isEmpty) return a.isEmpty ? 1 : -1;
    return normalize(a).compareTo(normalize(b));
  }

  int byDate(DateTime? a, DateTime? b) {
    if (a == null || b == null) {
      return a == b ? 0 : (a == null ? 1 : -1);
    }
    return b.compareTo(a);
  }

  int compare(Tapa a, Tapa b) => switch (order) {
        SortOrder.brewery => 0,
        SortOrder.country => byText(a.countryText, b.countryText),
        SortOrder.date => byDate(a.dateValue, b.dateValue),
        SortOrder.color => byText(a.colorKey, b.colorKey),
        SortOrder.place => byText(a.placeText, b.placeText),
        SortOrder.added => b.id.compareTo(a.id),
      };

  return [...caps]..sort((a, b) {
      final result = compare(a, b);
      if (result != 0) return result;
      final brewery = byText(a.breweryText, b.breweryText);
      return brewery != 0 ? brewery : a.id.compareTo(b.id);
    });
}

/// Caps already in the collection from the brewery being typed.
List<Tapa> capsOfBrewery(List<Tapa> caps, String brewery, {int? exceptId}) {
  final typed = normalize(brewery);
  if (typed.length < 3) return [];
  return caps
      .where((c) =>
          c.id != exceptId && normalize(c.breweryText).startsWith(typed))
      .toList();
}

/// How many caps there are of each value, the most common first.
/// Caps without the value are not counted.
List<MapEntry<T, int>> countBy<T extends Object>(
    List<Tapa> caps, T? Function(Tapa) valueOf) {
  final counts = <T, int>{};
  for (final cap in caps) {
    final value = valueOf(cap);
    if (value == null || value == '') continue;
    counts[value] = (counts[value] ?? 0) + 1;
  }
  return counts.entries.toList()
    ..sort((a, b) {
      final result = b.value.compareTo(a.value);
      return result != 0 ? result : '${a.key}'.compareTo('${b.key}');
    });
}
