import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../providers/aktuator_provider.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../notification/notification_screen.dart';

class ControlScreen extends StatelessWidget {
  const ControlScreen({super.key});

  static const String routeName = '/control';

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F1),
      appBar: AppBar(
        title: const Text(
          'Kontrol Aktuator',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Consumer<AktuatorProvider>(
          builder:
              (BuildContext context, AktuatorProvider aktuatorProvider, _) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                  children: <Widget>[
                    Text(
                      'Pilih mode kerja dan kendalikan aktuator dengan jelas.',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF425746),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _AktuatorControlCard(
                      icon: Icons.air,
                      label: 'Kipas',
                      activeReasonFallback: 'Suhu > 35°C',
                      state: aktuatorProvider.kipasState,
                      onModeChanged: (String mode) => _handleModeChange(
                        context,
                        aktuatorProvider,
                        AppConstants.AKTUATOR_KIPAS,
                        aktuatorProvider.kipasState.mode,
                        mode,
                      ),
                      onManualChanged: (bool shouldTurnOn) =>
                          _handleManualCommand(
                            aktuatorProvider,
                            AppConstants.AKTUATOR_KIPAS,
                            aktuatorProvider.kipasState,
                            shouldTurnOn,
                          ),
                    ),
                    const SizedBox(height: 14),
                    _AktuatorControlCard(
                      icon: Icons.water_drop,
                      label: 'Pompa Air',
                      activeReasonFallback: 'Tanah < 40%',
                      state: aktuatorProvider.pompaState,
                      onModeChanged: (String mode) => _handleModeChange(
                        context,
                        aktuatorProvider,
                        AppConstants.AKTUATOR_POMPA,
                        aktuatorProvider.pompaState.mode,
                        mode,
                      ),
                      onManualChanged: (bool shouldTurnOn) =>
                          _handleManualCommand(
                            aktuatorProvider,
                            AppConstants.AKTUATOR_POMPA,
                            aktuatorProvider.pompaState,
                            shouldTurnOn,
                          ),
                    ),
                    const SizedBox(height: 14),
                    _AktuatorControlCard(
                      icon: Icons.lightbulb,
                      label: 'Lampu LED',
                      activeReasonFallback: 'Cahaya < 300 lux',
                      state: aktuatorProvider.lampuState,
                      onModeChanged: (String mode) => _handleModeChange(
                        context,
                        aktuatorProvider,
                        AppConstants.AKTUATOR_LAMPU,
                        aktuatorProvider.lampuState.mode,
                        mode,
                      ),
                      onManualChanged: (bool shouldTurnOn) =>
                          _handleManualCommand(
                            aktuatorProvider,
                            AppConstants.AKTUATOR_LAMPU,
                            aktuatorProvider.lampuState,
                            shouldTurnOn,
                          ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppConstants.BIRU.withValues(alpha: 0.2),
                        ),
                        boxShadow: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x12000000),
                            blurRadius: 16,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const <Widget>[
                          Text(
                            'Batas Otomatis Sistem',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF17311B),
                            ),
                          ),
                          SizedBox(height: 12),
                          _ThresholdRow(
                            label: 'Suhu',
                            description: 'Fan aktif jika > 35°C',
                          ),
                          SizedBox(height: 8),
                          _ThresholdRow(
                            label: 'Tanah',
                            description: 'Pompa aktif jika < 40%',
                          ),
                          SizedBox(height: 8),
                          _ThresholdRow(
                            label: 'Cahaya',
                            description: 'Lampu aktif jika < 300 lux',
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 1,
        onTap: (int index) => _onNavigationTapped(context, index),
      ),
    );
  }

  Future<void> _handleModeChange(
    BuildContext context,
    AktuatorProvider provider,
    String nama,
    String currentMode,
    String newMode,
  ) async {
    if (currentMode == newMode) {
      return;
    }

    if (currentMode == 'AUTO' && newMode == 'MANUAL') {
      final bool confirmed = await _showManualModeConfirmation(context);

      if (!confirmed) {
        return;
      }
    }

    await provider.setMode(nama, newMode);
  }

  Future<void> _handleManualCommand(
    AktuatorProvider provider,
    String nama,
    AktuatorState state,
    bool shouldTurnOn,
  ) async {
    if (state.mode != 'MANUAL' || state.isActive == shouldTurnOn) {
      return;
    }

    await provider.toggleManual(nama);
  }

  Future<bool> _showManualModeConfirmation(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Pindah ke Mode Manual?'),
          content: const Text(
            'Saat mode manual aktif, aktuator tidak lagi mengikuti kontrol '
            'otomatis sistem sampai Anda mengubahnya kembali.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Lanjutkan'),
            ),
          ],
        );
      },
    );

    return confirmed ?? false;
  }

  void _onNavigationTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, HomeScreen.routeName);
        return;
      case 1:
        return;
      case 2:
        Navigator.pushReplacementNamed(context, HistoryScreen.routeName);
        return;
      case 3:
        Navigator.pushReplacementNamed(context, NotificationScreen.routeName);
        return;
    }
  }
}

class _AktuatorControlCard extends StatelessWidget {
  const _AktuatorControlCard({
    required this.icon,
    required this.label,
    required this.activeReasonFallback,
    required this.state,
    required this.onModeChanged,
    required this.onManualChanged,
  });

  final IconData icon;
  final String label;
  final String activeReasonFallback;
  final AktuatorState state;
  final ValueChanged<String> onModeChanged;
  final ValueChanged<bool> onManualChanged;

  @override
  Widget build(BuildContext context) {
    final bool isManual = state.mode == 'MANUAL';
    final Color statusColor = state.isActive ? AppConstants.HIJAU : Colors.grey;
    final String reasonText =
        (state.triggerReason == null ||
            state.triggerReason!.trim().isEmpty ||
            state.triggerReason == 'Status diterima dari MQTT')
        ? activeReasonFallback
        : state.triggerReason!;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppConstants.BIRU.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: AppConstants.BIRU, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF153018),
                  ),
                ),
              ),
              _StatusBadge(
                text: state.isActive ? 'AKTIF' : 'MATI',
                color: statusColor,
              ),
            ],
          ),
          const SizedBox(height: 18),
          SegmentedButton<String>(
            style: ButtonStyle(
              textStyle: WidgetStateProperty.all(
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            showSelectedIcon: false,
            segments: const <ButtonSegment<String>>[
              ButtonSegment<String>(value: 'AUTO', label: Text('AUTO')),
              ButtonSegment<String>(value: 'MANUAL', label: Text('MANUAL')),
            ],
            selected: <String>{state.mode},
            onSelectionChanged: (Set<String> selection) {
              final String mode = selection.first;
              onModeChanged(mode);
            },
          ),
          const SizedBox(height: 16),
          if (!isManual) ...<Widget>[
            const Text(
              'Dikendalikan otomatis oleh sistem',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF536457),
              ),
            ),
            if (state.isActive) ...<Widget>[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppConstants.KUNING.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Alasan: $reasonText',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF714800),
                  ),
                ),
              ),
            ],
          ],
          if (isManual) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: _ManualControlButton(
                    label: 'ON',
                    color: AppConstants.HIJAU,
                    isSelected: state.isActive,
                    onPressed: () => onManualChanged(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ManualControlButton(
                    label: 'OFF',
                    color: AppConstants.MERAH,
                    isSelected: !state.isActive,
                    onPressed: () => onManualChanged(false),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ManualControlButton extends StatelessWidget {
  const _ManualControlButton({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: isSelected
            ? <BoxShadow>[
                BoxShadow(
                  color: color.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ]
            : const <BoxShadow>[],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? color : color.withValues(alpha: 0.12),
          foregroundColor: isSelected ? Colors.white : color,
          elevation: isSelected ? 6 : 0,
          shadowColor: color.withValues(alpha: 0.45),
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: BorderSide(color: color.withValues(alpha: 0.35), width: 1.4),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _ThresholdRow extends StatelessWidget {
  const _ThresholdRow({required this.label, required this.description});

  final String label;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          margin: const EdgeInsets.only(top: 3),
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Color(0xFF2E7D32),
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF17311B),
                  ),
                ),
                TextSpan(
                  text: description,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF536457),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
