import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:tappitas/provider/collection_provider.dart';
import 'package:tappitas/provider/settings_provider.dart';
import 'package:tappitas/screens/about/about.dart';
import 'package:tappitas/widgets/labels.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;

  /// Runs [task] while the options are disabled, and shows what it returns.
  Future<void> _run(Future<String?> Function() task, String error) async {
    setState(() => _busy = true);
    String? message;
    try {
      message = await task();
    } catch (e) {
      debugPrint('$error: $e');
      message = error;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (message != null) context.showMessage(message);
  }

  Future<void> _export() {
    final l10n = context.l10n;
    final collection = context.read<CollectionProvider>();
    return _run(() async {
      final temp = await getTemporaryDirectory();
      final copy = await collection.exportTo(temp.path);
      try {
        final date =
            DateFormat('yyyy-MM-dd_HH-mm', 'en').format(DateTime.now());
        final saved = await FilePicker.saveFileFromStream(
          fileName: 'tappitas_$date.isar',
          data: copy.openRead().map(Uint8List.fromList),
        );
        return saved == null ? null : l10n.exportDone;
      } finally {
        await copy.delete();
      }
    }, l10n.exportError);
  }

  Future<void> _import() async {
    final l10n = context.l10n;
    final collection = context.read<CollectionProvider>();
    if (collection.caps.isNotEmpty) {
      final accepted = await confirm(context,
          title: l10n.importTitle,
          body: l10n.importConfirm(collection.caps.length),
          action: l10n.importAction);
      if (!accepted || !mounted) return;
    }
    await _run(() async {
      final picked = await FilePicker.pickFile();
      if (picked == null) return null;

      final directory = await getApplicationDocumentsDirectory();
      final temp = await getTemporaryDirectory();
      final copy = File('${temp.path}/import_candidate.isar');
      try {
        final sink = copy.openWrite();
        await sink.addStream(picked.readAsByteStream());
        await sink.close();
        await collection.importFrom(copy, directory.path);
      } finally {
        if (await copy.exists()) await copy.delete();
      }
      // Goes on by itself: the main screen shows the progress.
      collection.reducePhotos();
      return l10n.importDone;
    }, l10n.importError);
  }

  Future<void> _deleteAll() async {
    final l10n = context.l10n;
    final collection = context.read<CollectionProvider>();
    final first = await confirm(context,
        title: l10n.deleteAll,
        body: l10n.deleteAllBody(collection.caps.length),
        action: l10n.continueAction);
    if (!first || !mounted) return;
    final second = await confirm(context,
        title: l10n.deleteAllAgain,
        body: l10n.deleteCapBody,
        action: l10n.delete,
        destructive: true);
    if (!second || !mounted) return;
    await _run(() async {
      await collection.deleteAll();
      return l10n.deleteAllDone;
    }, l10n.saveError);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsProvider>();
    final collection = context.watch<CollectionProvider>();
    // The collection must not be replaced while its photos are being reduced.
    final enabled = !_busy && collection.photoProgress == null;

    Widget header(String text, {Color? color}) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(text,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(color: color ?? scheme.primary)),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        bottom: _busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: SafeArea(
        child: ListView(
          children: [
            header(l10n.theme),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                      value: ThemeMode.system, label: Text(l10n.themeSystem)),
                  ButtonSegment(
                      value: ThemeMode.light, label: Text(l10n.themeLight)),
                  ButtonSegment(
                      value: ThemeMode.dark, label: Text(l10n.themeDark)),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (mode) => settings.themeMode = mode.first,
              ),
            ),
            header(l10n.backup),
            ListTile(
              enabled: enabled && collection.caps.isNotEmpty,
              leading: const Icon(Icons.upload_outlined),
              title: Text(l10n.exportTitle),
              subtitle: Text(l10n.exportBody),
              onTap: _export,
            ),
            ListTile(
              enabled: enabled,
              leading: const Icon(Icons.download_outlined),
              title: Text(l10n.importTitle),
              subtitle: Text(l10n.importBody),
              onTap: _import,
            ),
            const SizedBox(height: 16),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(l10n.about),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AboutScreen())),
            ),
            const Divider(),
            header(l10n.dangerZone, color: scheme.error),
            ListTile(
              enabled: enabled && collection.caps.isNotEmpty,
              textColor: scheme.error,
              iconColor: scheme.error,
              leading: const Icon(Icons.delete_forever_outlined),
              title: Text(l10n.deleteAll),
              onTap: _deleteAll,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
