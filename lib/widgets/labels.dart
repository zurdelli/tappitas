import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:tappitas/data/cap_values.dart';
import 'package:tappitas/l10n/app_localizations.dart';
import 'package:tappitas/models/tapa.dart';

extension ContextLabels on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Name of a country in the language of the app.
  String countryName(String name, String? code) {
    if (code == null || code.isEmpty) return name;
    return CountryLocalizations.of(this)?.countryName(countryCode: code) ??
        name;
  }

  /// Name of the country of a cap with its flag.
  String countryOf(Tapa cap) {
    if (cap.countryText.isEmpty) return '';
    final code = cap.brewCountryCode ?? '';
    return '${countryName(cap.countryText, code)} ${countryCodeToEmoji(code)}'
        .trim();
  }

  String nameOf(Tapa cap) => cap.breweryText.isNotEmpty
      ? cap.breweryText
      : (cap.modelText.isNotEmpty ? cap.modelText : l10n.noName);

  /// Translated words that also count when searching by text.
  String searchLabels(Tapa cap) =>
      '${countryOf(cap)} ${typeLabel(l10n, cap.typeKey)} '
      '${colorLabel(l10n, cap.colorKey)}';

  void showMessage(String text) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Asks for confirmation. Returns true only if the user accepts.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  String? body,
  required String action,
  String? cancel,
  bool destructive = false,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: body == null ? null : Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancel ?? context.l10n.cancel),
        ),
        TextButton(
          style: destructive
              ? TextButton.styleFrom(foregroundColor: scheme.error)
              : null,
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return accepted ?? false;
}
