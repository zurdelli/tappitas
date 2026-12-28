import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:tappitas/theme.dart';
import 'package:tappitas/widgets/labels.dart';
import 'package:url_launcher/url_launcher.dart';

const _repository = 'https://github.com/zurdelli/tappitas';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = info.version);
    }, onError: (_) {});
  }

  Future<void> _launch(String url) async {
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened && mounted) context.showMessage(context.l10n.linkError);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = TextStyle(
        color: Theme.of(context).colorScheme.onSurfaceVariant);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.about)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          children: [
            const Text(
              'Tappitas',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: titleFont, fontSize: 48),
            ),
            Text(_version.isEmpty ? '' : l10n.version(_version),
                textAlign: TextAlign.center, style: muted),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                children: [
                  Text(l10n.aboutBody,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 12),
                  Text(l10n.aboutPrivacy,
                      textAlign: TextAlign.center, style: muted),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              title: Text(l10n.privacyPolicy),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _launch('$_repository/blob/master/PRIVACY.md'),
            ),
            ListTile(
              title: Text(l10n.contact),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => _launch('$_repository/issues'),
            ),
            ListTile(
              title: Text(l10n.licenses),
              trailing: const Icon(Icons.chevron_right, size: 18),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Tappitas',
                applicationVersion: _version,
              ),
            ),
            const Divider(),
            const SizedBox(height: 24),
            Text(l10n.developedBy, textAlign: TextAlign.center, style: muted),
          ],
        ),
      ),
    );
  }
}
