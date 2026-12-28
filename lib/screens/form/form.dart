import 'dart:convert';
import 'dart:io';

import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:isar_community/isar.dart';
import 'package:provider/provider.dart';
import 'package:tappitas/data/cap_query.dart';
import 'package:tappitas/data/cap_values.dart';
import 'package:tappitas/data/photos.dart';
import 'package:tappitas/data/place.dart';
import 'package:tappitas/models/tapa.dart';
import 'package:tappitas/provider/collection_provider.dart';
import 'package:tappitas/widgets/cap_photo.dart';
import 'package:tappitas/widgets/labels.dart';
import 'package:tappitas/widgets/rating_stars.dart';
import 'package:url_launcher/url_launcher.dart';

/// Form to add a cap, or to edit [cap] when it is given.
class CapFormScreen extends StatefulWidget {
  const CapFormScreen({super.key, this.cap});

  final Tapa? cap;

  @override
  State<CapFormScreen> createState() => _CapFormScreenState();
}

class _CapFormScreenState extends State<CapFormScreen> {
  late final Tapa? _cap = widget.cap;

  late final _brewery = TextEditingController(text: _cap?.breweryText);
  late final _model = TextEditingController(text: _cap?.modelText);
  late final _place = TextEditingController(text: _cap?.placeText);
  late String _photo = _cap?.imagen ?? '';
  late String _country = _cap?.countryText ?? '';
  late String _countryCode = _cap?.brewCountryCode ?? '';
  late String _type = _cap?.typeKey ?? '';
  late String _color = _cap?.colorKey ?? '';
  late DateTime? _date = _cap?.dateValue;
  late double _rating = _cap?.rating ?? 0;
  late bool _favourite = _cap?.favourite ?? false;

  bool _changed = false;
  bool _saving = false;
  bool _locating = false;

  @override
  void dispose() {
    _brewery.dispose();
    _model.dispose();
    _place.dispose();
    super.dispose();
  }

  void _update(VoidCallback change) => setState(() {
        change();
        _changed = true;
      });

  Future<void> _save() async {
    if (_photo.isEmpty) {
      context.showMessage(context.l10n.photoRequired);
      return;
    }
    setState(() => _saving = true);
    final cap = Tapa(
      imagen: _photo,
      brewery: _brewery.text.trim(),
      brewCountry: _country,
      brewCountryCode: _countryCode,
      primColor: _color,
      // No longer shown, but kept for the caps that have it.
      secoColor: _cap?.secoColor ?? '',
      date: _date == null ? '' : DateFormat('yyyy-MM-dd', 'en').format(_date!),
      place: _place.text.trim(),
      type: _type,
      isFavorited: _favourite ? 1 : 0,
      rating: _rating,
      model: _model.text.trim(),
    )..id = _cap?.id ?? Isar.autoIncrement;

    try {
      await context.read<CollectionProvider>().save(cap);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('Could not save the cap: $e');
      if (!mounted) return;
      setState(() => _saving = false);
      context.showMessage(context.l10n.saveError);
    }
  }

  Future<void> _choosePhoto() async {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.camera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.gallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final image = await ImagePicker().pickImage(source: source);
      if (image == null) return;
      final cropped = await ImageCropper().cropImage(
        sourcePath: image.path,
        maxWidth: maxPhotoSide,
        maxHeight: maxPhotoSide,
        compressQuality: 85,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: l10n.crop,
            toolbarColor: scheme.surface,
            toolbarWidgetColor: scheme.onSurface,
            activeControlsWidgetColor: scheme.primary,
            cropStyle: CropStyle.circle,
            aspectRatioPresets: [CropAspectRatioPreset.square],
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
          ),
          IOSUiSettings(
            title: l10n.crop,
            cropStyle: CropStyle.circle,
            aspectRatioPresets: [CropAspectRatioPreset.square],
          ),
        ],
      );
      if (cropped == null) return;
      final photo = base64Encode(await File(cropped.path).readAsBytes());
      if (mounted) _update(() => _photo = photo);
    } catch (e) {
      debugPrint('Could not load the photo: $e');
      if (mounted) context.showMessage(l10n.photoError);
    }
  }

  void _chooseCountry() => showCountryPicker(
        context: context,
        favorite: const ['ES', 'DE', 'BE'],
        onSelect: (country) => _update(() {
          _country = country.name;
          _countryCode = country.countryCode;
        }),
      );

  Future<void> _searchCountry() async {
    final l10n = context.l10n;
    final brewery = _brewery.text.trim();
    if (brewery.isEmpty) {
      context.showMessage(l10n.breweryRequired);
      return;
    }
    final url = Uri.https('www.google.com', '/search',
        {'q': 'where is $brewery beer made'});
    if (!await _tryLaunch(url) && mounted) context.showMessage(l10n.linkError);
  }

  Future<bool> _tryLaunch(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final first = DateTime(1950);
    final current = _date;
    final chosen = await showDatePicker(
      context: context,
      initialDate: current == null || current.isAfter(now) ||
              current.isBefore(first)
          ? now
          : current,
      firstDate: first,
      lastDate: now,
    );
    if (chosen != null && mounted) _update(() => _date = chosen);
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    try {
      final place = await currentPlace();
      if (!mounted) return;
      if (place != null) _update(() => _place.text = place);
    } catch (e) {
      debugPrint('Could not get the location: $e');
      if (mounted) context.showMessage(context.l10n.locationError);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const gap = SizedBox(height: 14);

    return PopScope(
      canPop: !_changed || _saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await confirm(context,
            title: l10n.discardTitle,
            action: l10n.discard,
            cancel: l10n.keepEditing);
        if (!discard || !context.mounted) return;
        setState(() => _changed = false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) Navigator.pop(context);
        });
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_cap == null ? l10n.newCap : l10n.editCap),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(l10n.save),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _photoField(),
                const SizedBox(height: 20),
                TextField(
                  controller: _brewery,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l10n.brewery),
                  onChanged: (_) => _update(() {}),
                ),
                _similarCaps(),
                gap,
                TextField(
                  controller: _model,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l10n.model),
                  onChanged: (_) => _update(() {}),
                ),
                gap,
                _pickerField(
                  label: l10n.country,
                  value: _country.isEmpty
                      ? ''
                      : '${context.countryName(_country, _countryCode)} '
                          '${countryCodeToEmoji(_countryCode)}',
                  onTap: _chooseCountry,
                  onClear: () => _country = _countryCode = '',
                  extra: IconButton(
                    tooltip: l10n.findCountry,
                    icon: const Icon(Icons.travel_explore),
                    onPressed: _searchCountry,
                  ),
                ),
                gap,
                DropdownButtonFormField<String>(
                  initialValue: _type,
                  style: Theme.of(context).textTheme.bodyLarge,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.type),
                  items: [
                    DropdownMenuItem(value: '', child: Text(l10n.none)),
                    for (final type in [
                      ...drinkTypes,
                      if (_type.isNotEmpty && !drinkTypes.contains(_type))
                        _type,
                    ])
                      DropdownMenuItem(
                          value: type, child: Text(typeLabel(l10n, type))),
                  ],
                  onChanged: (type) => _update(() => _type = type ?? ''),
                ),
                gap,
                _pickerField(
                  label: l10n.date,
                  value: _date == null
                      ? ''
                      : DateFormat.yMMMd(
                              Localizations.localeOf(context).toString())
                          .format(_date!),
                  onTap: _chooseDate,
                  onClear: () => _date = null,
                ),
                gap,
                TextField(
                  controller: _place,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.place,
                    suffixIcon: _locating
                        ? const Padding(
                            padding: EdgeInsets.all(14),
                            child: SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : IconButton(
                            tooltip: l10n.useLocation,
                            icon: const Icon(Icons.my_location),
                            onPressed: _locate,
                          ),
                  ),
                  onChanged: (_) => _update(() {}),
                ),
                const SizedBox(height: 20),
                _colorField(),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    RatingStars(
                      rating: _rating,
                      onChanged: (value) => _update(() => _rating = value),
                    ),
                    FilterChip(
                      avatar: Icon(
                          _favourite ? Icons.favorite : Icons.favorite_border),
                      showCheckmark: false,
                      label: Text(l10n.favourite),
                      selected: _favourite,
                      onSelected: (value) =>
                          _update(() => _favourite = value),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoField() {
    final l10n = context.l10n;
    return Column(
      children: [
        Semantics(
          button: true,
          label: _photo.isEmpty ? l10n.photoAdd : l10n.photoChange,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _choosePhoto,
            child: CapPhoto(_photo, size: 170),
          ),
        ),
        TextButton(
          onPressed: _choosePhoto,
          child: Text(_photo.isEmpty ? l10n.photoAdd : l10n.photoChange),
        ),
      ],
    );
  }

  /// Caps already in the collection from the brewery being typed.
  Widget _similarCaps() {
    final similar = capsOfBrewery(
        context.watch<CollectionProvider>().caps, _brewery.text,
        exceptId: _cap?.id);
    if (similar.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.alreadyHave(similar.length),
            style: TextStyle(color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: similar.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) => InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _showCap(similar[i]),
                child: CapPhoto(similar[i].imagen, size: 60),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCap(Tapa cap) => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CapPhoto(cap.imagen, size: 220),
              const SizedBox(height: 16),
              Text(
                [cap.breweryText, cap.modelText]
                    .where((t) => t.isNotEmpty)
                    .join(' · '),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );

  Widget _pickerField({
    required String label,
    required String value,
    required VoidCallback onTap,
    required VoidCallback onClear,
    Widget? extra,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: InputDecorator(
        isEmpty: value.isEmpty,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (value.isNotEmpty)
                IconButton(
                  tooltip: context.l10n.clear,
                  icon: const Icon(Icons.close),
                  onPressed: () => _update(onClear),
                ),
              ?extra,
            ],
          ),
        ),
        child: Text(
          value.trim(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _colorField() {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _color.isEmpty
              ? l10n.color
              : '${l10n.color}: ${colorLabel(l10n, _color)}',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Wrap(
          children: [
            for (final MapEntry(key: name, value: color) in capColors.entries)
              Semantics(
                button: true,
                selected: _color == name,
                label: colorLabel(l10n, name),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () =>
                      _update(() => _color = _color == name ? '' : name),
                  child: SizedBox.square(
                    dimension: 48,
                    child: Center(
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _color == name
                                ? scheme.primary
                                : scheme.outlineVariant,
                            width: _color == name ? 3 : 1,
                          ),
                        ),
                        child: _color == name
                            ? Icon(
                                Icons.check,
                                size: 18,
                                color: color.computeLuminance() > .4
                                    ? Colors.black
                                    : Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
