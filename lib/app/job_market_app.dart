import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/opportunities/data/sample_job_repository.dart';
import '../features/opportunities/presentation/dashboard_page.dart';
import 'job_market_theme.dart';

class JobMarketApp extends StatefulWidget {
  const JobMarketApp({super.key});

  @override
  State<JobMarketApp> createState() => _JobMarketAppState();
}

class _JobMarketAppState extends State<JobMarketApp> {
  static const _themeKey = 'opportunity_radar_theme_mode';

  final _repository = SampleJobRepository();
  final _preferences = SharedPreferencesAsync();
  late final Future<void> _startup = _loadLocalData();
  ThemeMode _themeMode = ThemeMode.system;

  Future<void> _loadLocalData() async {
    await _repository.loadSavedRefreshes();
    final savedTheme = await _preferences.getString(_themeKey);
    _themeMode = switch (savedTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _preferences.setString(_themeKey, value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Opportunity Radar',
      debugShowCheckedModeBanner: false,
      theme: JobMarketTheme.light,
      darkTheme: JobMarketTheme.dark,
      themeMode: _themeMode,
      // Repainting a full canvas through a color tween is expensive on software
      // rendering and can temporarily mix foreground/background contrast pairs.
      themeAnimationStyle: AnimationStyle.noAnimation,
      home: FutureBuilder<void>(
        future: _startup,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const _StartupScreen();
          }
          return DashboardPage(
            repository: _repository,
            themeMode: _themeMode,
            onThemeModeChanged: _setThemeMode,
          );
        },
      ),
    );
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Loading your saved SEEK snapshots…',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
