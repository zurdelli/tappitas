import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tappitas/data/cap_query.dart';
import 'package:tappitas/provider/collection_provider.dart';
import 'package:tappitas/provider/settings_provider.dart';
import 'package:tappitas/screens/form/form.dart';
import 'package:tappitas/screens/search/search.dart';
import 'package:tappitas/screens/settings/settings.dart';
import 'package:tappitas/screens/statistics/statistics.dart';
import 'package:tappitas/theme.dart';
import 'package:tappitas/widgets/cap_collection.dart';
import 'package:tappitas/widgets/labels.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _go(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final collection = context.watch<CollectionProvider>();
    final settings = context.watch<SettingsProvider>();
    final ready = !collection.loading && !collection.failed;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tappitas',
          style: TextStyle(
            fontFamily: logoFont,
            fontSize: 32,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
          ),
        ),
        actions: [
          if (ready) ...[
            IconButton(
              tooltip: l10n.search,
              icon: const Icon(Icons.search),
              onPressed: () => _go(context, const SearchScreen()),
            ),
            IconButton(
              tooltip: l10n.statistics,
              icon: const Icon(Icons.bar_chart_rounded),
              onPressed: () => _go(context, const StatisticsScreen()),
            ),
            IconButton(
              tooltip: l10n.settings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => _go(context, const SettingsScreen()),
            ),
          ],
        ],
      ),
      floatingActionButton: ready
          ? FloatingActionButton(
              tooltip: l10n.addCap,
              onPressed: () => _go(context, const CapFormScreen()),
              child: const Icon(Icons.add),
            )
          : null,
      body: _body(context, collection, settings),
    );
  }

  Widget _body(BuildContext context, CollectionProvider collection,
      SettingsProvider settings) {
    final l10n = context.l10n;
    if (collection.failed) return Center(child: Text(l10n.loadError));
    if (collection.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (collection.caps.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.emptyTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(l10n.emptyBody, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    final progress = collection.photoProgress;
    // The bar stays in place: only the caps scroll.
    return Column(
      children: [
        _toolbar(context, collection, settings),
        if (progress != null && progress.total > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.optimizing(progress.done, progress.total),
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 6),
                LinearProgressIndicator(value: progress.done / progress.total),
              ],
            ),
          ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              CapCollection(
                name: 'home',
                caps: sortCaps(collection.caps, settings.sortOrder),
                asList: settings.showAsList,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _toolbar(BuildContext context, CollectionProvider collection,
      SettingsProvider settings) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(l10n.capsCount(collection.caps.length),
                style: TextStyle(color: muted)),
          ),
          PopupMenuButton<SortOrder>(
            tooltip: l10n.sortBy,
            icon: Icon(Icons.swap_vert, color: muted),
            initialValue: settings.sortOrder,
            onSelected: (order) => settings.sortOrder = order,
            itemBuilder: (context) => [
              for (final order in SortOrder.values)
                PopupMenuItem(
                  value: order,
                  child: Text(switch (order) {
                    SortOrder.brewery => l10n.brewery,
                    SortOrder.country => l10n.country,
                    SortOrder.date => l10n.date,
                    SortOrder.color => l10n.color,
                    SortOrder.place => l10n.place,
                    SortOrder.added => l10n.sortAdded,
                  }),
                ),
            ],
          ),
          IconButton(
            tooltip: settings.showAsList ? l10n.viewGrid : l10n.viewList,
            icon: Icon(
              settings.showAsList
                  ? Icons.grid_view_rounded
                  : Icons.view_list_rounded,
              color: muted,
            ),
            onPressed: () => settings.showAsList = !settings.showAsList,
          ),
        ],
      ),
    );
  }
}
