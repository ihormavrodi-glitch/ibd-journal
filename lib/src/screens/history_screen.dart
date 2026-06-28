import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../models/models.dart';
import '../widgets/section.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Future<List<DailySummary>>? _summaries;
  bool _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadStarted) {
      _loadStarted = true;
      _summaries = context.appState.repository.getDailySummaries();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return Scaffold(
      appBar: AppBar(title: Text(t.history)),
      body: SafeArea(
        child: FutureBuilder<List<DailySummary>>(
          future: _summaries,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return EmptyState(
                text: t.loadingFailed,
                icon: Icons.error_outline,
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final summaries = snapshot.data!;
            final hasData = summaries.any((item) => item.toiletCount > 0);
            if (!hasData) {
              return EmptyState(text: t.noDataYet, icon: Icons.bar_chart);
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Section(
                  title: t.bowelMovementsPerDay,
                  child: _Chart(summaries: summaries),
                ),
                const SizedBox(height: 14),
                _Legend(),
                const SizedBox(height: 20),
                for (final summary in summaries.reversed)
                  if (summary.toiletCount > 0 || summary.report != null)
                    _DayRow(
                      summary: summary,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DayDetailScreen(date: summary.date),
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.summaries});

  final List<DailySummary> summaries;

  @override
  Widget build(BuildContext context) {
    final maxCount = summaries
        .map((item) => item.toiletCount)
        .fold<int>(0, (max, count) => count > max ? count : max);
    final width = (summaries.length * 22).clamp(320, 12000).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
        child: SizedBox(
          height: 260,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: SizedBox(
              width: width,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: (maxCount + 1).toDouble(),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Theme.of(context).colorScheme.outlineVariant,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(
                    handleBuiltInTouches: true,
                    touchCallback: (event, response) {
                      final spot = response?.spot;
                      if (event is FlTapUpEvent && spot != null) {
                        final index = spot.touchedBarGroupIndex;
                        if (index >= 0 && index < summaries.length) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  DayDetailScreen(date: summaries[index].date),
                            ),
                          );
                        }
                      }
                    },
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) =>
                          Theme.of(context).colorScheme.inverseSurface,
                      getTooltipItem: (group, _, rod, __) {
                        final summary = summaries[group.x];
                        return BarTooltipItem(
                          '${displayDate(summary.date)}\n${summary.toiletCount}',
                          TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onInverseSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 42,
                        getTitlesWidget: (value, meta) {
                          final index = value.round();
                          if (index < 0 || index >= summaries.length) {
                            return const SizedBox.shrink();
                          }
                          if (!_showChartDateLabel(index, summaries.length)) {
                            return const SizedBox.shrink();
                          }
                          final date = summaries[index].date;
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(
                              '${date.month}/${date.day}',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var index = 0; index < summaries.length; index++)
                      BarChartGroupData(
                        x: index,
                        barRods: [
                          BarChartRodData(
                            toY: summaries[index].toiletCount.toDouble(),
                            width: 10,
                            borderRadius: BorderRadius.circular(3),
                            color: _barColor(context, summaries[index]),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

bool _showChartDateLabel(int index, int count) {
  if (count <= 7) {
    return true;
  }
  if (index == 0 || index == count - 1) {
    return true;
  }

  final step = (count / 5).ceil().clamp(2, 90);
  final enoughSpaceBeforeLast = count - 1 - index >= (step / 2).ceil();
  return index % step == 0 && enoughSpaceBeforeLast;
}

class _Legend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        _LegendItem(color: const Color(0xFFDC2626), label: t.bloodDays),
        _LegendItem(color: const Color(0xFFD97706), label: t.urgentDays),
        _LegendItem(color: const Color(0xFF2563EB), label: t.wateryDays),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.summary, required this.onTap});

  final DailySummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final chips = <Widget>[
      if (summary.hasBlood)
        _SmallChip(text: t.blood, color: const Color(0xFFDC2626)),
      if (summary.hasSevereUrgency)
        _SmallChip(text: t.urgency, color: const Color(0xFFD97706)),
      if (summary.hasLooseOrWateryStool)
        _SmallChip(text: t.stoolForm, color: const Color(0xFF2563EB)),
    ];

    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(displayDate(summary.date)),
        subtitle: chips.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(spacing: 6, runSpacing: 6, children: chips),
              ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              summary.toiletCount.toString(),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(t.count, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _SmallChip extends StatelessWidget {
  const _SmallChip({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

Color _barColor(BuildContext context, DailySummary summary) {
  if (summary.hasBlood) {
    return const Color(0xFFDC2626);
  }
  if (summary.hasSevereUrgency) {
    return const Color(0xFFD97706);
  }
  if (summary.hasLooseOrWateryStool) {
    return const Color(0xFF2563EB);
  }
  return Theme.of(context).colorScheme.primary;
}

class DayDetailScreen extends StatefulWidget {
  const DayDetailScreen({required this.date, super.key});

  final DateTime date;

  @override
  State<DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends State<DayDetailScreen> {
  Future<_DayDetail>? _detail;
  bool _loadStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadStarted) {
      _loadStarted = true;
      _detail = _load();
    }
  }

  Future<_DayDetail> _load() async {
    final repo = context.appState.repository;
    final key = dateKey(widget.date);
    final events = await repo.getToiletEventsForDay(key);
    final report = await repo.getDailyReport(key);
    final notes = await repo.getNotesForDay(key);
    return _DayDetail(events: events, report: report, notes: notes);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return Scaffold(
      appBar: AppBar(title: Text(displayDate(widget.date))),
      body: SafeArea(
        child: FutureBuilder<_DayDetail>(
          future: _detail,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return EmptyState(
                text: t.loadingFailed,
                icon: Icons.error_outline,
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final detail = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Section(
                  title: t.bathroomVisits,
                  child: detail.events.isEmpty
                      ? EmptyState(text: t.noVisits)
                      : Column(
                          children: [
                            for (final event in detail.events)
                              _EventCard(event: event),
                          ],
                        ),
                ),
                const SizedBox(height: 20),
                Section(
                  title: t.dailyReport,
                  child: detail.report == null
                      ? EmptyState(text: t.noReport)
                      : _ReportCard(report: detail.report!),
                ),
                const SizedBox(height: 20),
                Section(
                  title: t.dayNotes,
                  child: detail.notes.isEmpty
                      ? EmptyState(text: t.noNotes)
                      : Column(
                          children: [
                            for (final note in detail.notes)
                              _NoteCard(note: note),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final ToiletEvent event;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final rows = [
      (t.whatHappened, t.eventType(event.eventType)),
      if (event.bristolType != null)
        (t.stoolForm, t.bristolShort(event.bristolType)),
      (t.blood, t.bloodLevel(event.bloodLevel)),
      (t.mucus, t.mucusLevel(event.mucusLevel)),
      (t.urgency, t.urgencyLevel(event.urgencyLevel)),
      (t.pain, t.severityLevel(event.painLevel)),
      (t.incompleteEmptying, event.incompleteEmptying ? t.yes : t.no),
      (t.volume, t.volumeLevel(event.volumeLevel)),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayTime(event.occurredAt),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            for (final row in rows) _KeyValue(label: row.$1, value: row.$2),
            if (event.comment.isNotEmpty) ...[
              const Divider(height: 22),
              Text(event.comment),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final DailyReport report;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _KeyValue(
              label: t.wellbeing,
              value: t.wellbeingLevel(report.wellbeing),
            ),
            _KeyValue(label: t.fatigue, value: t.severityLevel(report.fatigue)),
            _KeyValue(
              label: t.abdominalPain,
              value: t.severityLevel(report.abdominalPain),
            ),
            _KeyValue(label: t.sleep, value: t.sleepQuality(report.sleep)),
            _KeyValue(label: t.stress, value: t.stressLevel(report.stress)),
            if (report.comment.isNotEmpty) ...[
              const Divider(height: 22),
              Text(report.comment),
            ],
          ],
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note});

  final DayNote note;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              displayTime(note.occurredAt),
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 6),
            Text(note.text),
          ],
        ),
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _DayDetail {
  const _DayDetail({
    required this.events,
    required this.report,
    required this.notes,
  });

  final List<ToiletEvent> events;
  final DailyReport? report;
  final List<DayNote> notes;
}
