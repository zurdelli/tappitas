import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tappitas/data/cap_query.dart';
import 'package:tappitas/data/cap_values.dart';
import 'package:tappitas/models/tapa.dart';
import 'package:tappitas/provider/collection_provider.dart';
import 'package:tappitas/screens/search/search.dart';
import 'package:tappitas/theme.dart';
import 'package:tappitas/widgets/labels.dart';

/// One bar: how many caps share a value, and the filter that finds them.
class _Bar {
  const _Bar(this.label, this.count, this.filter);

  final String label;
  final int count;
  final CapFilter filter;
}

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  static const _top = 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final caps = context.watch<CollectionProvider>().caps;
    final sections = _sections(context, caps);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statistics)),
      body: caps.isEmpty
          ? Center(child: Text(l10n.statsEmpty))
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _figures(context, [
                    (l10n.caps, caps.length),
                    (l10n.countries, sections[l10n.countries]!.length),
                    (l10n.breweries, sections[l10n.breweries]!.length),
                  ]),
                  for (final MapEntry(key: title, value: bars)
                      in sections.entries)
                    if (bars.isNotEmpty) _section(context, title, bars),
                ],
              ),
            ),
    );
  }

  Map<String, List<_Bar>> _sections(BuildContext context, List<Tapa> caps) {
    final l10n = context.l10n;

    // Different spellings of a brewery ("ambar", "Ambar") count as one.
    final breweryNames = <String, String>{};
    final countryNames = <String, String>{};
    for (final cap in caps) {
      breweryNames.putIfAbsent(
          normalize(cap.breweryText), () => cap.breweryText);
      countryNames.putIfAbsent(cap.countryText, () => context.countryOf(cap));
    }
    final years = countBy<int>(caps, (c) => c.dateValue?.year)
      ..sort((a, b) => b.key.compareTo(a.key));

    return {
      l10n.countries: [
        for (final e in countBy<String>(caps, (c) => c.countryText))
          _Bar(countryNames[e.key]!, e.value, CapFilter(country: e.key)),
      ],
      l10n.breweries: [
        for (final e in countBy<String>(caps, (c) => normalize(c.breweryText)))
          _Bar(breweryNames[e.key]!, e.value,
              CapFilter(brewery: breweryNames[e.key])),
      ],
      l10n.colors: [
        for (final e in countBy<String>(caps, (c) => c.colorKey))
          _Bar(colorLabel(l10n, e.key), e.value, CapFilter(color: e.key)),
      ],
      l10n.types: [
        for (final e in countBy<String>(caps, (c) => c.typeKey))
          _Bar(typeLabel(l10n, e.key), e.value, CapFilter(type: e.key)),
      ],
      l10n.years: [
        for (final e in years) _Bar('${e.key}', e.value, CapFilter(year: e.key)),
      ],
      l10n.places: [
        for (final e in countBy<String>(caps, (c) => c.placeText))
          _Bar(e.key, e.value, CapFilter(place: e.key)),
      ],
    };
  }

  Widget _figures(BuildContext context, List<(String, int)> figures) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final (label, value) in figures)
          Expanded(
            child: Column(
              children: [
                Text('$value',
                    style: TextStyle(
                        fontFamily: titleFont,
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.8,
                        color: scheme.onSurface)),
                Text(label, style: TextStyle(color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _section(BuildContext context, String title, List<_Bar> bars) {
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: Theme.of(context).textTheme.titleMedium),
                ),
                if (bars.length > _top)
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => _AllBarsScreen(title, bars)),
                    ),
                    child: Text(context.l10n.seeAll),
                  ),
              ],
            ),
          ),
          for (final bar in bars.take(_top)) _BarRow(bar, max: _maxOf(bars)),
        ],
      ),
    );
  }
}

int _maxOf(List<_Bar> bars) =>
    bars.fold(1, (max, bar) => bar.count > max ? bar.count : max);

class _AllBarsScreen extends StatelessWidget {
  const _AllBarsScreen(this.title, this.bars);

  final String title;
  final List<_Bar> bars;

  @override
  Widget build(BuildContext context) {
    final max = _maxOf(bars);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: bars.length,
          itemBuilder: (context, i) => _BarRow(bars[i], max: max),
        ),
      ),
    );
  }
}

/// Bar with its name and value. Tapping it shows the caps.
class _BarRow extends StatelessWidget {
  const _BarRow(this.bar, {required this.max});

  final _Bar bar;
  final int max;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => SearchScreen(initial: bar.filter)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(bar.label,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 12),
                  Text('${bar.count}'),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: bar.count / max,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(4)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
