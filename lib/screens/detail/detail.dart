import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:tappitas/data/cap_values.dart';
import 'package:tappitas/models/tapa.dart';
import 'package:tappitas/provider/collection_provider.dart';
import 'package:tappitas/screens/form/form.dart';
import 'package:tappitas/widgets/cap_photo.dart';
import 'package:tappitas/widgets/labels.dart';
import 'package:tappitas/widgets/rating_stars.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.id});

  final int id;

  Future<void> _delete(BuildContext context) async {
    final l10n = context.l10n;
    final accepted = await confirm(context,
        title: l10n.deleteCapTitle,
        body: l10n.deleteCapBody,
        action: l10n.delete,
        destructive: true);
    if (!accepted || !context.mounted) return;
    try {
      await context.read<CollectionProvider>().delete(id);
      if (context.mounted) Navigator.pop(context);
    } catch (_) {
      if (context.mounted) context.showMessage(l10n.saveError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cap = context.watch<CollectionProvider>().byId(id);
    // Just deleted: the screen is closing.
    if (cap == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: cap.favourite ? l10n.removeFavourite : l10n.addFavourite,
            icon: Icon(cap.favourite ? Icons.favorite : Icons.favorite_border),
            color: cap.favourite ? Theme.of(context).colorScheme.primary : null,
            onPressed: () =>
                context.read<CollectionProvider>().toggleFavourite(id),
          ),
          IconButton(
            tooltip: l10n.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CapFormScreen(cap: cap)),
            ),
          ),
          IconButton(
            tooltip: l10n.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: CapPhoto(cap.imagen),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              context.nameOf(cap),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (cap.breweryText.isNotEmpty && cap.modelText.isNotEmpty)
              Text(
                cap.modelText,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            if ((cap.rating ?? 0) > 0) ...[
              const SizedBox(height: 8),
              Center(child: RatingStars(rating: cap.rating!)),
            ],
            const SizedBox(height: 24),
            ..._rows(context, cap),
          ],
        ),
      ),
    );
  }

  List<Widget> _rows(BuildContext context, Tapa cap) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final locale = Localizations.localeOf(context).toString();
    final date = cap.dateValue;
    final values = {
      l10n.country: context.countryOf(cap),
      l10n.type: typeLabel(l10n, cap.typeKey),
      l10n.color: colorLabel(l10n, cap.colorKey),
      l10n.date: date == null ? '' : DateFormat.yMMMd(locale).format(date),
      l10n.place: cap.placeText,
    };
    return [
      for (final MapEntry(key: label, value: text) in values.entries)
        if (text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Text(label, style: TextStyle(color: muted)),
                ),
                Expanded(child: Text(text)),
              ],
            ),
          ),
    ];
  }
}
