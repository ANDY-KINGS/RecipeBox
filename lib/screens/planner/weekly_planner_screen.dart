import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/grocery_provider.dart';
import '../../widgets/meal_slot_tile.dart';
import 'grocery_list_screen.dart';

class WeeklyPlannerScreen extends StatefulWidget {
  const WeeklyPlannerScreen({super.key});

  @override
  State<WeeklyPlannerScreen> createState() => _WeeklyPlannerScreenState();
}

class _WeeklyPlannerScreenState extends State<WeeklyPlannerScreen> {
  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    _weekStart = MealPlanProvider.getMonday(DateTime.now());
    _fetchWeek();
  }

  void _fetchWeek() {
    final userProvider = context.read<UserProvider>();
    context.read<MealPlanProvider>().fetchWeek(
      userProvider.currentUser!.uid,
      _weekStart,
    );
  }

  void _previousWeek() {
    setState(() {
      _weekStart = _weekStart.subtract(const Duration(days: 7));
      _fetchWeek();
    });
  }

  void _nextWeek() {
    setState(() {
      _weekStart = _weekStart.add(const Duration(days: 7));
      _fetchWeek();
    });
  }

  void _showRecipePicker(String day, String slot) {
    final recipeProvider = context.read<RecipeProvider>();
    final userProvider = context.read<UserProvider>();
    final mealPlanProvider = context.read<MealPlanProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          expand: false,
          builder: (ctx, scrollCtrl) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Pick a Recipe',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: recipeProvider.recipes.length,
                    itemBuilder: (ctx, index) {
                      final recipe = recipeProvider.recipes[index];
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            recipe.imageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 50,
                              height: 50,
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.restaurant, size: 24),
                            ),
                          ),
                        ),
                        title: Text(
                          recipe.name,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          recipe.category,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                        onTap: () async {
                          await mealPlanProvider.assignMeal(
                            userProvider.currentUser!.uid,
                            _weekStart,
                            day,
                            slot,
                            recipe.id,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mealPlanProvider = context.watch<MealPlanProvider>();
    final plan = mealPlanProvider.currentWeekPlan;

    final weekEnd = _weekStart.add(const Duration(days: 6));
    final dateFormat = DateFormat('d MMM');
    final days = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              'Meal Planner',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            Text(
              '${dateFormat.format(_weekStart)} – ${dateFormat.format(weekEnd)}',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _previousWeek,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            onPressed: _nextWeek,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      body: plan == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: days.length,
              itemBuilder: (context, index) {
                final day = days[index];
                final dayPlan = plan.days[day];
                final date = _weekStart.add(Duration(days: index));

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 6),
                      child: Row(
                        children: [
                          Text(
                            '${day[0].toUpperCase()}${day.substring(1)}',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            dateFormat.format(date),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    MealSlotTile(
                      recipeId: dayPlan?.breakfastId,
                      slotName: 'Breakfast',
                      onTap: () => _showRecipePicker(day, 'breakfast'),
                      onClear: () {
                        context.read<MealPlanProvider>().clearSlot(
                          context.read<UserProvider>().currentUser!.uid,
                          _weekStart,
                          day,
                          'breakfast',
                        );
                      },
                    ),
                    MealSlotTile(
                      recipeId: dayPlan?.lunchId,
                      slotName: 'Lunch',
                      onTap: () => _showRecipePicker(day, 'lunch'),
                      onClear: () {
                        context.read<MealPlanProvider>().clearSlot(
                          context.read<UserProvider>().currentUser!.uid,
                          _weekStart,
                          day,
                          'lunch',
                        );
                      },
                    ),
                    MealSlotTile(
                      recipeId: dayPlan?.dinnerId,
                      slotName: 'Dinner',
                      onTap: () => _showRecipePicker(day, 'dinner'),
                      onClear: () {
                        context.read<MealPlanProvider>().clearSlot(
                          context.read<UserProvider>().currentUser!.uid,
                          _weekStart,
                          day,
                          'dinner',
                        );
                      },
                    ),
                  ],
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: () {
              if (plan != null) {
                context.read<GroceryProvider>().generateList(
                  plan,
                  context.read<RecipeProvider>().recipes,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GroceryListScreen()),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE85D24),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.shopping_cart_outlined, size: 18),
            label: Text(
              'Generate Grocery List',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
