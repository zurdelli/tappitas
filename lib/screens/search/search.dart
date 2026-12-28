import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tappitas/data/cap_query.dart';
import 'package:tappitas/data/cap_values.dart';
import 'package:tappitas/models/tapa.dart';
import 'package:tappitas/provider/collection_provider.dart';
import 'package:tappitas/provider/settings_provider.dart';
import 'package:tappitas/widgets/cap_collection.dart';
import 'package:tappitas/widgets/labels.dart';

/// Search as you type, with filters that can be combined.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initial = const CapFilter()});

  /// Filter to start with, when coming from the statistics.
  final CapFilter initial;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _text = TextEditingController();
  late String? _country = widget.initial.country;
  late String? _brewery = widget.initial.brewery;
  late String? _type = widget.initial.type;
  late String? _color = widget.initial.color;
  late int? _year = widget.initial.year;
  late String? _place = widget.initial.place;
  late bool _favourites = widget.initial.favourites;

  bool get _hasFilter =>
      [_country, _brewery, _type, _color, _year, _place].any((v) => v != null);

  late final bool _autofocus = !_hasFilter;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _clearAll() => setState(() {
        _text.clear();
        _country = _brewery = _type = _color = _place = null;
        _year = null;
        _favourites = false;
      });

  /// Lets the user choose one of the values present in the collection.
  Future<void> _choose<T extends Object>({
    required String title,
    required List<Tapa> caps,
    required T? Function(Tapa) valueOf,
    required String Function(T) label,
    required void Function(T) onChosen,
  }) async {
    final options = countBy<T>(caps, valueOf);
    if (T == int) {
      options.sort((a, b) => (b.key as int).compareTo(a.key as int));
    }
    final chosen = await showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (options.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(context.l10n.noResults),
                ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final option in options)
                      ListTile(
                        title: Text(label(option.key)),
                        trailing: Text('${option.value}'),
                        onTap: () => Navigator.pop(context, option.key),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null && mounted) setState(() => onChosen(chosen));
  }

  Widget _chip({
    required String name,
    required String? selected,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) {
    if (selected != null) {
      return InputChip(
        label: Text(selected),
        selected: true,
        showCheckmark: false,
        onPressed: onTap,
        onDeleted: () => setState(onClear),
        deleteButtonTooltipMessage: context.l10n.clear,
      );
    }
    return ActionChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Text(name), const Icon(Icons.arrow_drop_down, size: 18)],
      ),
      onPressed: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final caps = context.watch<CollectionProvider>().caps;
    final settings = context.watch<SettingsProvider>();
    final filter = CapFilter(
      text: _text.text,
      country: _country,
      brewery: _brewery,
      type: _type,
      color: _color,
      year: _year,
      place: _place,
      favourites: _favourites,
    );
    final results = sortCaps(
      caps
          .where((c) => filter.matches(c, labels: context.searchLabels))
          .toList(),
      settings.sortOrder,
    );
    final active =
        _hasFilter || _favourites || _text.text.trim().isNotEmpty;

    String countryLabel(String name) => context.countryOf(caps.firstWhere(
        (c) => c.countryText == name,
        orElse: () => Tapa(brewCountry: name)));

    final chips = [
      _chip(
        name: l10n.country,
        selected: _country == null ? null : countryLabel(_country!),
        onTap: () => _choose<String>(
          title: l10n.country,
          caps: caps,
          valueOf: (c) => c.countryText,
          label: countryLabel,
          onChosen: (v) => _country = v,
        ),
        onClear: () => _country = null,
      ),
      _chip(
        name: l10n.type,
        selected: _type == null ? null : typeLabel(l10n, _type!),
        onTap: () => _choose<String>(
          title: l10n.type,
          caps: caps,
          valueOf: (c) => c.typeKey,
          label: (v) => typeLabel(l10n, v),
          onChosen: (v) => _type = v,
        ),
        onClear: () => _type = null,
      ),
      _chip(
        name: l10n.color,
        selected: _color == null ? null : colorLabel(l10n, _color!),
        onTap: () => _choose<String>(
          title: l10n.color,
          caps: caps,
          valueOf: (c) => c.colorKey,
          label: (v) => colorLabel(l10n, v),
          onChosen: (v) => _color = v,
        ),
        onClear: () => _color = null,
      ),
      _chip(
        name: l10n.year,
        selected: _year?.toString(),
        onTap: () => _choose<int>(
          title: l10n.year,
          caps: caps,
          valueOf: (c) => c.dateValue?.year,
          label: (v) => '$v',
          onChosen: (v) => _year = v,
        ),
        onClear: () => _year = null,
      ),
      if (_brewery != null)
        InputChip(
          label: Text(_brewery!),
          selected: true,
          showCheckmark: false,
          onDeleted: () => setState(() => _brewery = null),
          deleteButtonTooltipMessage: l10n.clear,
        ),
      if (_place != null)
        InputChip(
          label: Text(_place!),
          selected: true,
          showCheckmark: false,
          onDeleted: () => setState(() => _place = null),
          deleteButtonTooltipMessage: l10n.clear,
        ),
      FilterChip(
        label: Text(l10n.favourites),
        selected: _favourites,
        onSelected: (v) => setState(() => _favourites = v),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _text,
            autofocus: _autofocus,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              isDense: true,
              suffixIcon: _text.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.clear,
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(_text.clear),
                    ),
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Wrap(spacing: 8, children: chips),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.capsCount(results.length),
                        style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ),
                    if (active)
                      TextButton(
                          onPressed: _clearAll, child: Text(l10n.clearAll)),
                  ],
                ),
              ),
            ),
          ),
          if (results.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.noResults, textAlign: TextAlign.center),
              ),
            )
          else
            CapCollection(
                name: 'search', caps: results, asList: settings.showAsList),
        ],
      ),
    );
  }
}
