import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../pages/community/community_page.dart';
import '../../pages/discover/discover_page.dart';
import '../../pages/home/home_page.dart';
import '../../pages/profile/profile_page.dart';

class ScaffoldWithNavBar extends StatefulWidget {
  const ScaffoldWithNavBar({this.initialIndex = 0, super.key});

  final int initialIndex;

  @override
  State<ScaffoldWithNavBar> createState() => _ScaffoldWithNavBarState();
}

class _ScaffoldWithNavBarState extends State<ScaffoldWithNavBar> {
  late int _selectedIndex = widget.initialIndex;

  void _selectTab(int index) {
    if (index == _selectedIndex) return;

    setState(() => _selectedIndex = index);
    context.go(_pathForIndex(index));
  }

  String _pathForIndex(int index) {
    return switch (index) {
      0 => '/home',
      1 => '/discover',
      2 => '/community',
      3 => '/profile',
      _ => '/home',
    };
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const HomePage(),
      const DiscoverPage(),
      CommunityPage(isActive: _selectedIndex == 2),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _selectTab,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Community',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
