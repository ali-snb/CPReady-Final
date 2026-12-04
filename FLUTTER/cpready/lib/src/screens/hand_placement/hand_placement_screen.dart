import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/config.dart';
import '../../core/practice_session_args.dart';
import '../../core/audio/audio_context.dart';
import '../../core/settings/voice_preferences.dart';
import '../../widgets/widgets.dart';

/// Hand-placement screen.
class HandPlacementScreen extends StatefulWidget {
  /// Trainee name captured on the setup screen; carried through the flow.
  final String traineeName;

  /// Session duration in seconds (0 = unlimited/manual stop).
  final int practiceDurationSec;

  /// Metronome pace chosen on Practice Setup, in beats per minute.
  final int metronomeTempoBpm;

  const HandPlacementScreen({
    super.key,
    required this.traineeName,
    required this.practiceDurationSec,
    this.metronomeTempoBpm = AppMetronome.defaultTempoBpm,
  });

  @override
  State<HandPlacementScreen> createState() => _HandPlacementScreenState();
}

class _HandPlacementScreenState extends State<HandPlacementScreen> {
  final AudioPlayer _player = AudioPlayer();
  Future<void> _audioTask = Future<void>.value();
  bool _leaving = false;
  bool _disposed = false;

  bool _enabled = false;
  bool _playing = false;
  bool _paused = false;
  Timer? _autoPlay;
  StreamSubscription<void>? _completion;

  @override
  void initState() {
    super.initState();
    _completion = _player.onPlayerComplete.listen((_) {
      if (mounted && !_leaving) setState(() { _playing = false; _paused = false; });
    });
    _loadPreference();
  }

  Future<void> _loadPreference() async {
    try {
      final enabled = await VoicePreferences.loadInstructions();
      if (!mounted || _leaving) return;
      setState(() => _enabled = enabled);
      if (enabled) _autoPlay = Timer(const Duration(milliseconds: 1500), _replay);
    } catch (error) {
      debugPrint('Voice preference load failed: $error');
    }
  }

  void _queue(Future<void> Function() action) {
    _autoPlay?.cancel();
    if (!_enabled || _leaving || _disposed) return;
    _audioTask = _audioTask.then((_) async {
      if (_leaving || _disposed) return;
      try { await action(); } catch (error) {
        debugPrint('Positioning guide audio: $error');
        if (mounted && !_leaving) setState(() { _playing = false; _paused = false; });
      }
    });
  }

  Future<void> _start() async {
    await _player.stop();
    await _player.setAudioContext(AppAudioContext.voiceCues);
    await _player.setReleaseMode(ReleaseMode.stop);
    if (_leaving || _disposed) return;
    await _player.play(AssetSource('audio/cpr_positioning_guide.mp3'));
    if (mounted && !_leaving) setState(() { _playing = true; _paused = false; });
  }

  void _replay() => _queue(_start);
  void _togglePlayback() => _queue(() async {
    if (_playing) {
      await _player.pause();
      if (mounted && !_leaving) setState(() { _playing = false; _paused = true; });
    } else if (_paused) {
      await _player.resume();
      if (mounted && !_leaving) setState(() { _playing = true; _paused = false; });
    } else {
      await _start();
    }
  });

  Future<void> _stopAudio() async {
    _autoPlay?.cancel();
    await _audioTask;
    try {
      await _player.stop();
    } catch (error) {
      debugPrint('Positioning guide stop: $error');
    }
  }

  Future<void> _back() async {
    if (_leaving) return;
    _leaving = true;
    await _stopAudio();
    if (!mounted) return;
    context.pop();
  }

  @override
  void dispose() {
    _autoPlay?.cancel();
    unawaited(_completion?.cancel());
    _disposed = true;
    _leaving = true;
    unawaited(_stopAudio().whenComplete(() => _player.dispose()));
    super.dispose();
  }

  // Body positioning photo is temporary until the device is included.
  static const String _handImage = 'assets/images/cpr_hand_placement.jpg';
  static const String _postureImage = 'assets/images/cpr_body_positioning.jpg';

  Future<void> _begin(BuildContext context) async {
    if (_leaving) return;
    _leaving = true;
    await _stopAudio();
    if (!context.mounted) return;
    await context.pushNamed(
      AppRoutes.calibration,
      extra: PracticeSessionArgs(
        traineeName: widget.traineeName,
        practiceDurationSec: widget.practiceDurationSec,
        metronomeTempoBpm: widget.metronomeTempoBpm,
      ),
    );
    if (mounted) setState(() { _leaving = false; _playing = false; _paused = false; });
  }

  @override
  Widget build(BuildContext context) {
    final page = AppLayout.pagePaddingFor(MediaQuery.sizeOf(context).width);
    final titleStyle = AppTypography.style(
      size: AppTypography.flowTitleSize,
      weight: AppTypography.headingWeight,
      color: AppColors.flowHeadingText,
    );
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.surfaceScaffold,
      body: SafeArea(
        child: ContentBounds(
          child: Padding(
            padding: EdgeInsets.only(
              top: AppSpacing.flowTopPadding,
              bottom: AppSpacing.flowActionBottomPadding,
              left: page,
              right: page,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight),
                        child: IntrinsicHeight(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FlowBackButton(onPressed: _back),
                                SizedBox(width: AppSpacing.flowBackTitleGap),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('CPR Positioning', style: titleStyle.copyWith(height: 1.0)),
                                      Row(
                                        children: [
                                          Expanded(child: Text('Guide', style: titleStyle.copyWith(height: 1.0))),
                                          if (_enabled) ...[
                                IconButton(
                                  tooltip: _playing ? 'Pause voice instructions' : 'Play voice instructions',
                                  onPressed: _togglePlayback,
                                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                                  color: AppColors.liveLabelText,
                                  iconSize: AppSizes.liveMuteIconSize,
                                  constraints: const BoxConstraints.tightFor(width: 40, height: 28),
                                  padding: EdgeInsets.zero,
                                ),
                                IconButton(
                                  tooltip: 'Replay voice instructions',
                                  onPressed: _replay,
                                  icon: const Icon(Icons.replay),
                                  color: AppColors.liveLabelText,
                                  iconSize: AppSizes.liveMuteIconSize,
                                  constraints: const BoxConstraints.tightFor(width: 40, height: 28),
                                  padding: EdgeInsets.zero,
                                ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: AppSpacing.small),
                            Expanded(
                              child: FlowPanel(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      const Row(
                                        children: [
                                          Expanded(child: _GuideImage(asset: _handImage)),
                                          SizedBox(width: 10),
                                          Expanded(child: _GuideImage(asset: _postureImage)),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      const _GuideStep(
                                        title: '1. Position Your Hands',
                                        instruction: 'Kneel beside the manikin. Place the heel of one hand on the cross (+), place your other hand on top, and interlace your fingers.',
                                      ),
                                      const SizedBox(height: 14),
                                      const _GuideStep(
                                        title: '2. Align Your Body',
                                        instruction: 'Keep your elbows straight and your shoulders directly above your hands.',
                                      ),
                                      const SizedBox(height: 14),
                                      const _GuideStep(
                                        title: '3. Maintain Proper Head Position',
                                        instruction: "Keep your head oriented toward the manikin's face rather than looking directly at your hands.",
                                      ),
                                    ],
                                  ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Have your instructor verify your positioning. Do not apply pressure to the pad yet.',
                              textAlign: TextAlign.center,
                              style: AppTypography.style(
                                size: AppTypography.flowHelperSize,
                                weight: FontWeight.normal,
                                color: AppColors.summaryFailedText,
                              ),
                            ),
                          ],
                        ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FlatActionButton(
                  label: AppStrings.handPlacementBegin,
                  onPressed: () => _begin(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideStep extends StatelessWidget {
  const _GuideStep({required this.title, required this.instruction});
  final String title;
  final String instruction;
  static TextStyle get headingStyle => AppTypography.style(
    size: AppTypography.homeCardTitleSize,
    weight: AppTypography.headingWeight,
    color: AppColors.brandBlue,
  );
  static TextStyle get bodyStyle => AppTypography.style(
    size: AppTypography.bodyMediumSize,
    weight: FontWeight.normal,
    color: const Color(0xFF374151),
  );
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(title, style: headingStyle),
      const SizedBox(height: 4),
      Text(instruction, style: bodyStyle),
    ],
  );
}

class _GuideImage extends StatelessWidget {
  const _GuideImage({required this.asset});
  final String asset;

  @override
  Widget build(BuildContext context) => Center(
    child: AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x20000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(asset, fit: BoxFit.contain),
      ),
      ),
    ),
  );
}
