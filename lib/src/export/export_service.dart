import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../data/repository.dart';
import '../i18n/strings.dart';
import '../models/models.dart';

enum ExportFormat { pdf, csv, json }

class ExportService {
  ExportService(this.repository);

  final AppRepository repository;

  Future<void> exportAndShare({
    required ExportFormat format,
    required AppLanguage language,
  }) async {
    final files = switch (format) {
      ExportFormat.pdf => [await _createPdf(language)],
      ExportFormat.csv => await _createCsvFiles(),
      ExportFormat.json => [await _createJson()],
    };

    await SharePlus.instance.share(
      ShareParams(
        files: files.map((file) => XFile(file.path)).toList(),
        subject: 'IBD Journal export',
        text: 'IBD Journal export',
      ),
    );
  }

  Future<File> _createJson() async {
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, _fileName('json')));
    final events = await repository.getAllToiletEvents();
    final reports = await repository.getAllDailyReports();
    final notes = await repository.getAllDayNotes();

    final payload = {
      'app': 'IBD Journal',
      'generated_at': DateTime.now().toIso8601String(),
      'toilet_events': events.map((event) => event.toJson()).toList(),
      'daily_reports': reports.map((report) => report.toJson()).toList(),
      'day_notes': notes.map((note) => note.toJson()).toList(),
    };

    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
    return file;
  }

  Future<List<File>> _createCsvFiles() async {
    final dir = await getTemporaryDirectory();
    final events = await repository.getAllToiletEvents();
    final reports = await repository.getAllDailyReports();
    final notes = await repository.getAllDayNotes();

    final eventFile = File(p.join(dir.path, _fileName('toilet_events.csv')));
    await eventFile.writeAsString(_toiletEventsCsv(events));

    final reportFile = File(p.join(dir.path, _fileName('daily_reports.csv')));
    await reportFile.writeAsString(_dailyReportsCsv(reports));

    final notesFile = File(p.join(dir.path, _fileName('day_notes.csv')));
    await notesFile.writeAsString(_dayNotesCsv(notes));

    return [eventFile, reportFile, notesFile];
  }

  Future<File> _createPdf(AppLanguage language) async {
    final t = AppStrings(language);
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, _fileName('pdf')));
    final summaries = await repository.getDailySummaries();
    final events = await repository.getAllToiletEvents();
    final reports = await repository.getAllDailyReports();
    final notes = await repository.getAllDayNotes();

    final trackedSummaries = summaries
        .where((summary) => summary.toiletCount > 0 || summary.report != null)
        .toList();
    final observationDays = summaries.length;
    final totalVisits = summaries.fold<int>(
      0,
      (total, summary) => total + summary.toiletCount,
    );
    final maxVisits = summaries.fold<int>(
      0,
      (current, summary) => max(current, summary.toiletCount),
    );
    final bloodDays = summaries.where((summary) => summary.hasBlood).length;
    final urgencyDays = summaries
        .where((summary) => summary.hasSevereUrgency)
        .length;
    final wateryDays = summaries
        .where((summary) => summary.hasLooseOrWateryStool)
        .length;
    final average = observationDays == 0 ? 0 : totalVisits / observationDays;
    final period = summaries.isEmpty
        ? ''
        : '${displayDate(summaries.first.date)} - ${displayDate(summaries.last.date)}';

    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageTheme: const pw.PageTheme(margin: pw.EdgeInsets.all(28)),
        build: (context) => [
          pw.Text(
            t.reportTitle,
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(t.doctorDisclaimer, style: const pw.TextStyle(fontSize: 9)),
          pw.SizedBox(height: 14),
          _kv(t.generatedAt, DateTime.now().toIso8601String()),
          _kv(t.period, period),
          pw.SizedBox(height: 16),
          _heading(t.summary),
          _summaryGrid([
            (t.observationDays, observationDays.toString()),
            (t.totalVisits, totalVisits.toString()),
            (t.averagePerDay, average.toStringAsFixed(1)),
            (t.maximumPerDay, maxVisits.toString()),
            (t.bloodDays, bloodDays.toString()),
            (t.urgentDays, urgencyDays.toString()),
            (t.wateryDays, wateryDays.toString()),
          ]),
          pw.SizedBox(height: 16),
          _heading(t.bowelMovementsPerDay),
          _pdfBarChart(t, summaries),
          pw.SizedBox(height: 16),
          _heading(t.dailyTable),
          _dailyTable(t, trackedSummaries),
          pw.SizedBox(height: 16),
          _heading(t.rawVisitsTable),
          _eventsTable(t, events),
          if (reports.any((report) => report.comment.isNotEmpty) ||
              notes.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            _heading(t.notesAppendix),
            _notesTable(t, reports, notes),
          ],
        ],
      ),
    );

    await file.writeAsBytes(await doc.save());
    return file;
  }

  pw.Widget _summaryGrid(List<(String, String)> items) {
    return pw.Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in items)
          pw.Container(
            width: 145,
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(item.$1, style: const pw.TextStyle(fontSize: 8)),
                pw.SizedBox(height: 4),
                pw.Text(
                  item.$2,
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  pw.Widget _pdfBarChart(AppStrings t, List<DailySummary> summaries) {
    final recent = summaries.length > 120
        ? summaries.sublist(summaries.length - 120)
        : summaries;
    final maxVisits = max(
      1,
      recent.fold<int>(
        0,
        (current, summary) => max(current, summary.toiletCount),
      ),
    );

    return pw.Container(
      height: 150,
      padding: const pw.EdgeInsets.fromLTRB(8, 12, 8, 8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Expanded(
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                for (final summary in recent)
                  pw.Expanded(
                    child: pw.Padding(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 0.5),
                      child: pw.Container(
                        height: 110 * summary.toiletCount / maxVisits,
                        color: _pdfColor(summary),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              if (recent.isNotEmpty)
                pw.Text(displayDate(recent.first.date), style: _tiny()),
              if (summaries.length > 120)
                pw.Text(_last120Days(t), style: _tiny()),
              if (recent.isNotEmpty)
                pw.Text(displayDate(recent.last.date), style: _tiny()),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _dailyTable(AppStrings t, List<DailySummary> summaries) {
    final data = [
      [t.date, t.count, t.blood, t.urgency, t.stoolForm, t.wellbeing],
      for (final summary in summaries)
        [
          displayDate(summary.date),
          summary.toiletCount.toString(),
          t.bloodLevel(summary.worstBlood),
          t.urgencyLevel(summary.worstUrgency),
          t.bristolShort(summary.dominantBristolType),
          summary.report == null
              ? ''
              : t.wellbeingLevel(summary.report!.wellbeing),
        ],
    ];
    return pw.TableHelper.fromTextArray(
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
      cellStyle: const pw.TextStyle(fontSize: 7),
      cellAlignment: pw.Alignment.centerLeft,
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
    );
  }

  pw.Widget _eventsTable(AppStrings t, List<ToiletEvent> events) {
    final data = [
      [
        t.date,
        t.time,
        t.whatHappened,
        t.stoolForm,
        t.blood,
        t.mucus,
        t.urgency,
        t.pain,
      ],
      for (final event in events)
        [
          displayDate(event.occurredAt),
          displayTime(event.occurredAt),
          t.eventType(event.eventType),
          t.bristolShort(event.bristolType),
          t.bloodLevel(event.bloodLevel),
          t.mucusLevel(event.mucusLevel),
          t.urgencyLevel(event.urgencyLevel),
          t.severityLevel(event.painLevel),
        ],
    ];
    return pw.TableHelper.fromTextArray(
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 7),
      cellStyle: const pw.TextStyle(fontSize: 6),
      cellAlignment: pw.Alignment.centerLeft,
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
    );
  }

  pw.Widget _notesTable(
    AppStrings t,
    List<DailyReport> reports,
    List<DayNote> notes,
  ) {
    final data = [
      [t.date, t.time, t.note],
      for (final report in reports)
        if (report.comment.isNotEmpty)
          [displayDate(report.reportDate), '', report.comment],
      for (final note in notes)
        [displayDate(note.occurredAt), displayTime(note.occurredAt), note.text],
    ];
    return pw.TableHelper.fromTextArray(
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8),
      cellStyle: const pw.TextStyle(fontSize: 7),
      cellAlignment: pw.Alignment.centerLeft,
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
    );
  }

  pw.Widget _heading(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  pw.Widget _kv(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 3),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 90,
            child: pw.Text(
              label,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }

  PdfColor _pdfColor(DailySummary summary) {
    if (summary.hasBlood) {
      return PdfColors.red700;
    }
    if (summary.hasSevereUrgency) {
      return PdfColors.orange700;
    }
    if (summary.hasLooseOrWateryStool) {
      return PdfColors.blue700;
    }
    return PdfColors.teal700;
  }

  pw.TextStyle _tiny() => const pw.TextStyle(fontSize: 7);

  String _last120Days(AppStrings t) {
    return switch (t.language) {
      AppLanguage.en => 'Last 120 days',
      AppLanguage.uk => 'Останні 120 днів',
      AppLanguage.ru => 'Последние 120 дней',
    };
  }

  String _toiletEventsCsv(List<ToiletEvent> events) {
    final rows = [
      [
        'id',
        'occurred_at',
        'date_key',
        'event_type',
        'bristol_type',
        'blood_level',
        'mucus_level',
        'urgency_level',
        'pain_level',
        'incomplete_emptying',
        'volume_level',
        'comment',
      ],
      for (final event in events)
        [
          event.id,
          event.occurredAt.toIso8601String(),
          event.dayKey,
          event.eventType.code,
          event.bristolType,
          event.bloodLevel.code,
          event.mucusLevel.code,
          event.urgencyLevel.code,
          event.painLevel.code,
          event.incompleteEmptying,
          event.volumeLevel.code,
          event.comment,
        ],
    ];
    return _csv(rows);
  }

  String _dailyReportsCsv(List<DailyReport> reports) {
    final rows = [
      [
        'id',
        'date_key',
        'created_at',
        'wellbeing',
        'fatigue',
        'abdominal_pain',
        'sleep',
        'stress',
        'comment',
      ],
      for (final report in reports)
        [
          report.id,
          report.dayKey,
          report.createdAt.toIso8601String(),
          report.wellbeing.code,
          report.fatigue.code,
          report.abdominalPain.code,
          report.sleep.code,
          report.stress.code,
          report.comment,
        ],
    ];
    return _csv(rows);
  }

  String _dayNotesCsv(List<DayNote> notes) {
    final rows = [
      ['id', 'occurred_at', 'date_key', 'text'],
      for (final note in notes)
        [note.id, note.occurredAt.toIso8601String(), note.dayKey, note.text],
    ];
    return _csv(rows);
  }

  String _csv(List<List<Object?>> rows) {
    return rows.map((row) => row.map(_csvCell).join(',')).join('\n');
  }

  String _csvCell(Object? value) {
    final text = value?.toString() ?? '';
    final escaped = text.replaceAll('"', '""');
    return '"$escaped"';
  }

  String _fileName(String extension) {
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return 'ibd_journal_$stamp.$extension';
  }
}
