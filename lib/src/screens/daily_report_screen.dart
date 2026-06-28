import 'package:flutter/material.dart';

import '../app.dart';
import '../models/models.dart';
import '../widgets/section.dart';

class DailyReportScreen extends StatefulWidget {
  const DailyReportScreen({super.key});

  @override
  State<DailyReportScreen> createState() => _DailyReportScreenState();
}

class _DailyReportScreenState extends State<DailyReportScreen> {
  late final DateTime _openedAt;
  final _commentController = TextEditingController();

  WellbeingLevel _wellbeing = WellbeingLevel.veryGood;
  SeverityLevel _fatigue = SeverityLevel.none;
  SeverityLevel _abdominalPain = SeverityLevel.none;
  SleepQuality _sleep = SleepQuality.average;
  StressLevel _stress = StressLevel.medium;
  bool _loading = true;
  bool _loadStarted = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _openedAt = DateTime.now();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadStarted) {
      _loadStarted = true;
      _loadExisting();
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    final repository = context.appState.repository;
    try {
      final report = await repository.getDailyReport(dateKey(_openedAt));
      if (!mounted) {
        return;
      }
      if (report != null) {
        _wellbeing = report.wellbeing;
        _fatigue = report.fatigue;
        _abdominalPain = report.abdominalPain;
        _sleep = report.sleep;
        _stress = report.stress;
        _commentController.text = report.comment;
      }
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
        _loadError = context.t.loadingFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return Scaffold(
      appBar: AppBar(title: Text(t.addDailyReport)),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _loadError != null
            ? Center(child: Text(_loadError!))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(Icons.today_outlined),
                          const SizedBox(width: 12),
                          Text(
                            displayDate(_openedAt),
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Section(
                    title: t.wellbeing,
                    child: OptionSelector<WellbeingLevel>(
                      value: _wellbeing,
                      options: WellbeingLevel.values,
                      labelFor: t.wellbeingLevel,
                      onChanged: (value) => setState(() => _wellbeing = value),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Section(
                    title: t.fatigue,
                    child: OptionSelector<SeverityLevel>(
                      value: _fatigue,
                      options: SeverityLevel.values,
                      labelFor: t.severityLevel,
                      columns: 2,
                      onChanged: (value) => setState(() => _fatigue = value),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Section(
                    title: t.abdominalPain,
                    child: OptionSelector<SeverityLevel>(
                      value: _abdominalPain,
                      options: SeverityLevel.values,
                      labelFor: t.severityLevel,
                      columns: 2,
                      onChanged: (value) =>
                          setState(() => _abdominalPain = value),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Section(
                    title: t.sleep,
                    child: OptionSelector<SleepQuality>(
                      value: _sleep,
                      options: SleepQuality.values,
                      labelFor: t.sleepQuality,
                      columns: 3,
                      onChanged: (value) => setState(() => _sleep = value),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Section(
                    title: t.stress,
                    child: OptionSelector<StressLevel>(
                      value: _stress,
                      options: StressLevel.values,
                      labelFor: t.stressLevel,
                      columns: 3,
                      onChanged: (value) => setState(() => _stress = value),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _commentController,
                    minLines: 2,
                    maxLines: 5,
                    decoration: InputDecoration(labelText: t.commentOptional),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check),
                    label: Text(t.save),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _save() async {
    final state = context.appState;
    final report = DailyReport(
      reportDate: _openedAt,
      createdAt: DateTime.now(),
      wellbeing: _wellbeing,
      fatigue: _fatigue,
      abdominalPain: _abdominalPain,
      sleep: _sleep,
      stress: _stress,
      comment: _commentController.text.trim(),
    );

    await state.repository.upsertDailyReport(report);
    state.dataChanged();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.t.saved)));
    Navigator.of(context).pop();
  }
}
