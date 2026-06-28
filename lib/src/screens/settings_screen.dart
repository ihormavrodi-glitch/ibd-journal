import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../app.dart';
import '../i18n/strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.appState;
    final t = context.t;

    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            _LanguageTile(
              title: t.interfaceLanguage,
              value: state.settings.interfaceLanguage,
              onChanged: state.setInterfaceLanguage,
            ),
            _LanguageTile(
              title: t.reportLanguage,
              value: state.settings.reportLanguage,
              onChanged: state.setReportLanguage,
            ),
            Card(
              child: SwitchListTile.adaptive(
                title: Text(t.appLock),
                subtitle: Text(t.appLockDescription),
                value: state.settings.appLockEnabled,
                onChanged: (enabled) => _toggleLock(context, enabled),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleLock(BuildContext context, bool enabled) async {
    final state = context.appState;
    final t = context.t;
    final messenger = ScaffoldMessenger.of(context);

    if (!enabled) {
      await state.setAppLockEnabled(false);
      return;
    }

    try {
      final ok = await LocalAuthentication().authenticate(
        localizedReason: t.enableLockFirst,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      if (ok) {
        await state.setAppLockEnabled(true);
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(t.authUnavailable)));
    }
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final AppLanguage value;
  final Future<void> Function(AppLanguage value) onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(value.nativeName),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          final selected = await showDialog<AppLanguage>(
            context: context,
            builder: (dialogContext) {
              return AlertDialog(
                title: Text(t.selectLanguage),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final language in AppLanguage.values)
                      ListTile(
                        title: Text(language.nativeName),
                        trailing: language == value
                            ? const Icon(Icons.check)
                            : null,
                        onTap: () {
                          Navigator.of(dialogContext).pop(language);
                        },
                      ),
                  ],
                ),
              );
            },
          );
          if (selected != null) {
            await onChanged(selected);
          }
        },
      ),
    );
  }
}
