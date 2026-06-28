import 'package:intl/intl.dart';

enum EventType {
  stool('stool'),
  mucusOnly('mucus_only'),
  bloodOnly('blood_only'),
  gas('gas'),
  urgeOnly('urge_only');

  const EventType(this.code);
  final String code;

  static EventType fromCode(String code) => EventType.values.firstWhere(
    (value) => value.code == code,
    orElse: () => EventType.stool,
  );
}

enum BloodLevel {
  none('none', 0),
  traces('traces', 1),
  visible('visible', 2),
  bloodOnly('blood_only', 3);

  const BloodLevel(this.code, this.score);
  final String code;
  final int score;

  static BloodLevel fromCode(String code) => BloodLevel.values.firstWhere(
    (value) => value.code == code,
    orElse: () => BloodLevel.none,
  );
}

enum MucusLevel {
  none('none', 0),
  little('little', 1),
  noticeable('noticeable', 2),
  much('much', 3);

  const MucusLevel(this.code, this.score);
  final String code;
  final int score;

  static MucusLevel fromCode(String code) => MucusLevel.values.firstWhere(
    (value) => value.code == code,
    orElse: () => MucusLevel.none,
  );
}

enum UrgencyLevel {
  none('none', 0),
  hurry('hurry', 1),
  barelyMadeIt('barely_made_it', 2),
  accident('accident', 3);

  const UrgencyLevel(this.code, this.score);
  final String code;
  final int score;

  static UrgencyLevel fromCode(String code) => UrgencyLevel.values.firstWhere(
    (value) => value.code == code,
    orElse: () => UrgencyLevel.none,
  );
}

enum SeverityLevel {
  none('none', 0),
  mild('mild', 1),
  moderate('moderate', 2),
  severe('severe', 3);

  const SeverityLevel(this.code, this.score);
  final String code;
  final int score;

  static SeverityLevel fromCode(String code) => SeverityLevel.values.firstWhere(
    (value) => value.code == code,
    orElse: () => SeverityLevel.none,
  );
}

enum VolumeLevel {
  verySmall('very_small'),
  small('small'),
  usual('usual'),
  large('large');

  const VolumeLevel(this.code);
  final String code;

  static VolumeLevel fromCode(String code) => VolumeLevel.values.firstWhere(
    (value) => value.code == code,
    orElse: () => VolumeLevel.usual,
  );
}

enum WellbeingLevel {
  veryGood('very_good', 0),
  slightlyWorse('slightly_worse', 1),
  bad('bad', 2),
  veryBad('very_bad', 3),
  awful('awful', 4);

  const WellbeingLevel(this.code, this.score);
  final String code;
  final int score;

  static WellbeingLevel fromCode(String code) =>
      WellbeingLevel.values.firstWhere(
        (value) => value.code == code,
        orElse: () => WellbeingLevel.veryGood,
      );
}

enum SleepQuality {
  good('good', 0),
  average('average', 1),
  poor('poor', 2);

  const SleepQuality(this.code, this.score);
  final String code;
  final int score;

  static SleepQuality fromCode(String code) => SleepQuality.values.firstWhere(
    (value) => value.code == code,
    orElse: () => SleepQuality.average,
  );
}

enum StressLevel {
  low('low', 0),
  medium('medium', 1),
  high('high', 2);

  const StressLevel(this.code, this.score);
  final String code;
  final int score;

  static StressLevel fromCode(String code) => StressLevel.values.firstWhere(
    (value) => value.code == code,
    orElse: () => StressLevel.medium,
  );
}

String dateKey(DateTime value) => DateFormat('yyyy-MM-dd').format(value);
String displayDate(DateTime value) => DateFormat('MMM d, yyyy').format(value);
String displayTime(DateTime value) => DateFormat('HH:mm').format(value);

class ToiletEvent {
  const ToiletEvent({
    this.id,
    required this.occurredAt,
    required this.eventType,
    required this.bristolType,
    required this.bloodLevel,
    required this.mucusLevel,
    required this.urgencyLevel,
    required this.painLevel,
    required this.incompleteEmptying,
    required this.volumeLevel,
    required this.comment,
  });

  final int? id;
  final DateTime occurredAt;
  final EventType eventType;
  final int? bristolType;
  final BloodLevel bloodLevel;
  final MucusLevel mucusLevel;
  final UrgencyLevel urgencyLevel;
  final SeverityLevel painLevel;
  final bool incompleteEmptying;
  final VolumeLevel volumeLevel;
  final String comment;

  String get dayKey => dateKey(occurredAt);

  Map<String, Object?> toDb() {
    return {
      'id': id,
      'occurred_at': occurredAt.toIso8601String(),
      'date_key': dayKey,
      'event_type': eventType.code,
      'bristol_type': bristolType,
      'blood_level': bloodLevel.code,
      'mucus_level': mucusLevel.code,
      'urgency_level': urgencyLevel.code,
      'pain_level': painLevel.code,
      'incomplete_emptying': incompleteEmptying ? 1 : 0,
      'volume_level': volumeLevel.code,
      'comment': comment,
    };
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'occurred_at': occurredAt.toIso8601String(),
      'date_key': dayKey,
      'event_type': eventType.code,
      'bristol_type': bristolType,
      'blood_level': bloodLevel.code,
      'mucus_level': mucusLevel.code,
      'urgency_level': urgencyLevel.code,
      'pain_level': painLevel.code,
      'incomplete_emptying': incompleteEmptying,
      'volume_level': volumeLevel.code,
      'comment': comment,
    };
  }

  static ToiletEvent fromDb(Map<String, Object?> row) {
    return ToiletEvent(
      id: row['id'] as int?,
      occurredAt: DateTime.parse(row['occurred_at'] as String),
      eventType: EventType.fromCode(row['event_type'] as String),
      bristolType: row['bristol_type'] as int?,
      bloodLevel: BloodLevel.fromCode(row['blood_level'] as String),
      mucusLevel: MucusLevel.fromCode(row['mucus_level'] as String),
      urgencyLevel: UrgencyLevel.fromCode(row['urgency_level'] as String),
      painLevel: SeverityLevel.fromCode(row['pain_level'] as String),
      incompleteEmptying: (row['incomplete_emptying'] as int) == 1,
      volumeLevel: VolumeLevel.fromCode(row['volume_level'] as String),
      comment: row['comment'] as String? ?? '',
    );
  }
}

class DailyReport {
  const DailyReport({
    this.id,
    required this.reportDate,
    required this.createdAt,
    required this.wellbeing,
    required this.fatigue,
    required this.abdominalPain,
    required this.sleep,
    required this.stress,
    required this.comment,
  });

  final int? id;
  final DateTime reportDate;
  final DateTime createdAt;
  final WellbeingLevel wellbeing;
  final SeverityLevel fatigue;
  final SeverityLevel abdominalPain;
  final SleepQuality sleep;
  final StressLevel stress;
  final String comment;

  String get dayKey => dateKey(reportDate);

  Map<String, Object?> toDb() {
    return {
      'id': id,
      'date_key': dayKey,
      'created_at': createdAt.toIso8601String(),
      'wellbeing': wellbeing.code,
      'fatigue': fatigue.code,
      'abdominal_pain': abdominalPain.code,
      'sleep': sleep.code,
      'stress': stress.code,
      'comment': comment,
    };
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'date_key': dayKey,
      'created_at': createdAt.toIso8601String(),
      'wellbeing': wellbeing.code,
      'fatigue': fatigue.code,
      'abdominal_pain': abdominalPain.code,
      'sleep': sleep.code,
      'stress': stress.code,
      'comment': comment,
    };
  }

  static DailyReport fromDb(Map<String, Object?> row) {
    return DailyReport(
      id: row['id'] as int?,
      reportDate: DateTime.parse(row['date_key'] as String),
      createdAt: DateTime.parse(row['created_at'] as String),
      wellbeing: WellbeingLevel.fromCode(row['wellbeing'] as String),
      fatigue: SeverityLevel.fromCode(row['fatigue'] as String),
      abdominalPain: SeverityLevel.fromCode(row['abdominal_pain'] as String),
      sleep: SleepQuality.fromCode(row['sleep'] as String),
      stress: StressLevel.fromCode(row['stress'] as String),
      comment: row['comment'] as String? ?? '',
    );
  }
}

class DayNote {
  const DayNote({this.id, required this.occurredAt, required this.text});

  final int? id;
  final DateTime occurredAt;
  final String text;

  String get dayKey => dateKey(occurredAt);

  Map<String, Object?> toDb() {
    return {
      'id': id,
      'occurred_at': occurredAt.toIso8601String(),
      'date_key': dayKey,
      'text': text,
    };
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'occurred_at': occurredAt.toIso8601String(),
      'date_key': dayKey,
      'text': text,
    };
  }

  static DayNote fromDb(Map<String, Object?> row) {
    return DayNote(
      id: row['id'] as int?,
      occurredAt: DateTime.parse(row['occurred_at'] as String),
      text: row['text'] as String? ?? '',
    );
  }
}

class DailySummary {
  const DailySummary({
    required this.date,
    required this.toiletCount,
    required this.hasBlood,
    required this.hasSevereUrgency,
    required this.hasLooseOrWateryStool,
    required this.worstBlood,
    required this.worstUrgency,
    required this.dominantBristolType,
    this.report,
  });

  final DateTime date;
  final int toiletCount;
  final bool hasBlood;
  final bool hasSevereUrgency;
  final bool hasLooseOrWateryStool;
  final BloodLevel worstBlood;
  final UrgencyLevel worstUrgency;
  final int? dominantBristolType;
  final DailyReport? report;

  String get dayKey => dateKey(date);
}
