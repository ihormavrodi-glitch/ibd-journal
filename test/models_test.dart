import 'package:flutter_test/flutter_test.dart';
import 'package:ibd_journal/src/models/models.dart';

void main() {
  test('enum codes round-trip for stored values', () {
    expect(EventType.fromCode(EventType.mucusOnly.code), EventType.mucusOnly);
    expect(BloodLevel.fromCode(BloodLevel.traces.code), BloodLevel.traces);
    expect(
      UrgencyLevel.fromCode(UrgencyLevel.accident.code),
      UrgencyLevel.accident,
    );
    expect(
      SeverityLevel.fromCode(SeverityLevel.severe.code),
      SeverityLevel.severe,
    );
  });

  test('toilet event serializes stable database codes', () {
    final event = ToiletEvent(
      occurredAt: DateTime(2026, 6, 7, 8, 30),
      eventType: EventType.stool,
      bristolType: 6,
      bloodLevel: BloodLevel.visible,
      mucusLevel: MucusLevel.noticeable,
      urgencyLevel: UrgencyLevel.barelyMadeIt,
      painLevel: SeverityLevel.none,
      incompleteEmptying: true,
      volumeLevel: VolumeLevel.usual,
      comment: 'sample',
    );

    final json = event.toJson();

    expect(json['date_key'], '2026-06-07');
    expect(json['event_type'], 'stool');
    expect(json['bristol_type'], 6);
    expect(json['blood_level'], 'visible');
    expect(json['urgency_level'], 'barely_made_it');
    expect(json['incomplete_emptying'], true);
  });
}
