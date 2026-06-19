import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../providers/chat_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../models/recipe_model.dart';
import '../../models/chat_room_model.dart';
import '../chat/admin_chat_detail_screen.dart';

class AdminDashboardTab extends StatelessWidget {
  const AdminDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orange = const Color(0xFFE85D24);
    final secondaryBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E1E1E);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final alternateColor = isDark ? Colors.grey.shade800 : Colors.grey.shade200;

    final recipes = context.watch<RecipeProvider>().recipes;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [orange, orange.withAlpha(204)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: orange.withAlpha(77),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RecipeBox Console',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Real-time overview of your kitchen network and community support.',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: Colors.white.withAlpha(230),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Grid of KPIs
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.45,
                  children: [
                    // KPI: Total Users
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('users').snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                        return _buildKpiCard(
                          context: context,
                          title: 'Total Users',
                          value: snapshot.hasData ? '$count' : '...',
                          icon: Icons.people_rounded,
                          accentColor: Colors.blue.shade600,
                          bg: secondaryBg,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                        );
                      },
                    ),

                    // KPI: Total Recipes
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('recipes').snapshots(),
                      builder: (context, snapshot) {
                        final count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                        return _buildKpiCard(
                          context: context,
                          title: 'Total Recipes',
                          value: snapshot.hasData ? '$count' : '...',
                          icon: Icons.menu_book_rounded,
                          accentColor: orange,
                          bg: secondaryBg,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                        );
                      },
                    ),

                    // KPI: Total Revenue
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collectionGroup('purchases').snapshots(),
                      builder: (context, snapshot) {
                        double total = 0;
                        if (snapshot.hasData) {
                          for (var doc in snapshot.data!.docs) {
                            final data = doc.data() as Map<String, dynamic>;
                            total += (data['amount'] as num?)?.toDouble() ?? 0.0;
                          }
                        }
                        return _buildKpiCard(
                          context: context,
                          title: 'Revenue',
                          value: snapshot.hasData ? 'KES ${total.toStringAsFixed(0)}' : '...',
                          icon: Icons.payments_rounded,
                          accentColor: Colors.green.shade600,
                          bg: secondaryBg,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                        );
                      },
                    ),

                    // KPI: Support Enquiries
                    StreamBuilder<int>(
                      stream: context.read<ChatProvider>().getAdminUnreadCount(),
                      builder: (context, snapshot) {
                        final count = snapshot.data ?? 0;
                        return _buildKpiCard(
                          context: context,
                          title: 'Support Inbox',
                          value: '$count Unread',
                          icon: Icons.mark_chat_unread_rounded,
                          accentColor: Colors.red.shade600,
                          bg: secondaryBg,
                          primaryText: primaryText,
                          secondaryText: secondaryText,
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Top Recipes (Popular) Section
                Text(
                  'Top Performing Recipes',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                _buildTopRecipesList(recipes, secondaryBg, primaryText, secondaryText, orange),
                const SizedBox(height: 24),

                // Category Distribution Section
                Text(
                  'Recipe Category Split',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                _buildCategoryDistribution(recipes, secondaryBg, primaryText, secondaryText, alternateColor, orange),
                const SizedBox(height: 24),

                // Support Tickets Section
                Text(
                  'Recent Customer Enquiries',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 10),
                _buildRecentChatsList(context, secondaryBg, primaryText, secondaryText, alternateColor, orange),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
    required Color bg,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withAlpha(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: secondaryText,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: accentColor),
              ),
            ],
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopRecipesList(
    List<RecipeModel> allRecipes,
    Color bg,
    Color primaryText,
    Color secondaryText,
    Color orange,
  ) {
    if (allRecipes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Text(
            'No recipes in catalog.',
            style: GoogleFonts.inter(color: secondaryText, fontSize: 13),
          ),
        ),
      );
    }

    // Sort by accessCount descending, take top 3
    final topRecipes = List<RecipeModel>.from(allRecipes)
      ..sort((a, b) => b.accessCount.compareTo(a.accessCount));
    final displayList = topRecipes.take(3).toList();

    return Column(
      children: displayList.map((recipe) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  recipe.imageUrl,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    width: 50,
                    height: 50,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.broken_image, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      recipe.category,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: orange.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_up_rounded, color: orange, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '${recipe.accessCount} plays',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: orange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategoryDistribution(
    List<RecipeModel> allRecipes,
    Color bg,
    Color primaryText,
    Color secondaryText,
    Color alternate,
    Color orange,
  ) {
    if (allRecipes.isEmpty) {
      return const SizedBox.shrink();
    }

    final categoryCounts = <String, int>{};
    for (var r in allRecipes) {
      categoryCounts[r.category] = (categoryCounts[r.category] ?? 0) + 1;
    }

    // Sort categories by count descending
    final sortedCategories = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final totalRecipes = allRecipes.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: sortedCategories.take(4).map((entry) {
          final percentage = entry.value / totalRecipes;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: primaryText,
                      ),
                    ),
                    Text(
                      '${entry.value} (${(percentage * 100).toStringAsFixed(0)}%)',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: percentage,
                    backgroundColor: alternate,
                    valueColor: AlwaysStoppedAnimation<Color>(orange),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRecentChatsList(
    BuildContext context,
    Color bg,
    Color primaryText,
    Color secondaryText,
    Color alternate,
    Color orange,
  ) {
    final chatProvider = context.read<ChatProvider>();

    return StreamBuilder<List<ChatRoomModel>>(
      stream: chatProvider.getAllChatRooms(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final rooms = snapshot.data!;
        if (rooms.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                'No support enquries found.',
                style: GoogleFonts.inter(color: secondaryText, fontSize: 13),
              ),
            ),
          );
        }

        // Limit to 3 recent rooms
        final recentRooms = rooms.take(3).toList();

        return Column(
          children: recentRooms.map((room) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdminChatDetailScreen(chatRoom: room),
                    ),
                  );
                },
                leading: CircleAvatar(
                  backgroundColor: orange,
                  radius: 18,
                  child: Text(
                    room.userName.isNotEmpty ? room.userName[0].toUpperCase() : '?',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                title: Text(
                  room.userName,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),
                subtitle: Text(
                  room.lastMessage.isNotEmpty ? room.lastMessage : 'No messages yet',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(fontSize: 11, color: secondaryText),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      timeago.format(room.lastMessageAt),
                      style: GoogleFonts.inter(fontSize: 10, color: secondaryText),
                    ),
                    const SizedBox(height: 4),
                    if (!room.isRead)
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
