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

/// Opens the window of a cap over the current screen. [heroTag] is the one of
/// the photo that was tapped, and [thumbnailSize] its diameter.
Future<void> showCapDetail(BuildContext context, int id, Object heroTag,
        double thumbnailSize) =>
    Navigator.push(
      context,
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: true,
        barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => CapDetail(
            id: id, heroTag: heroTag, thumbnailSize: thumbnailSize),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic);
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween(begin: .92, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );

/// Window with the data of a cap. It does not fill the screen.
class CapDetail extends StatelessWidget {
  const CapDetail({
    super.key,
    required this.id,
    required this.heroTag,
    required this.thumbnailSize,
  });

  final int id;
  final Object heroTag;
  final double thumbnailSize;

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
    // Just deleted: the window is closing.
    if (cap == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;

    return Dialog(
      backgroundColor: scheme.surfaceContainerLow,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 48),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: MediaQuery.sizeOf(context).height * .8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip:
                        MaterialLocalizations.of(context).closeButtonTooltip,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: cap.favourite
                        ? l10n.removeFavourite
                        : l10n.addFavourite,
                    icon: Icon(
                        cap.favourite ? Icons.favorite : Icons.favorite_border),
                    color: cap.favourite ? scheme.primary : null,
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
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: CapHero(
                        tag: heroTag,
                        base64Photo: cap.imagen,
                        thumbnailSize: thumbnailSize,
                        size: 230,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.nameOf(cap),
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (cap.breweryText.isNotEmpty && cap.modelText.isNotEmpty)
                      Text(
                        cap.modelText,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                    if ((cap.rating ?? 0) > 0) ...[
                      const SizedBox(height: 8),
                      Center(child: RatingStars(rating: cap.rating!)),
                    ],
                    const SizedBox(height: 12),
                    ..._rows(context, cap),
                  ],
                ),
              ),
            ),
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
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 90,
                  child: Text(label, style: TextStyle(color: muted)),
                ),
                Expanded(child: Text(text)),
              ],
            ),
          ),
    ];
  }
}
