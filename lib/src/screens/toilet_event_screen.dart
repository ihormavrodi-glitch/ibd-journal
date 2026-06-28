import 'package:flutter/material.dart';

import '../app.dart';
import '../models/models.dart';
import '../widgets/section.dart';

class ToiletEventScreen extends StatefulWidget {
  const ToiletEventScreen({super.key});

  @override
  State<ToiletEventScreen> createState() => _ToiletEventScreenState();
}

class _ToiletEventScreenState extends State<ToiletEventScreen> {
  late final DateTime _occurredAt;
  final _commentController = TextEditingController();

  EventType _eventType = EventType.stool;
  int _bristolType = 4;
  BloodLevel _bloodLevel = BloodLevel.none;
  MucusLevel _mucusLevel = MucusLevel.none;
  UrgencyLevel _urgencyLevel = UrgencyLevel.none;
  SeverityLevel _painLevel = SeverityLevel.none;
  bool _incompleteEmptying = false;
  VolumeLevel _volumeLevel = VolumeLevel.usual;

  @override
  void initState() {
    super.initState();
    _occurredAt = DateTime.now();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;

    return Scaffold(
      appBar: AppBar(title: Text(t.addToiletEvent)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            _TimeCard(time: _occurredAt),
            const SizedBox(height: 20),
            Section(
              title: t.whatHappened,
              child: OptionSelector<EventType>(
                value: _eventType,
                options: EventType.values,
                labelFor: t.eventType,
                onChanged: (value) => setState(() => _eventType = value),
              ),
            ),
            if (_eventType == EventType.stool) ...[
              const SizedBox(height: 20),
              Section(
                title: t.stoolForm,
                child: OptionSelector<int>(
                  value: _bristolType,
                  options: const [1, 2, 3, 4, 5, 6, 7],
                  labelFor: t.bristol,
                  onChanged: (value) => setState(() => _bristolType = value),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Section(
              title: t.blood,
              child: OptionSelector<BloodLevel>(
                value: _bloodLevel,
                options: BloodLevel.values,
                labelFor: t.bloodLevel,
                onChanged: (value) => setState(() => _bloodLevel = value),
              ),
            ),
            const SizedBox(height: 20),
            Section(
              title: t.mucus,
              child: OptionSelector<MucusLevel>(
                value: _mucusLevel,
                options: MucusLevel.values,
                labelFor: t.mucusLevel,
                onChanged: (value) => setState(() => _mucusLevel = value),
              ),
            ),
            const SizedBox(height: 20),
            Section(
              title: t.urgency,
              child: OptionSelector<UrgencyLevel>(
                value: _urgencyLevel,
                options: UrgencyLevel.values,
                labelFor: t.urgencyLevel,
                onChanged: (value) => setState(() => _urgencyLevel = value),
              ),
            ),
            const SizedBox(height: 20),
            Section(
              title: t.pain,
              child: OptionSelector<SeverityLevel>(
                value: _painLevel,
                options: SeverityLevel.values,
                labelFor: t.severityLevel,
                columns: 2,
                onChanged: (value) => setState(() => _painLevel = value),
              ),
            ),
            const SizedBox(height: 20),
            Section(
              title: t.incompleteEmptying,
              child: SwitchListTile.adaptive(
                value: _incompleteEmptying,
                contentPadding: EdgeInsets.zero,
                title: Text(_incompleteEmptying ? t.yes : t.no),
                onChanged: (value) =>
                    setState(() => _incompleteEmptying = value),
              ),
            ),
            const SizedBox(height: 20),
            Section(
              title: t.volume,
              child: OptionSelector<VolumeLevel>(
                value: _volumeLevel,
                options: VolumeLevel.values,
                labelFor: t.volumeLevel,
                columns: 2,
                onChanged: (value) => setState(() => _volumeLevel = value),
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
    final event = ToiletEvent(
      occurredAt: _occurredAt,
      eventType: _eventType,
      bristolType: _eventType == EventType.stool ? _bristolType : null,
      bloodLevel: _eventType == EventType.bloodOnly
          ? BloodLevel.bloodOnly
          : _bloodLevel,
      mucusLevel: _mucusLevel,
      urgencyLevel: _urgencyLevel,
      painLevel: _painLevel,
      incompleteEmptying: _incompleteEmptying,
      volumeLevel: _volumeLevel,
      comment: _commentController.text.trim(),
    );

    await state.repository.insertToiletEvent(event);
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

class _TimeCard extends StatelessWidget {
  const _TimeCard({required this.time});

  final DateTime time;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.schedule_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.t.eventTime,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${displayDate(time)} · ${displayTime(time)}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
