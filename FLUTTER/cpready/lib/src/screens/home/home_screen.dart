/// Tab 1 — Home.
///
/// Layout: header, welcome card, device setup guide, and connection card.
/// Responsive layout for different screen sizes.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/config.dart';
import '../../core/app_scope.dart';
import '../../core/ble/ble_controller.dart';
import '../../core/ble/kinematic_profile.dart';
import '../../core/settings/device_settings.dart';
import '../../widgets/widgets.dart';
import '../help/device_setup_screen.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    final double page = AppLayout.pagePaddingFor(
      MediaQuery.sizeOf(context).width,
    );

    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          ScreenHeader(
            pageLabel: AppStrings.homeHeaderPage,
          ),

          Expanded(
            child: ContentBounds(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double verticalPadding = 16;
                  final double minContentHeight =
                      (constraints.maxHeight - 2 * verticalPadding)
                          .clamp(0.0, double.infinity).toDouble();

                  final double cardHeight = (minContentHeight - 32)
                      .clamp(0.0, double.infinity).toDouble();

                  return SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: page,
                      vertical: verticalPadding,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minContentHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _WelcomeCard(minHeight: cardHeight * 0.26),
                          const SizedBox(height: 16),
                          _DeviceSetupShortcut(minHeight: cardHeight * 0.18),
                          const SizedBox(height: 16),
                          _DeviceCard(
                            controller: controller,
                            minHeight: cardHeight * 0.56,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Welcome card
// ---------------------------------------------------------------------------

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.minHeight});

  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final TextStyle titleStyle = AppTypography.style(
      size: AppTypography.homeWelcomeSize,
      weight: AppTypography.headingWeight,
      color: AppColors.homeWelcomeText,
    );

    final TextStyle subtitleStyle = AppTypography.style(
      size: AppTypography.homeWelcomeSubtitleSize,
      weight: AppTypography.headingWeight,
      color: AppColors.homeWelcomeText,
    );

    final double titleWidth = _measure(
      AppStrings.homeWelcomeTitle,
      titleStyle,
    );

    final double subtitleWidth = _measure(
      AppStrings.homeWelcomeSubtitle,
      subtitleStyle,
    );

    final double subtitleSize =
        AppTypography.homeWelcomeSubtitleSize *
        (titleWidth / subtitleWidth);

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        minHeight: minHeight > AppSizes.homeWelcomeCardMinHeight
            ? minHeight
            : AppSizes.homeWelcomeCardMinHeight,
      ),
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.only(
        left: AppSpacing.homeWelcomeInset,
        right: AppSpacing.homeCardPadding,
        top: AppSpacing.homeCardPadding,
        bottom: AppSpacing.homeCardPadding,
      ),
      decoration: BoxDecoration(
        gradient: AppGradients.brandVertical,
        borderRadius: BorderRadius.circular(
          AppSizes.homeCardRadius,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            AppStrings.homeWelcomeTitle,
            style: titleStyle,
          ),

          SizedBox(
            height: AppSpacing.homeWelcomeGap,
          ),

          Text(
            AppStrings.homeWelcomeSubtitle,
            maxLines: 1,
            softWrap: false,
            style: subtitleStyle.copyWith(
              fontSize: subtitleSize,
            ),
          ),
        ],
      ),
    );
  }

  static double _measure(
    String text,
    TextStyle style,
  ) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: style,
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();

    final double width = painter.width;

    painter.dispose();

    return width;
  }
}

// Device preparation shortcut — available in every connection state.
class _DeviceSetupShortcut extends StatelessWidget {
  const _DeviceSetupShortcut({required this.minHeight});

  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.homeCardRadius),
        side: BorderSide(
          color: AppColors.homeCardBorder,
          width: AppSizes.homeCardBorderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const DeviceSetupScreen(),
          ),
        ),
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          alignment: Alignment.center,
          padding: EdgeInsets.all(AppSpacing.homeCardPadding),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text('Device Setup Guide',
                      style: AppTypography.style(
                        size: AppTypography.homeCardTitleSize,
                        weight: FontWeight.bold,
                        color: AppColors.homeCardText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Prepare the device before practice.',
                      style: AppTypography.style(
                        size: AppTypography.homeCardSubtitleSize,
                        weight: FontWeight.normal,
                        color: AppColors.homeCardText,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.brandBlue),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Device connection card
// ---------------------------------------------------------------------------

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({
    required this.controller,
    required this.minHeight,
  });

  final BleController controller;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (
        BuildContext context,
        Widget? _,
      ) {
        final bool connected = controller.isConnected;
        final bool busy = controller.isBusy;

        return Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: minHeight),

          alignment: Alignment.center,

          padding: EdgeInsets.all(
            AppSpacing.homeCardPadding,
          ),

          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(
              AppSizes.homeCardRadius,
            ),
            border: Border.all(
              color: AppColors.homeCardBorder,
              width: AppSizes.homeCardBorderWidth,
            ),
          ),

          child: (busy || connected)
              ? _ConnectingContent(
                  connected: connected,
                  onCalibrate: () => unawaited(
                    _openManikinCalibration(context),
                  ),
                  onSettings: () => context.pushNamed(
                    AppRoutes.deviceSettings,
                  ),
                )
              : _NotConnectedContent(
                  controller: controller,
                ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Not connected
// ---------------------------------------------------------------------------

class _NotConnectedContent extends StatelessWidget {
  const _NotConnectedContent({
    required this.controller,
  });

  final BleController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const _ConnectionIllustration(connected: false),

        SizedBox(
          height: AppSpacing.item,
        ),

        Text(
          'No device connected',
          textAlign: TextAlign.center,
          style: AppTypography.style(
            size: AppTypography.homeCardTitleSize,
            weight: FontWeight.bold,
            color: AppColors.homeCardText,
          ),
        ),

        SizedBox(
          height: AppSpacing.small,
        ),

        Text(
          'Turn on your CPReady device.',
          textAlign: TextAlign.center,
          style: AppTypography.style(
            size: AppTypography.homeCardSubtitleSize,
            weight: FontWeight.normal,
            color: AppColors.homeCardText,
          ),
        ),

        SizedBox(
          height: AppSpacing.item,
        ),

        FlatActionButton(
          label: AppStrings.homeDeviceConnect,
          onPressed: controller.connect,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Connecting / connected
// ---------------------------------------------------------------------------

class _ConnectingContent extends StatelessWidget {
  const _ConnectingContent({
    required this.connected,
    required this.onCalibrate,
    required this.onSettings,
  });

  final bool connected;
  final VoidCallback onCalibrate;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final subtitleStyle = AppTypography.style(
      size: AppTypography.homeCardSubtitleSize,
      weight: FontWeight.normal,
      color: AppColors.homeCardText,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          connected ? 'Device Connected' : 'Connecting Device',
          textAlign: TextAlign.center,
          style: AppTypography.style(
            size: AppTypography.homeConnectingTitleSize,
            weight: AppTypography.headingWeight,
            color: connected ? AppColors.connected : AppColors.brandBlue,
          ),
        ),
        const SizedBox(height: 20),
        _ConnectionIllustration(connected: connected),
        const SizedBox(height: 20),
        SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                connected
                    ? 'Go to the Practice tab to begin training.'
                    : 'Keep the device nearby.',
                textAlign: TextAlign.center,
                style: subtitleStyle,
              ),
              if (!connected) ...<Widget>[
                const SizedBox(height: 8),
                const _ScanningLabel(),
              ],
            ],
          ),
        ),
        if (connected) ...<Widget>[
          if (AppFeatures.enableManikinCalibration) ...<Widget>[
            SizedBox(height: AppSpacing.item),
            FlatActionButton(
              label: AppStrings.homeManikinCalibration,
              onPressed: onCalibrate,
            ),
          ],
          if (AppFeatures.enableDeviceSettings) ...<Widget>[
            SizedBox(
              height: AppFeatures.enableManikinCalibration
                  ? AppSpacing.flowActionStackGap
                  : AppSpacing.item,
            ),
            FlatActionButton(
              label: AppStrings.homeDeviceSettings,
              onPressed: onSettings,
            ),
          ],
        ],
      ],
    );
  }
}

// Shared image dimensions keep both connection states visually consistent.
class _ConnectionIllustration extends StatelessWidget {
  const _ConnectionIllustration({required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 70,
      child: Transform.scale(
        scale: 1.15,
        child: Image.asset(
          connected
              ? 'assets/images/connected_state.png'
              : 'assets/images/disconnected_state.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Scanning label
// ---------------------------------------------------------------------------

class _ScanningLabel extends StatefulWidget {
  const _ScanningLabel();

  @override
  State<_ScanningLabel> createState() =>
      _ScanningLabelState();
}

class _ScanningLabelState extends State<_ScanningLabel> {
  Timer? _timer;
  int _dots = 1;

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(
      AppDurations.homeScanInterval,
      (Timer _) {
        if (!mounted) return;

        setState(() {
          _dots = _dots % 3 + 1;
        });
      },
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '${AppStrings.homeScanning}${'.' * _dots}',
      style: AppTypography.style(
        size: AppTypography.homeCardTitleSize,
        weight: FontWeight.bold,
        color: AppColors.brandBlue,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Manikin calibration
// ---------------------------------------------------------------------------

Future<void> _openManikinCalibration(
  BuildContext context,
) async {
  DeviceSettings? settings;

  try {
    settings = await AppScope.history(
      context,
    ).loadDeviceSettings();
  } catch (error) {
    debugPrint(
      'Device settings load failed: $error',
    );
  }

  if (!context.mounted) return;

  if (settings?.profile == KinematicProfile.bench) {
    final bool? openSettings = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text(
          AppStrings.homeCalibrationRequiresManikinTitle,
        ),
        content: const Text(
          AppStrings.homeCalibrationRequiresManikinBody,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(false),
            child: const Text(
              AppStrings.actionCancel,
            ),
          ),

          TextButton(
            onPressed: () => Navigator.of(
              dialogContext,
            ).pop(true),
            child: const Text(
              AppStrings.homeCalibrationRequiresManikinAction,
            ),
          ),
        ],
      ),
    );

    if (openSettings == true && context.mounted) {
      context.pushNamed(
        AppRoutes.deviceSettings,
      );
    }

    return;
  }

  context.pushNamed(
    AppRoutes.manikinCalibration,
  );
}