import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import 'data/repository.dart';
import 'data/settings_store.dart';
import 'i18n/strings.dart';
import 'screens/home_screen.dart';

class IbdJournalApp extends StatefulWidget {
  const IbdJournalApp({
    required this.repository,
    required this.settingsStore,
    required this.initialSettings,
    super.key,
  });

  final AppRepository repository;
  final SettingsStore settingsStore;
  final AppSettings initialSettings;

  @override
  State<IbdJournalApp> createState() => _IbdJournalAppState();
}

class _IbdJournalAppState extends State<IbdJournalApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppState(
      repository: widget.repository,
      settingsStore: widget.settingsStore,
      settings: widget.initialSettings,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'IBD Journal',
            theme: _theme(),
            home: LockGate(appState: _state, child: const HomeScreen()),
          );
        },
      ),
    );
  }

  ThemeData _theme() {
    const primary = Color(0xFF0F766E);
    const secondary = Color(0xFFB45309);
    const tertiary = Color(0xFF2563EB);

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: secondary,
        tertiary: tertiary,
        surface: const Color(0xFFFAFAF7),
      ),
      scaffoldBackgroundColor: const Color(0xFFFAFAF7),
      cardTheme: const CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          side: BorderSide(color: Color(0xFFE4E4DF)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFFAFAF7),
        surfaceTintColor: Color(0xFFFAFAF7),
        centerTitle: false,
      ),
    );
  }
}

class AppState extends ChangeNotifier {
  AppState({
    required this.repository,
    required this.settingsStore,
    required AppSettings settings,
  }) : _settings = settings;

  final AppRepository repository;
  final SettingsStore settingsStore;

  AppSettings _settings;
  AppSettings get settings => _settings;

  AppStrings get strings => AppStrings(_settings.interfaceLanguage);
  AppStrings get reportStrings => AppStrings(_settings.reportLanguage);

  Future<void> setInterfaceLanguage(AppLanguage language) async {
    _settings = _settings.copyWith(interfaceLanguage: language);
    await settingsStore.save(_settings);
    notifyListeners();
  }

  Future<void> setReportLanguage(AppLanguage language) async {
    _settings = _settings.copyWith(reportLanguage: language);
    await settingsStore.save(_settings);
    notifyListeners();
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    _settings = _settings.copyWith(appLockEnabled: enabled);
    await settingsStore.save(_settings);
    notifyListeners();
  }

  void dataChanged() {
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({required AppState state, required super.child, super.key})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    if (scope == null || scope.notifier == null) {
      throw StateError('AppScope was not found in the widget tree.');
    }
    return scope.notifier!;
  }
}

extension AppContext on BuildContext {
  AppState get appState => AppScope.of(this);
  AppStrings get t => appState.strings;
}

class LockGate extends StatefulWidget {
  const LockGate({required this.appState, required this.child, super.key});

  final AppState appState;
  final Widget child;

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> {
  bool _unlocked = false;
  bool _authenticating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (!widget.appState.settings.appLockEnabled) {
      _unlocked = true;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
    }
  }

  @override
  void didUpdateWidget(covariant LockGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    final enabled = widget.appState.settings.appLockEnabled;
    if (!enabled && !_unlocked) {
      setState(() => _unlocked = true);
    }
    if (enabled && oldWidget.appState.settings.appLockEnabled != enabled) {
      setState(() => _unlocked = false);
      WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
    }
  }

  Future<void> _authenticate() async {
    if (_authenticating) {
      return;
    }
    setState(() {
      _authenticating = true;
      _error = null;
    });

    try {
      final auth = LocalAuthentication();
      final ok = await auth.authenticate(
        localizedReason: widget.appState.strings.authReason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _unlocked = ok;
        _authenticating = false;
        _error = ok ? null : widget.appState.strings.authFailed;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _authenticating = false;
        _error = widget.appState.strings.authUnavailable;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_unlocked) {
      return widget.child;
    }

    final t = widget.appState.strings;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline, size: 56),
                  const SizedBox(height: 20),
                  Text(
                    t.appLocked,
                    style: Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _authenticating ? null : _authenticate,
                    icon: const Icon(Icons.fingerprint),
                    label: Text(t.unlock),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
