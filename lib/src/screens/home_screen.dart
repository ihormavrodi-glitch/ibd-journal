import 'package:flutter/material.dart';

import '../app.dart';
import '../export/export_service.dart';
import 'daily_report_screen.dart';
import 'history_screen.dart';
import 'note_screen.dart';
import 'settings_screen.dart';
import 'toilet_event_screen.dart';
import '../widgets/section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.appName),
        actions: [
          IconButton(
            tooltip: t.settings,
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          children: [
            Text(
              t.appSubtitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            AppActionButton(
              icon: Icons.wc_outlined,
              label: t.addToiletEvent,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ToiletEventScreen()),
              ),
            ),
            const SizedBox(height: 12),
            AppActionButton(
              icon: Icons.assignment_outlined,
              label: t.addDailyReport,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const DailyReportScreen()),
              ),
            ),
            const SizedBox(height: 12),
            AppActionButton(
              icon: Icons.note_add_outlined,
              label: t.addDayNote,
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const NoteScreen())),
            ),
            const SizedBox(height: 24),
            AppActionButton(
              icon: Icons.bar_chart_outlined,
              label: t.history,
              secondary: true,
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const HistoryScreen())),
            ),
            const SizedBox(height: 12),
            AppActionButton(
              icon: Icons.ios_share_outlined,
              label: t.export,
              secondary: true,
              onPressed: () => _showExportSheet(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showExportSheet(BuildContext context) async {
    final state = context.appState;
    final t = context.t;

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.export,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: Text(t.exportPdf),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _export(context, ExportFormat.pdf);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.table_view_outlined),
                  title: Text(t.exportCsv),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _export(context, ExportFormat.csv);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.data_object_outlined),
                  title: Text(t.exportJson),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _export(context, ExportFormat.json);
                  },
                ),
                Text(
                  '${t.reportLanguage}: ${state.settings.reportLanguage.nativeName}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _export(BuildContext context, ExportFormat format) async {
    final state = context.appState;
    final exported = context.t.exported;
    final failed = context.t.exportFailed;
    try {
      final service = ExportService(state.repository);
      await service.exportAndShare(
        format: format,
        language: state.settings.reportLanguage,
      );
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(exported)));
    } catch (_) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}
