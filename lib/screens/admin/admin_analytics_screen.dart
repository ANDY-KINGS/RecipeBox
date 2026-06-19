// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/user_provider.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  String _period = 'This Month';
  final List<String> _periods = ['This Week', 'This Month', 'All Time'];

  DateTime _getPeriodStart() {
    final now = DateTime.now();
    if (_period == 'This Week') {
      final weekday = now.weekday;
      final monday = now.subtract(Duration(days: weekday - 1));
      return DateTime(monday.year, monday.month, monday.day);
    } else if (_period == 'This Month') {
      return DateTime(now.year, now.month, 1);
    }
    return DateTime(2020, 1, 1); // All time
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final orange = const Color(0xFFE85D24);
    final secondaryBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final primaryText = isDark ? Colors.white : const Color(0xFF1E1E1E);
    final secondaryText = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final alternateColor = isDark ? Colors.grey.shade800 : Colors.grey.shade200;

    final recipeProvider = context.watch<RecipeProvider>();
    final userProvider = context.watch<UserProvider>();
    final myRecipes = recipeProvider.recipes
        .where((r) => r.createdBy == userProvider.currentUser!.uid)
        .toList();
    final myRecipeIds = myRecipes.map((r) => r.id).toSet();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Detailed Analytics',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Period Selector
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: alternateColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: _periods.map((p) {
                  final isSelected = _period == p;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _period = p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? orange : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : secondaryText,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // Revenue + Sales KPIs
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collectionGroup('purchases')
                  .snapshots(),
              builder: (context, snapshot) {
                double totalRevenue = 0;
                int totalSales = 0;
                final Map<String, double> revenueByRecipe = {};
                final Map<String, int> salesByRecipe = {};
                final periodStart = _getPeriodStart();

                if (snapshot.hasData) {
                  for (var doc in snapshot.data!.docs) {
                    final data = doc.data() as Map<String, dynamic>;
                    final recipeId = data['recipeId'] as String?;
                    if (recipeId == null || !myRecipeIds.contains(recipeId)) {
                      continue;
                    }
                    final paidAt = (data['paidAt'] as Timestamp?)?.toDate();
                    if (paidAt == null || paidAt.isBefore(periodStart)) {
                      continue;
                    }
                    final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
                    totalRevenue += amount;
                    totalSales++;
                    revenueByRecipe[recipeId] =
                        (revenueByRecipe[recipeId] ?? 0) + amount;
                    salesByRecipe[recipeId] =
                        (salesByRecipe[recipeId] ?? 0) + 1;
                  }
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // KPI Row
                    Row(
                      children: [
                        Expanded(
                          child: _kpiCard(
                            title: 'Revenue',
                            value:
                                'KES ${NumberFormat('#,##0').format(totalRevenue)}',
                            icon: Icons.payments_rounded,
                            color: Colors.green.shade600,
                            bg: secondaryBg,
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _kpiCard(
                            title: 'Sales',
                            value: '$totalSales',
                            icon: Icons.shopping_bag_rounded,
                            color: orange,
                            bg: secondaryBg,
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _kpiCard(
                            title: 'Avg Sale',
                            value: totalSales > 0
                                ? 'KES ${(totalRevenue / totalSales).toStringAsFixed(0)}'
                                : 'KES 0',
                            icon: Icons.trending_up_rounded,
                            color: Colors.blue.shade600,
                            bg: secondaryBg,
                            primaryText: primaryText,
                            secondaryText: secondaryText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Revenue Per Recipe
                    Text(
                      'Revenue Per Recipe',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (revenueByRecipe.isEmpty)
                      _emptyCard(
                        'No sales in this period',
                        secondaryBg,
                        secondaryText,
                      )
                    else
                      ...(() {
                        final sorted = revenueByRecipe.entries.toList()
                          ..sort((a, b) => b.value.compareTo(a.value));
                        final maxRev =
                            sorted.first.value.clamp(1, double.infinity);

                        return sorted.map((entry) {
                          final recipe = myRecipes
                              .where((r) => r.id == entry.key)
                              .firstOrNull;
                          final name = recipe?.name ?? entry.key;
                          final sales = salesByRecipe[entry.key] ?? 0;
                          final ratio = entry.value / maxRev;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: secondaryBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: alternateColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: primaryText,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'KES ${NumberFormat('#,##0').format(entry.value)}',
                                          style: GoogleFonts.poppins(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.green.shade600,
                                          ),
                                        ),
                                        Text(
                                          '$sales sales',
                                          style: GoogleFonts.inter(
                                            fontSize: 11,
                                            color: secondaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    backgroundColor: alternateColor,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(orange),
                                    minHeight: 6,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList();
                      }()),
                    const SizedBox(height: 24),

                    // All Recipes Overview
                    Text(
                      'All Recipes Overview',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (myRecipes.isEmpty)
                      _emptyCard(
                        'You have no recipes yet',
                        secondaryBg,
                        secondaryText,
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: secondaryBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: alternateColor),
                        ),
                        child: Column(
                          children: myRecipes.asMap().entries.map((entry) {
                            final i = entry.key;
                            final recipe = entry.value;
                            final rev = revenueByRecipe[recipe.id] ?? 0;
                            final sales = salesByRecipe[recipe.id] ?? 0;
                            return Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: orange.withOpacity(0.1),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${i + 1}',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.bold,
                                            color: orange,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              recipe.name,
                                              style: GoogleFonts.poppins(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: primaryText,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              recipe.isExotic
                                                  ? 'Exotic • KES ${recipe.price.toStringAsFixed(0)}'
                                                  : 'Free',
                                              style: GoogleFonts.inter(
                                                fontSize: 11,
                                                color: recipe.isExotic
                                                    ? orange
                                                    : Colors.green.shade600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            rev > 0
                                                ? 'KES ${NumberFormat('#,##0').format(rev)}'
                                                : '—',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: rev > 0
                                                  ? Colors.green.shade600
                                                  : secondaryText,
                                            ),
                                          ),
                                          Text(
                                            '$sales sales',
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              color: secondaryText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (i < myRecipes.length - 1)
                                  Divider(height: 1, color: alternateColor),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 32),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color bg,
    required Color primaryText,
    required Color secondaryText,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: primaryText,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            title,
            style: GoogleFonts.inter(fontSize: 10, color: secondaryText),
          ),
        ],
      ),
    );
  }

  Widget _emptyCard(String msg, Color bg, Color secondaryText) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Text(
        msg,
        style: GoogleFonts.inter(color: secondaryText, fontSize: 13),
      ),
    );
  }
}
