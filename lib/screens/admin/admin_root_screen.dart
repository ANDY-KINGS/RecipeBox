import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import '../../providers/chat_provider.dart';
import '../../providers/recipe_provider.dart';
import 'admin_dashboard_tab.dart';
import 'admin_recipes_tab.dart';
import 'admin_users_tab.dart';
import '../chat/admin_chat_list_screen.dart';
import 'admin_profile_tab.dart';

class AdminRootScreen extends StatefulWidget {
  const AdminRootScreen({super.key});

  @override
  State<AdminRootScreen> createState() => _AdminRootScreenState();
}

class _AdminRootScreenState extends State<AdminRootScreen> {
  int _currentIndex = 0;

  final _screens = const [
    AdminDashboardTab(),
    AdminRecipesTab(),
    AdminUsersTab(),
    AdminChatListScreen(),
    AdminProfileTab(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecipeProvider>().fetchRecipes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orange = const Color(0xFFE85D24);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
        indicatorColor: orange.withAlpha(38),
        elevation: 0,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.menu_book_rounded),
            label: 'Recipes',
          ),
          const NavigationDestination(
            icon: Icon(Icons.people_rounded),
            label: 'Users',
          ),
          NavigationDestination(
            icon: StreamBuilder<int>(
              stream: context.read<ChatProvider>().getAdminUnreadCount(),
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
            label: 'Chat',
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