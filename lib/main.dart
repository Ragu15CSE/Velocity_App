import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme/app_colors.dart';
import 'services/live_score_provider.dart';
import 'widgets/voltage_splash_overlay.dart';
import 'main_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.surface,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const VoltageCricketApp());
}

class VoltageCricketApp extends StatefulWidget {
  final LiveScoreProvider? scoreProvider;

  const VoltageCricketApp({super.key, this.scoreProvider});

  @override
  State<VoltageCricketApp> createState() => _VoltageCricketAppState();
}

class _VoltageCricketAppState extends State<VoltageCricketApp> {
  late final LiveScoreProvider _scoreProvider;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _scoreProvider = widget.scoreProvider ?? LiveScoreProvider(autoStart: true);
  }

  @override
  void dispose() {
    if (widget.scoreProvider == null) {
      _scoreProvider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LiveScoreScope(
      provider: _scoreProvider,
      child: MaterialApp(
        title: 'Voltage Cricket',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.surface,
          primaryColor: AppColors.primaryContainer,
          canvasColor: AppColors.surface,
          cardColor: AppColors.surfaceContainer,
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primaryContainer,
            secondary: AppColors.secondary,
            surface: AppColors.surface,
            error: AppColors.errorContainer,
            onPrimary: AppColors.onPrimaryContainer,
            onSecondary: AppColors.onSecondary,
            onSurface: AppColors.onSurface,
          ),
          dividerColor: AppColors.outlineVariant,
          useMaterial3: true,
        ),
        home: Stack(
          children: [
            const MainScreen(),
            if (_showSplash)
              VoltageSplashOverlay(
                onCompleted: () {
                  if (mounted) {
                    setState(() => _showSplash = false);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
