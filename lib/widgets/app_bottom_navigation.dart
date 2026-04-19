import 'dart:async';

import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';
import '../core/database/database_helper.dart';

class AppBottomNavigation extends StatefulWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  State<AppBottomNavigation> createState() => _AppBottomNavigationState();
}

class _AppBottomNavigationState extends State<AppBottomNavigation> {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  StreamSubscription<int>? _alertSubscription;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
    _alertSubscription = _databaseHelper.alertCountStream.listen((int count) {
      if (!mounted) {
        return;
      }

      setState(() {
        _unreadCount = count;
      });
    });
  }

  @override
  void dispose() {
    _alertSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadUnreadCount() async {
    final int count = await _databaseHelper.getUnreadAlertCount();

    if (!mounted) {
      return;
    }

    setState(() {
      _unreadCount = count;
    });
  }

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      height: 74,
      selectedIndex: widget.currentIndex,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      onDestinationSelected: widget.onTap,
      destinations: <NavigationDestination>[
        const NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: AppStrings.bottomNavHome,
        ),
        const NavigationDestination(
          icon: Icon(Icons.tune_outlined),
          selectedIcon: Icon(Icons.tune),
          label: AppStrings.bottomNavControl,
        ),
        const NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights),
          label: AppStrings.bottomNavHistory,
        ),
        NavigationDestination(
          icon: _NotificationNavIcon(
            unreadCount: _unreadCount,
            icon: Icons.notifications_outlined,
          ),
          selectedIcon: _NotificationNavIcon(
            unreadCount: _unreadCount,
            icon: Icons.notifications,
          ),
          label: AppStrings.bottomNavNotification,
        ),
      ],
    );
  }
}

class _NotificationNavIcon extends StatelessWidget {
  const _NotificationNavIcon({required this.unreadCount, required this.icon});

  final int unreadCount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Icon(icon),
        if (unreadCount > 0)
          Positioned(
            top: -7,
            right: -11,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              constraints: const BoxConstraints(minWidth: 18),
              decoration: BoxDecoration(
                color: const Color(0xFFF44336),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
