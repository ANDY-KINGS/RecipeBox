import 'package:flutter/material.dart';
import 'screens/home/home_screen.dart';
import 'screens/search/search_screen.dart';
import 'screens/planner/weekly_planner_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/chat/user_chat_screen.dart';
import 'package:badges/badges.dart' as badges;
import 'package:provider/provider.dart';
import 'providers/chat_provider.dart';
import 'providers/user_provider.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => RootScreenState();
}

class RootScreenState extends State<RootScreen> {
  int _currentIndex = 0;

  void setTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  final _screens = const [
    HomeScreen(),
    SearchScreen(),
    WeeklyPlannerScreen(),
    UserChatScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orange = const Color(0xFFE85D24);
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        indicatorColor: orange.withAlpha(38),
        elevation: 0,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_rounded),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search_rounded),
            label: 'Search',
          ),
          const NavigationDestination(
            icon: Icon(Icons.calendar_month_rounded),
            label: 'Planner',
          ),
          NavigationDestination(
            icon: StreamBuilder<int>(
              stream: context.read<ChatProvider>().getUserUnreadCount(
                    userProvider.currentUser?.uid ?? '',
                  ),
              builder: (context, snapshot) {
                final count = snapshot.data ?? 0;
                return badges.Badge(
                  showBadge: count > 0,
                  badgeContent: Text('$count',
                      style: const TextStyle(color: Colors.white, fontSize: 10)),
                  badgeStyle: const badges.BadgeStyle(
                    badgeColor: Color(0xFFE85D24),
                  ),
                  child: const Icon(Icons.chat_bubble_rounded),
                );
              },
            ),
            label: 'Support',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
