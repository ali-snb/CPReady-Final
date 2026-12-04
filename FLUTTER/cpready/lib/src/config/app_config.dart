/// Central app configuration: identity, route names, and feature flags.
///
/// Visual values (colors, sizes, strings, etc.) live in their own config
/// classes and are accessed directly (e.g. [AppColors], [AppStrings]).

/// Application identity.
class AppIdentity {
  static const String name = 'CPReady';
  static const String version = '1.0.0';
  static const String packageName = 'com.example.cpready';
}

/// Route names consumed by GoRouter.
class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String practice = '/practice';
  static const String history = '/history';

  /// A single saved session, opened from the History list.
  static const String historyDetail = '/history/:id';
  static const String guide = '/guide';
  static const String setup = '/setup';
  static const String handPlacement = '/hand_placement';
  static const String calibration = '/calibration';
  static const String livePractice = '/live_practice';
  static const String sessionComplete = '/session_complete';
  static const String manikinCalibration = '/manikin_calibration';
  static const String deviceSettings = '/device_settings';

  static const List<String> all = <String>[
    splash,
    home,
    practice,
    history,
    historyDetail,
    guide,
    setup,
    handPlacement,
    calibration,
    livePractice,
    sessionComplete,
    manikinCalibration,
    deviceSettings,
  ];
}

/// Feature flags.
class AppFeatures {
  static const bool requireHoldToEnd = true;
  static const bool showSplash = true;

  /// Controls the visibility of developer-only features.
  ///
  /// Set to true to restore developer controls for testing,
  /// calibration, and troubleshooting.
  static const bool developerMode = false;

  /// Shows the Device Settings entry on the Home connected card.
  ///
  /// The screen remains usable against firmware without F-01 by falling back
  /// to locally saved values; this flag is the rollback switch from PLAN.md.
  static const bool enableDeviceSettings = developerMode;

  /// Shows the manual Manikin Calibration entry.
  static const bool enableManikinCalibration = developerMode;

  /// Shows the Manikin/Bench training mode selector.
  static const bool enableTrainingModeSelector = developerMode;

  /// Shows the Bench Mode indicator during live practice.
  static const bool showBenchBadge = developerMode;

  /// Shows optional research telemetry recording controls.
  /// Does not disable internal raw-data processing or session refinement.
  static const bool enableTelemetryControls = developerMode;
}

/// Aggregates identity, routes, and features.
class AppConfig {
  static final AppIdentity identity = AppIdentity();
  static final AppRoutes routes = AppRoutes();
  static final AppFeatures features = AppFeatures();
}