import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/mqtt_service.dart';
import '../../providers/aktuator_provider.dart';
import '../../providers/sensor_provider.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../control/control_screen.dart';
import '../history/history_screen.dart';
import '../notification/notification_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const String routeName = '/';

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F1),
      appBar: AppBar(
        toolbarHeight: 92,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        titleSpacing: 16,
        title: Consumer<SensorProvider>(
          builder: (BuildContext context, SensorProvider sensorProvider, _) {
            final DateTime? lastUpdate = sensorProvider.lastUpdate;
            final String formattedTime = lastUpdate == null
                ? '--:--:--'
                : DateFormat('HH:mm:ss').format(lastUpdate);

            return Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    AppStrings.homeTitle,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                _ConnectionBadge(
                  isConnected: sensorProvider.isConnected,
                  lastUpdate: formattedTime,
                ),
              ],
            );
          },
        ),
        actions: <Widget>[
          IconButton(
            tooltip: AppStrings.settingsActionLabel,
            onPressed: () => _showSettingsSheet(context),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                AppStrings.monitoringTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF16351B),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                AppStrings.monitoringSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF4A5B4D),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              Consumer<SensorProvider>(
                builder:
                    (BuildContext context, SensorProvider sensorProvider, _) {
                      return GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.92,
                        children: <Widget>[
                          _SensorCard(
                            icon: '\u{1F321}\u{FE0F}',
                            label: 'Suhu',
                            value: sensorProvider.suhu,
                            unit: '°C',
                            hasData: sensorProvider.hasSuhu,
                            thresholdLabel: 'Normal <= 35°C',
                            isCritical:
                                sensorProvider.suhu > AppConstants.SUHU_MAX,
                            accentColor: AppConstants.MERAH,
                          ),
                          _SensorCard(
                            icon: '\u{1F4A7}',
                            label: 'Kelembaban',
                            value: sensorProvider.kelembaban,
                            unit: '%',
                            hasData: sensorProvider.hasKelembaban,
                            thresholdLabel: 'Info lingkungan',
                            isCritical: false,
                            accentColor: AppConstants.HIJAU,
                          ),
                          _SensorCard(
                            icon: '\u{1FAB4}',
                            label: 'Tanah',
                            value: sensorProvider.tanah,
                            unit: '%',
                            hasData: sensorProvider.hasTanah,
                            thresholdLabel: 'Normal >= 40%',
                            isCritical:
                                sensorProvider.tanah < AppConstants.TANAH_MIN,
                            accentColor: AppConstants.MERAH,
                          ),
                          _SensorCard(
                            icon: '\u{2600}\u{FE0F}',
                            label: 'Cahaya',
                            value: sensorProvider.cahaya,
                            unit: 'lux',
                            hasData: sensorProvider.hasCahaya,
                            thresholdLabel: 'Normal >= 300 lux',
                            isCritical:
                                sensorProvider.cahaya < AppConstants.CAHAYA_MIN,
                            accentColor: AppConstants.KUNING,
                          ),
                        ],
                      );
                    },
              ),
              const SizedBox(height: 24),
              Text(
                AppStrings.homeStatusTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF16351B),
                ),
              ),
              const SizedBox(height: 12),
              Consumer<AktuatorProvider>(
                builder:
                    (
                      BuildContext context,
                      AktuatorProvider aktuatorProvider,
                      _,
                    ) {
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x14000000),
                              blurRadius: 18,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: <Widget>[
                            _AktuatorRow(
                              icon: Icons.air,
                              label: AppStrings.actuatorFanLabel,
                              state: aktuatorProvider.kipasState,
                            ),
                            const Divider(height: 24),
                            _AktuatorRow(
                              icon: Icons.water_drop,
                              label: AppStrings.actuatorPumpLabel,
                              state: aktuatorProvider.pompaState,
                            ),
                            const Divider(height: 24),
                            _AktuatorRow(
                              icon: Icons.lightbulb,
                              label: AppStrings.actuatorLampLabel,
                              state: aktuatorProvider.lampuState,
                            ),
                          ],
                        ),
                      );
                    },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 0,
        onTap: (int index) => _onNavigationTapped(context, index),
      ),
    );
  }

  void _onNavigationTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        return;
      case 1:
        Navigator.pushReplacementNamed(context, ControlScreen.routeName);
        return;
      case 2:
        Navigator.pushReplacementNamed(context, HistoryScreen.routeName);
        return;
      case 3:
        Navigator.pushReplacementNamed(context, NotificationScreen.routeName);
        return;
    }
  }

  Future<void> _showSettingsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFFF7FAF4),
      builder: (_) => const _MqttSettingsSheet(),
    );
  }
}

class _ConnectionBadge extends StatelessWidget {
  const _ConnectionBadge({required this.isConnected, required this.lastUpdate});

  final bool isConnected;
  final String lastUpdate;

  @override
  Widget build(BuildContext context) {
    final Color statusColor = isConnected
        ? AppConstants.HIJAU
        : AppConstants.MERAH;
    final String statusLabel = isConnected
        ? AppStrings.mqttOnline
        : AppStrings.mqttOffline;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                statusLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${AppStrings.homeLastUpdatePrefix}$lastUpdate',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _SensorCard extends StatefulWidget {
  const _SensorCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.hasData,
    required this.thresholdLabel,
    required this.isCritical,
    required this.accentColor,
  });

  final String icon;
  final String label;
  final double value;
  final String unit;
  final bool hasData;
  final String thresholdLabel;
  final bool isCritical;
  final Color accentColor;

  @override
  State<_SensorCard> createState() => _SensorCardState();
}

class _SensorCardState extends State<_SensorCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _scaleAnimation = Tween<double>(
      begin: 1,
      end: 1.03,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _glowAnimation = Tween<double>(
      begin: 0.12,
      end: 0.32,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _SensorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_shouldPulse(oldWidget) != _shouldPulse(widget)) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    if (_shouldPulse(widget)) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.reset();
    }
  }

  bool _shouldPulse(_SensorCard widget) => widget.hasData && widget.isCritical;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCritical = widget.hasData && widget.isCritical;
    final Color statusColor = !widget.hasData
        ? const Color(0xFF607D8B)
        : (isCritical ? AppConstants.MERAH : AppConstants.HIJAU);
    final String statusText = widget.hasData
        ? (isCritical
              ? AppStrings.homeSensorCritical
              : AppStrings.homeSensorNormal)
        : AppStrings.homeSensorWaiting;

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double scale = isCritical ? _scaleAnimation.value : 1;
        final double shadowOpacity = isCritical ? _glowAnimation.value : 0.08;

        return Transform.scale(
          scale: scale,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: statusColor.withValues(alpha: isCritical ? 0.7 : 0.25),
                width: 2,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: statusColor.withValues(alpha: shadowOpacity),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(widget.icon, style: const TextStyle(fontSize: 28)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            widget.label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17311B),
            ),
          ),
          const Spacer(),
          RichText(
            text: TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: widget.hasData ? widget.value.toStringAsFixed(1) : '--',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0C1F0F),
                  ),
                ),
                TextSpan(
                  text: ' ${widget.unit}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: widget.accentColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.thresholdLabel,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF5F6F61),
            ),
          ),
        ],
      ),
    );
  }
}

class _AktuatorRow extends StatelessWidget {
  const _AktuatorRow({
    required this.icon,
    required this.label,
    required this.state,
  });

  final IconData icon;
  final String label;
  final AktuatorState state;

  @override
  Widget build(BuildContext context) {
    final Color chipColor = state.isActive ? AppConstants.HIJAU : Colors.grey;
    final String statusText = state.isActive
        ? AppStrings.actuatorStatusActive
        : AppStrings.actuatorStatusInactive;

    return Row(
      children: <Widget>[
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppConstants.BIRU.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: AppConstants.BIRU, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF17311B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Mode ${state.mode}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF5D6A5F),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: chipColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: chipColor.withValues(alpha: 0.4)),
          ),
          child: Text(
            statusText,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: chipColor,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }
}

class _MqttSettingsSheet extends StatefulWidget {
  const _MqttSettingsSheet();

  @override
  State<_MqttSettingsSheet> createState() => _MqttSettingsSheetState();
}

class _MqttSettingsSheetState extends State<_MqttSettingsSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _hostController = TextEditingController();
  final TextEditingController _portController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentConfig();
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentConfig() async {
    final MqttConfig config = await context
        .read<SensorProvider>()
        .loadMqttConfig();

    if (!mounted) {
      return;
    }

    _hostController.text = config.host;
    _portController.text = '${config.port}';
    setState(() {});
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final int port = int.parse(_portController.text.trim());
    final bool connected = await context.read<SensorProvider>().saveMqttConfig(
      host: _hostController.text.trim(),
      port: port,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
    });

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            connected
                ? AppStrings.snackSettingsSaved
                : AppStrings.snackSettingsFailed,
          ),
        ),
      );
  }

  String? _validateIp(String? value) {
    final String input = (value ?? '').trim();
    if (input.isEmpty) {
      return AppStrings.settingsIpValidationEmpty;
    }

    final RegExp ipPattern = RegExp(
      r'^((25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$',
    );

    if (!ipPattern.hasMatch(input)) {
      return AppStrings.settingsIpValidationInvalid;
    }

    return null;
  }

  String? _validatePort(String? value) {
    final String input = (value ?? '').trim();
    if (input.isEmpty) {
      return AppStrings.settingsPortValidationEmpty;
    }

    final int? port = int.tryParse(input);
    if (port == null || port < 1 || port > 65535) {
      return AppStrings.settingsPortValidationInvalid;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              AppStrings.settingsTitle,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF153018),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _hostController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: AppStrings.settingsBrokerIp,
                helperText: AppStrings.settingsIpHelper,
                prefixIcon: Icon(Icons.router_outlined),
              ),
              validator: _validateIp,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _portController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: AppStrings.settingsPort,
                helperText: AppStrings.settingsPortHelper,
                prefixIcon: Icon(Icons.settings_ethernet_outlined),
              ),
              validator: _validatePort,
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text(AppStrings.settingsCancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _isSaving ? null : _saveSettings,
                    child: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(AppStrings.settingsSaveReconnect),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
