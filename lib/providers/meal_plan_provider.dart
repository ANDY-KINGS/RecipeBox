import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/meal_plan_model.dart';
import '../models/day_plan_model.dart';

class MealPlanProvider extends ChangeNotifier {
  MealPlanModel? _currentWeekPlan;

  MealPlanModel? get currentWeekPlan => _currentWeekPlan;

  static DateTime getMonday(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  Future<void> fetchWeek(String userId, DateTime weekStart) async {
    try {
      final weekId = DateFormat('yyyy-MM-dd').format(weekStart);
      final doc = await FirebaseFirestore.instance
          .collection('meal_plans')
          .doc(userId)
          .collection('weeks')
          .doc(weekId)
          .get();

      if (doc.exists) {
        _currentWeekPlan = MealPlanModel.fromMap(doc.id, doc.data()!);
      } else {
        _currentWeekPlan = MealPlanModel(
          id: weekId,
          userId: userId,
          weekStart: weekStart,
          days: {
            'monday': const DayPlanModel(),
            'tuesday': const DayPlanModel(),
            'wednesday': const DayPlanModel(),
            'thursday': const DayPlanModel(),
            'friday': const DayPlanModel(),
            'saturday': const DayPlanModel(),
            'sunday': const DayPlanModel(),
          },
        );
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching meal plan: $e');
    }
  }

  Future<void> assignMeal(
    String userId,
    DateTime weekStart,
    String day,
    String slot,
    String recipeId,
  ) async {
    try {
      final weekId = DateFormat('yyyy-MM-dd').format(weekStart);
      final dayPlan = _currentWeekPlan?.days[day] ?? const DayPlanModel();
      DayPlanModel updatedDay;

      switch (slot) {
        case 'breakfast':
          updatedDay = dayPlan.copyWith(breakfastId: recipeId);
          break;
        case 'lunch':
          updatedDay = dayPlan.copyWith(lunchId: recipeId);
          break;
        case 'dinner':
          updatedDay = dayPlan.copyWith(dinnerId: recipeId);
          break;
        default:
          return;
      }

      final updatedDays = Map<String, DayPlanModel>.from(
        _currentWeekPlan?.days ?? {},
      );
      updatedDays[day] = updatedDay;

      _currentWeekPlan = MealPlanModel(
        id: weekId,
        userId: userId,
        weekStart: weekStart,
        days: updatedDays,
      );

      await FirebaseFirestore.instance
          .collection('meal_plans')
          .doc(userId)
          .collection('weeks')
          .doc(weekId)
          .set(_currentWeekPlan!.toMap());

      notifyListeners();
    } catch (e) {
      debugPrint('Error assigning meal: $e');
    }
  }

  Future<void> clearSlot(
    String userId,
    DateTime weekStart,
    String day,
    String slot,
  ) async {
    try {
      final weekId = DateFormat('yyyy-MM-dd').format(weekStart);
      final dayPlan = _currentWeekPlan?.days[day] ?? const DayPlanModel();
      DayPlanModel updatedDay;

      switch (slot) {
        case 'breakfast':
          updatedDay = dayPlan.copyWith(breakfastId: null);
          break;
        case 'lunch':
          updatedDay = dayPlan.copyWith(lunchId: null);
          break;
        case 'dinner':
          updatedDay = dayPlan.copyWith(dinnerId: null);
          break;
        default:
          return;
      }

      final updatedDays = Map<String, DayPlanModel>.from(
        _currentWeekPlan?.days ?? {},
      );
      updatedDays[day] = updatedDay;

      _currentWeekPlan = MealPlanModel(
        id: weekId,
        userId: userId,
        weekStart: weekStart,
        days: updatedDays,
      );

      await FirebaseFirestore.instance
          .collection('meal_plans')
          .doc(userId)
          .collection('weeks')
          .doc(weekId)
          .set(_currentWeekPlan!.toMap());

      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing slot: $e');
    }
  }

  Future<void> clearAllSlots(String uid, DateTime weekStart) async {}
}
