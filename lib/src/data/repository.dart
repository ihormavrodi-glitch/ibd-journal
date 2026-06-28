import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

class AppRepository {
  Database? _db;

  Future<void> open() async {
    final basePath = await getDatabasesPath();
    final dbPath = p.join(basePath, 'ibd_journal.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE toilet_events (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            occurred_at TEXT NOT NULL,
            date_key TEXT NOT NULL,
            event_type TEXT NOT NULL,
            bristol_type INTEGER,
            blood_level TEXT NOT NULL,
            mucus_level TEXT NOT NULL,
            urgency_level TEXT NOT NULL,
            pain_level TEXT NOT NULL,
            incomplete_emptying INTEGER NOT NULL,
            volume_level TEXT NOT NULL,
            comment TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE daily_reports (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date_key TEXT NOT NULL UNIQUE,
            created_at TEXT NOT NULL,
            wellbeing TEXT NOT NULL,
            fatigue TEXT NOT NULL,
            abdominal_pain TEXT NOT NULL,
            sleep TEXT NOT NULL,
            stress TEXT NOT NULL,
            comment TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE day_notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            occurred_at TEXT NOT NULL,
            date_key TEXT NOT NULL,
            text TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_toilet_events_date ON toilet_events(date_key)',
        );
        await db.execute(
          'CREATE INDEX idx_day_notes_date ON day_notes(date_key)',
        );
      },
    );
  }

  Database get db {
    final current = _db;
    if (current == null) {
      throw StateError('Database is not open.');
    }
    return current;
  }

  Future<int> insertToiletEvent(ToiletEvent event) {
    return db.insert('toilet_events', event.toDb());
  }

  Future<void> upsertDailyReport(DailyReport report) async {
    final existing = await getDailyReport(report.dayKey);
    if (existing == null) {
      await db.insert('daily_reports', report.toDb());
    } else {
      await db.update(
        'daily_reports',
        report.toDb()..remove('id'),
        where: 'date_key = ?',
        whereArgs: [report.dayKey],
      );
    }
  }

  Future<int> insertDayNote(DayNote note) {
    return db.insert('day_notes', note.toDb());
  }

  Future<DailyReport?> getDailyReport(String dayKey) async {
    final rows = await db.query(
      'daily_reports',
      where: 'date_key = ?',
      whereArgs: [dayKey],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return DailyReport.fromDb(rows.first);
  }

  Future<List<ToiletEvent>> getToiletEventsForDay(String dayKey) async {
    final rows = await db.query(
      'toilet_events',
      where: 'date_key = ?',
      whereArgs: [dayKey],
      orderBy: 'occurred_at ASC',
    );
    return rows.map(ToiletEvent.fromDb).toList();
  }

  Future<List<DayNote>> getNotesForDay(String dayKey) async {
    final rows = await db.query(
      'day_notes',
      where: 'date_key = ?',
      whereArgs: [dayKey],
      orderBy: 'occurred_at ASC',
    );
    return rows.map(DayNote.fromDb).toList();
  }

  Future<List<ToiletEvent>> getAllToiletEvents() async {
    final rows = await db.query('toilet_events', orderBy: 'occurred_at ASC');
    return rows.map(ToiletEvent.fromDb).toList();
  }

  Future<List<DailyReport>> getAllDailyReports() async {
    final rows = await db.query('daily_reports', orderBy: 'date_key ASC');
    return rows.map(DailyReport.fromDb).toList();
  }

  Future<List<DayNote>> getAllDayNotes() async {
    final rows = await db.query('day_notes', orderBy: 'occurred_at ASC');
    return rows.map(DayNote.fromDb).toList();
  }

  Future<List<DailySummary>> getDailySummaries() async {
    final today = DateTime.now();
    final start =
        await _firstTrackedDate() ??
        DateTime(
          today.year,
          today.month,
          today.day,
        ).subtract(const Duration(days: 13));
    final startDate = DateTime(start.year, start.month, start.day);
    final endDate = DateTime(today.year, today.month, today.day);

    final events = await getAllToiletEvents();
    final reports = await getAllDailyReports();
    final reportsByDay = {for (final report in reports) report.dayKey: report};

    final eventsByDay = <String, List<ToiletEvent>>{};
    for (final event in events) {
      eventsByDay.putIfAbsent(event.dayKey, () => []).add(event);
    }

    final result = <DailySummary>[];
    for (
      var cursor = startDate;
      !cursor.isAfter(endDate);
      cursor = cursor.add(const Duration(days: 1))
    ) {
      final key = dateKey(cursor);
      final dayEvents = eventsByDay[key] ?? const <ToiletEvent>[];
      result.add(_summaryForDay(cursor, dayEvents, reportsByDay[key]));
    }
    return result;
  }

  Future<DateTime?> _firstTrackedDate() async {
    final values = <String>[];
    for (final table in ['toilet_events', 'daily_reports', 'day_notes']) {
      final column = table == 'daily_reports' ? 'date_key' : 'date_key';
      final rows = await db.rawQuery(
        'SELECT MIN($column) AS min_date FROM $table',
      );
      final value = rows.first['min_date'] as String?;
      if (value != null) {
        values.add(value);
      }
    }
    if (values.isEmpty) {
      return null;
    }
    values.sort();
    return DateTime.parse(values.first);
  }

  DailySummary _summaryForDay(
    DateTime date,
    List<ToiletEvent> events,
    DailyReport? report,
  ) {
    var worstBlood = BloodLevel.none;
    var worstUrgency = UrgencyLevel.none;
    var hasLooseOrWatery = false;
    final bristolCounts = <int, int>{};

    for (final event in events) {
      if (event.bloodLevel.score > worstBlood.score) {
        worstBlood = event.bloodLevel;
      }
      if (event.eventType == EventType.bloodOnly &&
          BloodLevel.bloodOnly.score > worstBlood.score) {
        worstBlood = BloodLevel.bloodOnly;
      }
      if (event.urgencyLevel.score > worstUrgency.score) {
        worstUrgency = event.urgencyLevel;
      }
      final bristol = event.bristolType;
      if (bristol != null) {
        bristolCounts[bristol] = (bristolCounts[bristol] ?? 0) + 1;
        if (bristol >= 6) {
          hasLooseOrWatery = true;
        }
      }
    }

    int? dominantBristolType;
    var dominantCount = -1;
    for (final entry in bristolCounts.entries) {
      if (entry.value > dominantCount) {
        dominantBristolType = entry.key;
        dominantCount = entry.value;
      } else if (entry.value == dominantCount && dominantBristolType != null) {
        dominantBristolType = min(dominantBristolType, entry.key);
      }
    }

    return DailySummary(
      date: date,
      toiletCount: events.length,
      hasBlood: worstBlood != BloodLevel.none,
      hasSevereUrgency: worstUrgency.score >= UrgencyLevel.barelyMadeIt.score,
      hasLooseOrWateryStool: hasLooseOrWatery,
      worstBlood: worstBlood,
      worstUrgency: worstUrgency,
      dominantBristolType: dominantBristolType,
      report: report,
    );
  }
}
