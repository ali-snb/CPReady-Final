import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/config.dart';
import '../../widgets/flat_action_button.dart';

class DeviceSetupScreen extends StatelessWidget {
  const DeviceSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pagePadding = AppLayout.pagePaddingFor(MediaQuery.sizeOf(context).width);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemStatusBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(pagePadding, AppSpacing.guideTopPadding, pagePadding, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => Navigator.of(context).pop(),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: 5,
                          bottom: AppSpacing.guideBackTapV,
                          right: AppSpacing.guideBackTapRight,
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          size: AppSizes.guideBackIconSize,
                          color: AppColors.guideBackIcon,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: Text(
                        'Device Setup Guide',
                        softWrap: true,
                        style: AppTypography.style(
                          size: AppTypography.guideTitleSize,
                          weight: AppTypography.headingWeight,
                          color: AppColors.guideTitleText,
                        ).copyWith(height: 1.15),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                const DeviceSetupContent(),
                const SizedBox(height: 24),
                FlatActionButton(
                  label: 'Done',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DeviceSetupContent extends StatelessWidget {
  const DeviceSetupContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDCE6F1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.flowPanelBackground, borderRadius: BorderRadius.circular(12)),
                child: Image.asset(
                  'assets/images/device_setup.png',
                  height: 340,
                  fit: BoxFit.contain,
                  semanticLabel: 'Compression pad aligned with the manikin nipple line, control unit below the torso, phone beside the head.',
                  errorBuilder: (context, error, stackTrace) => const Text('Device setup illustration unavailable.'),
                ),
              ),
              const SizedBox(height: 20),
              const _SetupStep(number: '1', title: 'Device placement', description: 'Center the compression pad on the chest, aligning its cross (+) with the manikin’s nipple line. Place the control unit below the torso.'),
              const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider(height: 1, color: Color(0xFFDCE6F1))),
              const _SetupStep(number: '2', title: 'Power on and connect', description: 'Turn on the CPReady device, then tap Connect Device on the Home screen.'),
              const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Divider(height: 1, color: Color(0xFFDCE6F1))),
              const _SetupStep(number: '3', title: 'Phone placement', description: 'During CPR practice, keep the phone beside the manikin’s head with the screen visible.'),
            ],
          ),
        ),
      ],
    );
  }
}

class _SetupStep extends StatelessWidget {
  const _SetupStep({required this.number, required this.title, required this.description});
  final String number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(radius: 14, backgroundColor: AppColors.brandBlue, child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.brandBlue)),
            const SizedBox(height: 6),
            Text(description, style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF596B80))),
          ],
        )),
      ],
    );
  }
}
