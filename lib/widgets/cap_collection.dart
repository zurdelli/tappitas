import 'package:flutter/material.dart';
import 'package:tappitas/data/cap_values.dart';
import 'package:tappitas/models/tapa.dart';
import 'package:tappitas/screens/detail/detail.dart';
import 'package:tappitas/widgets/cap_photo.dart';
import 'package:tappitas/widgets/labels.dart';

/// Sliver with the given caps, as a grid or as a list.
class CapCollection extends StatelessWidget {
  const CapCollection(
      {super.key,
      required this.caps,
      required this.name,
      this.asList = false});

  /// Tells apart the photos of two screens, so that they do not fly between
  /// them.
  final String name;

  final List<Tapa> caps;
  final bool asList;

  Object _tag(Tapa cap) => (name, cap.id);

  void _open(BuildContext context, Tapa cap, double photoSize) {
    // Otherwise the keyboard of the search would come back when closing.
    FocusManager.instance.primaryFocus?.unfocus();
    showCapDetail(context, cap.id, _tag(cap), photoSize);
  }

  @override
  Widget build(BuildContext context) {
    // Room for the floating button and the system bar.
    final bottom = 96 + MediaQuery.paddingOf(context).bottom;

    if (asList) {
      return SliverPadding(
        padding: EdgeInsets.only(bottom: bottom),
        sliver: SliverList.builder(
          itemCount: caps.length,
          itemBuilder: (context, i) => _row(context, caps[i]),
        ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final columns = (constraints.crossAxisExtent / 105).floor().clamp(2, 8);
          final width =
              (constraints.crossAxisExtent - 16 * (columns - 1)) / columns;
          final text = MediaQuery.textScalerOf(context).scale(20) + 14;
          return SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 16,
              mainAxisSpacing: 12,
              mainAxisExtent: width + text,
            ),
            itemCount: caps.length,
            itemBuilder: (context, i) => _tile(context, caps[i], width),
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, Tapa cap, double width) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        key: ValueKey(cap.id),
        borderRadius: BorderRadius.circular(16),
        onTap: () => _open(context, cap, width),
        child: Column(
          children: [
            Stack(
              children: [
                CapHero(
                  tag: _tag(cap),
                  base64Photo: cap.imagen,
                  thumbnailSize: width,
                ),
                if (cap.favourite)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 13,
                      backgroundColor: scheme.surface,
                      child: Icon(Icons.favorite,
                          size: 16, color: scheme.primary),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              context.nameOf(cap),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, Tapa cap) {
    final scheme = Theme.of(context).colorScheme;
    final details = [
      if (cap.breweryText.isNotEmpty) cap.modelText,
      context.countryOf(cap),
      typeLabel(context.l10n, cap.typeKey),
    ].where((text) => text.isNotEmpty).join(' · ');

    return ListTile(
      key: ValueKey(cap.id),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CapHero(
        tag: _tag(cap),
        base64Photo: cap.imagen,
        thumbnailSize: 56,
      ),
      title: Text(context.nameOf(cap),
          maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: details.isEmpty
          ? null
          : Text(details, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: cap.favourite
          ? Icon(Icons.favorite, size: 18, color: scheme.primary)
          : null,
      onTap: () => _open(context, cap, 56),
    );
  }
}
