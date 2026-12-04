import 'package:flutter/material.dart';
import '../../config/config.dart';
import '../../core/settings/voice_preferences.dart';
import '../../widgets/widgets.dart';
import '../help/about_cpready_screen.dart';
import '../help/help_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _instructions = true;
  bool _feedback = true;
  bool _ready = false;
  bool _saving = false;
  @override
  void initState() {
    super.initState();
    _load();
  }
  Future<void> _load() async {
    try {
      final instructions = await VoicePreferences.loadInstructions();
      final feedback = await VoicePreferences.loadFeedback();
      if (!mounted) return;
      setState(() { _instructions = instructions; _feedback = feedback; _ready = true; });
    } catch (_) {
      if (mounted) _error('Unable to load audio preferences. Reopen Settings to retry.');
    }
  }
  void _error(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  Future<void> _save(bool instructions, bool value) async {
    setState(() => _saving = true);
    try {
      if (instructions) {
        await VoicePreferences.saveInstructions(value);
      } else {
        await VoicePreferences.saveFeedback(value);
      }
      if (!mounted) return;
      setState(() { if (instructions) { _instructions = value; } else { _feedback = value; } });
    } catch (_) {
      if (mounted) _error('Unable to save preference. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
  TextStyle get _heading => AppTypography.style(size: AppTypography.homeCardTitleSize, weight: AppTypography.headingWeight, color: AppColors.brandBlue);
  TextStyle get _label => AppTypography.style(size: AppTypography.homeCardTitleSize, weight: FontWeight.w500, color: AppColors.homeCardText);
  TextStyle get _body => AppTypography.style(size: AppTypography.homeCardSubtitleSize, weight: FontWeight.normal, color: AppColors.homeCardText);
  Widget _toggle(String title, String description, bool value, bool instructions) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: _label), const SizedBox(height: 4), Text(description, style: _body)])), const SizedBox(width: 12), Switch(value: value, activeThumbColor: AppColors.brandBlue, onChanged: _ready && !_saving ? (value) => _save(instructions, value) : null)]),
  );
  @override
  Widget build(BuildContext context) {
    final page = AppLayout.pagePaddingFor(MediaQuery.sizeOf(context).width);
    return Scaffold(backgroundColor: AppColors.surfaceScaffold, body: SafeArea(child: ContentBounds(child: SizedBox.expand(child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(page, AppSpacing.flowTopPadding, page, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [FlowBackButton(onPressed: () => Navigator.of(context).pop()), SizedBox(width: AppSpacing.flowBackTitleGap), Expanded(child: Text('Settings', style: AppTypography.style(size: AppTypography.flowTitleSize, weight: AppTypography.headingWeight, color: AppColors.flowHeadingText)))]),
        SizedBox(height: AppSpacing.section),
        Text('Audio preferences', style: _heading),
        SizedBox(height: AppSpacing.small),
        FlowPanel(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Column(children: [
          _toggle('Voice instructions', 'Spoken guidance before practice.', _instructions, true),
          Divider(color: AppColors.divider, height: 12),
          _toggle('Voice feedback', 'Spoken corrective feedback during practice.', _feedback, false),
        ])),
        SizedBox(height: AppSpacing.section),
        Text('Support', style: _heading),
        SizedBox(height: AppSpacing.small),
        FlowPanel(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: InkWell(
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HelpScreen())),
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Row(children: [Expanded(child: Text('Help & Support', style: _label)), const Icon(Icons.chevron_right)])),
        )),
        SizedBox(height: AppSpacing.section),
        Text('About', style: _heading),
        SizedBox(height: AppSpacing.small),
        FlowPanel(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Column(children: [
          InkWell(onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AboutCPReadyScreen())), child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Row(children: [Expanded(child: Text('About CPReady', style: _label)), const Icon(Icons.chevron_right)]))),
          Divider(color: AppColors.divider, height: 12),
          Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Row(children: [Expanded(child: Text('App Version', style: _label)), Text(AppIdentity.version, style: _body)])),
        ])),
      ]),
    )))));
  }
}
