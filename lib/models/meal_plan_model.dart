import 'package:cloud_firestore/cloud_firestore.dart';
import 'day_plan_model.dart';

class MealPlanModel {
  final String id;
  final String userId;
  final DateTime weekStart;
  final Map<String, DayPlanModel> days;

  const MealPlanModel({
    required this.id,
    required this.userId,
    required this.weekStart,
    required this.days,
  });

  factory MealPlanModel.fromMap(String id, Map<String, dynamic> map) {
    final daysMap = <String, DayPlanModel>{};
    final daysData = map['days'] as Map<String, dynamic>?;
    if (daysData != null) {
      for (final entry in daysData.entries) {
        daysMap[entry.key] =
            DayPlanModel.fromMap(entry.value as Map<String, dynamic>);
      }
    }
    return MealPlanModel(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      weekStart: (map['weekStart'] as Timestamp?)?.toDate() ?? DateTime.now(),
      days: daysMap,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'weekStart': Timestamp.fromDate(weekStart),
      'days': days.map((key, value) => MapEntry(key, value.toMap())),
    };
  }
}