import '../models/models.dart';

enum AppLanguage {
  en('en', 'English'),
  uk('uk', 'Українська'),
  ru('ru', 'Русский');

  const AppLanguage(this.code, this.nativeName);

  final String code;
  final String nativeName;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (language) => language.code == code,
      orElse: () => AppLanguage.en,
    );
  }
}

class AppStrings {
  AppStrings(this.language);

  final AppLanguage language;

  bool get isUk => language == AppLanguage.uk;
  bool get isRu => language == AppLanguage.ru;

  String _t({required String en, required String uk, required String ru}) {
    return switch (language) {
      AppLanguage.en => en,
      AppLanguage.uk => uk,
      AppLanguage.ru => ru,
    };
  }

  String get appName => 'IBD Journal';
  String get appSubtitle => _t(
    en: "Free Crohn's & Colitis symptom journal",
    uk: 'Безкоштовний журнал симптомів ВЗК',
    ru: 'Бесплатный журнал симптомов ВЗК',
  );
  String get addToiletEvent => _t(
    en: 'Add bathroom visit',
    uk: 'Додати похід у туалет',
    ru: 'Добавить поход в туалет',
  );
  String get addDailyReport => _t(
    en: 'Add daily report',
    uk: 'Додати щоденний звіт',
    ru: 'Добавить дневной отчёт',
  );
  String get addDayNote =>
      _t(en: 'Add day note', uk: 'Додати коментар', ru: 'Добавить комментарий');
  String get history =>
      _t(en: 'Chart / History', uk: 'Графік / Історія', ru: 'График / История');
  String get export => _t(en: 'Export', uk: 'Експорт', ru: 'Экспорт');
  String get settings =>
      _t(en: 'Settings', uk: 'Налаштування', ru: 'Настройки');
  String get save => _t(en: 'Save', uk: 'Зберегти', ru: 'Сохранить');
  String get cancel => _t(en: 'Cancel', uk: 'Скасувати', ru: 'Отмена');
  String get commentOptional => _t(
    en: 'Comment (optional)',
    uk: "Коментар (необов'язково)",
    ru: 'Комментарий (необязательно)',
  );
  String get note => _t(en: 'Note', uk: 'Коментар', ru: 'Комментарий');
  String get eventTime =>
      _t(en: 'Entry time', uk: 'Час запису', ru: 'Время записи');
  String get today => _t(en: 'Today', uk: 'Сьогодні', ru: 'Сегодня');
  String get noDataYet =>
      _t(en: 'No data yet', uk: 'Даних поки немає', ru: 'Данных пока нет');
  String get loadingFailed => _t(
    en: 'Could not load data',
    uk: 'Не вдалося завантажити дані',
    ru: 'Не удалось загрузить данные',
  );
  String get saved => _t(en: 'Saved', uk: 'Збережено', ru: 'Сохранено');
  String get date => _t(en: 'Date', uk: 'Дата', ru: 'Дата');
  String get time => _t(en: 'Time', uk: 'Час', ru: 'Время');
  String get count => _t(en: 'Count', uk: 'Кількість', ru: 'Количество');
  String get details => _t(en: 'Details', uk: 'Деталі', ru: 'Детали');
  String get dailyReport =>
      _t(en: 'Daily report', uk: 'Щоденний звіт', ru: 'Дневной отчёт');
  String get bathroomVisits =>
      _t(en: 'Bathroom visits', uk: 'Походи у туалет', ru: 'Походы в туалет');
  String get dayNotes =>
      _t(en: 'Day notes', uk: 'Коментарі дня', ru: 'Комментарии дня');
  String get reportLanguage =>
      _t(en: 'Report language', uk: 'Мова звіту', ru: 'Язык отчёта');
  String get interfaceLanguage => _t(
    en: 'Interface language',
    uk: 'Мова інтерфейсу',
    ru: 'Язык интерфейса',
  );
  String get appLock =>
      _t(en: 'App lock', uk: 'Захист застосунку', ru: 'Защита приложения');
  String get appLockDescription => _t(
    en: 'Require device unlock when opening the app',
    uk: 'Вимагати системне розблокування під час відкриття',
    ru: 'Требовать системную разблокировку при входе',
  );
  String get authReason => _t(
    en: 'Unlock IBD Journal',
    uk: 'Розблокуйте IBD Journal',
    ru: 'Разблокируйте IBD Journal',
  );
  String get authFailed => _t(
    en: 'Authentication failed.',
    uk: 'Перевірку не пройдено.',
    ru: 'Проверка не пройдена.',
  );
  String get authUnavailable => _t(
    en: 'Device authentication is unavailable.',
    uk: 'Системна перевірка недоступна.',
    ru: 'Системная защита недоступна.',
  );
  String get appLocked => _t(
    en: 'The app is locked',
    uk: 'Застосунок захищено',
    ru: 'Приложение защищено',
  );
  String get unlock =>
      _t(en: 'Unlock', uk: 'Розблокувати', ru: 'Разблокировать');
  String get enableLockFirst => _t(
    en: 'Authenticate first to enable app lock.',
    uk: 'Спочатку підтвердьте особу, щоб увімкнути захист.',
    ru: 'Сначала подтвердите личность, чтобы включить защиту.',
  );
  String get exportPdf =>
      _t(en: 'Doctor PDF', uk: 'PDF для лікаря', ru: 'PDF для врача');
  String get exportCsv => _t(en: 'CSV files', uk: 'CSV файли', ru: 'CSV файлы');
  String get exportJson =>
      _t(en: 'JSON database', uk: 'JSON база', ru: 'JSON база');
  String get exported => _t(
    en: 'Export is ready to share',
    uk: 'Файл готовий до надсилання',
    ru: 'Файл готов к отправке',
  );
  String get exportFailed => _t(
    en: 'Export failed',
    uk: 'Не вдалося створити експорт',
    ru: 'Не удалось создать экспорт',
  );
  String get bowelMovementsPerDay => _t(
    en: 'Bathroom visits per day',
    uk: 'Кількість походів у туалет за днями',
    ru: 'Количество походов в туалет по дням',
  );
  String get bloodDays =>
      _t(en: 'Blood days', uk: 'Дні з кровʼю', ru: 'Дни с кровью');
  String get urgentDays => _t(
    en: 'Severe urgency days',
    uk: 'Дні з сильною терміновістю',
    ru: 'Дни с сильной срочностью',
  );
  String get wateryDays => _t(
    en: 'Loose/watery stool days',
    uk: 'Дні з рідким стулом',
    ru: 'Дни с жидким стулом',
  );
  String get observationDays => _t(
    en: 'Observation days',
    uk: 'Днів спостереження',
    ru: 'Дней наблюдения',
  );
  String get averagePerDay =>
      _t(en: 'Average per day', uk: 'Середнє за день', ru: 'Среднее в день');
  String get maximumPerDay =>
      _t(en: 'Maximum per day', uk: 'Максимум за день', ru: 'Максимум в день');
  String get totalVisits =>
      _t(en: 'Total visits', uk: 'Усього записів', ru: 'Всего записей');
  String get noReport => _t(
    en: 'No daily report',
    uk: 'Щоденний звіт не заповнено',
    ru: 'Дневной отчёт не заполнен',
  );
  String get noNotes =>
      _t(en: 'No notes', uk: 'Коментарів немає', ru: 'Комментариев нет');
  String get noVisits => _t(
    en: 'No bathroom visits',
    uk: 'Записів про походи немає',
    ru: 'Записей о походах нет',
  );
  String get selectLanguage =>
      _t(en: 'Choose language', uk: 'Оберіть мову', ru: 'Выберите язык');
  String get whatHappened =>
      _t(en: 'What happened?', uk: 'Що було?', ru: 'Что было?');
  String get stoolForm =>
      _t(en: 'Stool form', uk: 'Форма стулу', ru: 'Форма стула');
  String get blood => _t(en: 'Blood', uk: 'Кров', ru: 'Кровь');
  String get mucus => _t(en: 'Mucus', uk: 'Слиз', ru: 'Слизь');
  String get urgency => _t(en: 'Urgency', uk: 'Терміновість', ru: 'Срочность');
  String get pain =>
      _t(en: 'Pain or cramps', uk: 'Біль або спазми', ru: 'Боль или спазмы');
  String get incompleteEmptying => _t(
    en: 'Incomplete emptying',
    uk: 'Неповне випорожнення',
    ru: 'Неполное опорожнение',
  );
  String get volume => _t(en: 'Volume', uk: 'Обʼєм', ru: 'Объём');
  String get yes => _t(en: 'Yes', uk: 'Так', ru: 'Да');
  String get no => _t(en: 'No', uk: 'Ні', ru: 'Нет');
  String get wellbeing => _t(
    en: 'Overall wellbeing',
    uk: 'Загальне самопочуття',
    ru: 'Общее самочувствие',
  );
  String get fatigue => _t(en: 'Fatigue', uk: 'Втома', ru: 'Усталость');
  String get abdominalPain => _t(
    en: 'Abdominal pain or cramps',
    uk: 'Біль або спазми в животі',
    ru: 'Боль или спазмы в животе',
  );
  String get sleep => _t(en: 'Sleep', uk: 'Сон', ru: 'Сон');
  String get stress => _t(en: 'Stress', uk: 'Стрес', ru: 'Стресс');
  String get openDay =>
      _t(en: 'Open day', uk: 'Відкрити день', ru: 'Открыть день');
  String get reportTitle => _t(
    en: 'IBD Journal Report',
    uk: 'Звіт IBD Journal',
    ru: 'Отчёт IBD Journal',
  );
  String get generatedAt => _t(en: 'Generated', uk: 'Створено', ru: 'Создано');
  String get period => _t(en: 'Period', uk: 'Період', ru: 'Период');
  String get summary => _t(en: 'Summary', uk: 'Підсумок', ru: 'Сводка');
  String get dailyTable =>
      _t(en: 'Daily table', uk: 'Таблиця за днями', ru: 'Таблица по дням');
  String get rawVisitsTable => _t(
    en: 'Detailed bathroom visits',
    uk: 'Детальні записи походів',
    ru: 'Подробные записи',
  );
  String get notesAppendix =>
      _t(en: 'Notes', uk: 'Коментарі', ru: 'Комментарии');
  String get doctorDisclaimer => _t(
    en: 'This is a personal symptom journal, not a medical diagnosis.',
    uk: 'Це особистий журнал симптомів, а не медичний діагноз.',
    ru: 'Это личный журнал симптомов, не медицинское заключение.',
  );

  String eventType(EventType value) {
    return switch (value) {
      EventType.stool => _t(en: 'Stool', uk: 'Стул', ru: 'Стул'),
      EventType.mucusOnly => _t(
        en: 'Mucus only',
        uk: 'Тільки слиз',
        ru: 'Только слизь',
      ),
      EventType.bloodOnly => _t(
        en: 'Blood only',
        uk: 'Тільки кров',
        ru: 'Только кровь',
      ),
      EventType.gas => _t(en: 'Gas', uk: 'Газ', ru: 'Газ'),
      EventType.urgeOnly => _t(
        en: 'Urge, no output',
        uk: 'Позив, але нічого не вийшло',
        ru: 'Позыв, но ничего не вышло',
      ),
    };
  }

  String bristol(int type) {
    return switch (type) {
      1 => _t(
        en: '1 · Hard separate lumps / pellets',
        uk: '1 · Тверді окремі кульки / як горошини',
        ru: '1 · Твёрдые отдельные шарики / как горошины',
      ),
      2 => _t(
        en: '2 · Hard lumpy stool',
        uk: '2 · Твердий грудкуватий стул',
        ru: '2 · Твёрдый комковатый стул',
      ),
      3 => _t(
        en: '3 · Formed but firm or uneven',
        uk: '3 · Оформлений, щільний або нерівний',
        ru: '3 · Оформленный, плотный или неровный',
      ),
      4 => _t(
        en: '4 · Smooth soft, normal',
        uk: '4 · Оформлений мʼякий, нормальний',
        ru: '4 · Оформленный мягкий, нормальный',
      ),
      5 => _t(
        en: '5 · Soft separate pieces',
        uk: '5 · Мʼякі окремі шматочки',
        ru: '5 · Мягкие отдельные кусочки',
      ),
      6 => _t(
        en: '6 · Mushy',
        uk: '6 · Кашоподібний',
        ru: '6 · Кашицеобразный',
      ),
      7 => _t(en: '7 · Watery', uk: '7 · Водянистий', ru: '7 · Водянистый'),
      _ => _t(en: 'Not recorded', uk: 'Не вказано', ru: 'Не указано'),
    };
  }

  String bristolShort(int? type) {
    if (type == null) {
      return _t(en: 'None', uk: 'Немає', ru: 'Нет');
    }
    return 'Bristol $type';
  }

  String bloodLevel(BloodLevel value) {
    return switch (value) {
      BloodLevel.none => _t(en: 'None', uk: 'Немає', ru: 'Нет'),
      BloodLevel.traces => _t(
        en: 'Traces on stool or paper',
        uk: 'Сліди на стулі або папері',
        ru: 'Следы на стуле или бумаге',
      ),
      BloodLevel.visible => _t(
        en: 'Visible blood with stool',
        uk: 'Помітна кров зі стулом',
        ru: 'Заметная кровь со стулом',
      ),
      BloodLevel.bloodOnly => _t(
        en: 'Blood only',
        uk: 'Тільки кров',
        ru: 'Только кровь',
      ),
    };
  }

  String mucusLevel(MucusLevel value) {
    return switch (value) {
      MucusLevel.none => _t(en: 'None', uk: 'Немає', ru: 'Нет'),
      MucusLevel.little => _t(en: 'A little', uk: 'Трохи', ru: 'Немного'),
      MucusLevel.noticeable => _t(
        en: 'Noticeable',
        uk: 'Помітно',
        ru: 'Заметно',
      ),
      MucusLevel.much => _t(en: 'A lot', uk: 'Багато', ru: 'Много'),
    };
  }

  String urgencyLevel(UrgencyLevel value) {
    return switch (value) {
      UrgencyLevel.none => _t(
        en: 'Not urgent',
        uk: 'Не терміново',
        ru: 'Не срочно',
      ),
      UrgencyLevel.hurry => _t(
        en: 'Had to hurry',
        uk: 'Потрібно було поспішити',
        ru: 'Нужно было поторопиться',
      ),
      UrgencyLevel.barelyMadeIt => _t(
        en: 'Barely made it',
        uk: 'Ледь встиг',
        ru: 'Едва успел',
      ),
      UrgencyLevel.accident => _t(
        en: 'Did not make it',
        uk: 'Не встиг',
        ru: 'Не успел',
      ),
    };
  }

  String severityLevel(SeverityLevel value) {
    return switch (value) {
      SeverityLevel.none => _t(en: 'None', uk: 'Немає', ru: 'Нет'),
      SeverityLevel.mild => _t(en: 'Mild', uk: 'Легка', ru: 'Лёгкая'),
      SeverityLevel.moderate => _t(
        en: 'Moderate',
        uk: 'Середня',
        ru: 'Средняя',
      ),
      SeverityLevel.severe => _t(en: 'Severe', uk: 'Сильна', ru: 'Сильная'),
    };
  }

  String volumeLevel(VolumeLevel value) {
    return switch (value) {
      VolumeLevel.verySmall => _t(
        en: 'Very small',
        uk: 'Дуже мало',
        ru: 'Очень мало',
      ),
      VolumeLevel.small => _t(en: 'Small', uk: 'Мало', ru: 'Мало'),
      VolumeLevel.usual => _t(en: 'Usual', uk: 'Звичайно', ru: 'Обычно'),
      VolumeLevel.large => _t(en: 'Large', uk: 'Багато', ru: 'Много'),
    };
  }

  String wellbeingLevel(WellbeingLevel value) {
    return switch (value) {
      WellbeingLevel.veryGood => _t(
        en: 'Very good',
        uk: 'Дуже добре',
        ru: 'Очень хорошо',
      ),
      WellbeingLevel.slightlyWorse => _t(
        en: 'Slightly worse than usual',
        uk: 'Трохи гірше, ніж зазвичай',
        ru: 'Чуть хуже обычного',
      ),
      WellbeingLevel.bad => _t(en: 'Bad', uk: 'Погано', ru: 'Плохо'),
      WellbeingLevel.veryBad => _t(
        en: 'Very bad',
        uk: 'Дуже погано',
        ru: 'Очень плохо',
      ),
      WellbeingLevel.awful => _t(en: 'Awful', uk: 'Жахливо', ru: 'Ужасно'),
    };
  }

  String sleepQuality(SleepQuality value) {
    return switch (value) {
      SleepQuality.good => _t(en: 'Good', uk: 'Добрий', ru: 'Хороший'),
      SleepQuality.average => _t(en: 'Average', uk: 'Середній', ru: 'Средний'),
      SleepQuality.poor => _t(en: 'Poor', uk: 'Поганий', ru: 'Плохой'),
    };
  }

  String stressLevel(StressLevel value) {
    return switch (value) {
      StressLevel.low => _t(en: 'Low', uk: 'Низький', ru: 'Низкий'),
      StressLevel.medium => _t(en: 'Medium', uk: 'Середній', ru: 'Средний'),
      StressLevel.high => _t(en: 'High', uk: 'Високий', ru: 'Высокий'),
    };
  }
}
