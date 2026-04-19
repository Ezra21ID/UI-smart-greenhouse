import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/database/database_helper.dart';
import '../../models/alert_log.dart';
import '../../widgets/app_bottom_navigation.dart';
import '../control/control_screen.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  static const String routeName = '/notification';

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  StreamSubscription<int>? _alertSubscription;

  _AlertFilter _selectedFilter = _AlertFilter.semua;
  List<AlertLog> _alerts = <AlertLog>[];
  int _unreadCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
    _alertSubscription = _databaseHelper.alertCountStream.listen((_) {
      _loadAlerts(showLoading: false);
    });
  }

  @override
  void dispose() {
    _alertSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadAlerts({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    final List<AlertLog> alerts = await _databaseHelper.getAlertLogs();
    final int unreadCount = await _databaseHelper.getUnreadAlertCount();

    if (!mounted) {
      return;
    }

    setState(() {
      _alerts = alerts;
      _unreadCount = unreadCount;
      _isLoading = false;
    });
  }

  Future<void> _deleteAlert(AlertLog alert) async {
    final int? alertId = alert.id;

    if (alertId == null) {
      return;
    }

    final List<AlertLog> previousAlerts = List<AlertLog>.from(_alerts);

    setState(() {
      _alerts = _alerts.where((AlertLog item) => item.id != alertId).toList();
    });

    try {
      await _databaseHelper.deleteAlert(alertId);
      await _loadAlerts(showLoading: false);
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _alerts = previousAlerts;
      });
    }
  }

  Future<void> _deleteAllAlerts() async {
    if (_alerts.isEmpty) {
      return;
    }

    final bool confirmed = await _showDeleteAllConfirmation();

    if (!confirmed) {
      return;
    }

    await _databaseHelper.deleteAllAlerts();
    await _loadAlerts(showLoading: false);
  }

  Future<bool> _showDeleteAllConfirmation() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Hapus Semua Alert?'),
          content: const Text(
            'Semua notifikasi akan dihapus dari histori alert. Tindakan ini '
            'tidak dapat dibatalkan.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    return confirmed ?? false;
  }

  List<AlertLog> get _filteredAlerts {
    switch (_selectedFilter) {
      case _AlertFilter.semua:
        return _alerts;
      case _AlertFilter.kritis:
        return _alerts
            .where((AlertLog alert) => alert.level == 'critical')
            .toList();
      case _AlertFilter.peringatan:
        return _alerts
            .where((AlertLog alert) => alert.level == 'warning')
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F4),
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            const Expanded(
              child: Text(
                'Notifikasi',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            _UnreadBadge(count: _unreadCount),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: _alerts.isEmpty ? null : _deleteAllAlerts,
            child: const Text(
              'Hapus Semua',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              child: Text(
                'Pantau alert kritis dan peringatan terbaru dari greenhouse.',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF506053),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 10,
                children: _AlertFilter.values.map((_AlertFilter filter) {
                  final bool selected = filter == _selectedFilter;

                  return FilterChip(
                    label: Text(filter.label),
                    selected: selected,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : const Color(0xFF425445),
                    ),
                    selectedColor: const Color(0xFF2E7D32),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selected
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFFD6DED2),
                    ),
                    onSelected: (_) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredAlerts.isEmpty
                  ? const _EmptyNotificationState()
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      itemCount: _filteredAlerts.length,
                      itemBuilder: (BuildContext context, int index) {
                        final AlertLog alert = _filteredAlerts[index];

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Dismissible(
                            key: ValueKey<int>(alert.id ?? index),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF44336),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Icon(
                                Icons.delete_outline,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            onDismissed: (_) => _deleteAlert(alert),
                            child: _AlertTile(
                              alert: alert,
                              formattedTime: _formatAlertTime(alert.timestamp),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: 3,
        onTap: (int index) => _onNavigationTapped(context, index),
      ),
    );
  }

  String _formatAlertTime(DateTime timestamp) {
    final DateTime now = DateTime.now();

    if (DateUtils.isSameDay(now, timestamp)) {
      return '${DateFormat('HH:mm').format(timestamp)} · Hari ini';
    }

    return DateFormat('dd MMM').format(timestamp);
  }

  void _onNavigationTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, HomeScreen.routeName);
        return;
      case 1:
        Navigator.pushReplacementNamed(context, ControlScreen.routeName);
        return;
      case 2:
        Navigator.pushReplacementNamed(context, HistoryScreen.routeName);
        return;
      case 3:
        return;
    }
  }
}

enum _AlertFilter {
  semua('Semua'),
  kritis('Kritis'),
  peringatan('Peringatan');

  const _AlertFilter(this.label);

  final String label;
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert, required this.formattedTime});

  final AlertLog alert;
  final String formattedTime;

  @override
  Widget build(BuildContext context) {
    final bool isCritical = alert.level == 'critical';
    final Color backgroundColor = isCritical
        ? const Color(0xFFFDECEC)
        : const Color(0xFFFFF8E1);
    final Color borderColor = isCritical
        ? const Color(0xFFF5C2C2)
        : const Color(0xFFF0DA97);
    final Color timeColor = isCritical
        ? const Color(0xFF954545)
        : const Color(0xFF8C6A00);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(isCritical ? '🔴' : '🟡', style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  alert.pesan,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF222222),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formattedTime,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: timeColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF44336),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _EmptyNotificationState extends StatelessWidget {
  const _EmptyNotificationState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 116,
              height: 116,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF6EA),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 64,
                color: Color(0xFF4CAF50),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Semua kondisi normal',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF17311B),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Belum ada alert untuk filter ini. Sistem greenhouse saat ini '
              'berjalan dalam kondisi aman.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF5C6B5F),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
