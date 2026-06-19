class DayPlanModel {
  final String? breakfastId;
  final String? lunchId;
  final String? dinnerId;

  const DayPlanModel({
    this.breakfastId,
    this.lunchId,
    this.dinnerId,
  });

  factory DayPlanModel.fromMap(Map<String, dynamic> map) {
    return DayPlanModel(
      breakfastId: map['breakfastId'] as String?,
      lunchId: map['lunchId'] as String?,
      dinnerId: map['dinnerId'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'breakfastId': breakfastId,
      'lunchId': lunchId,
      'dinnerId': dinnerId,
    };
  }

  DayPlanModel copyWith({
    String? breakfastId,
    String? lunchId,
    String? dinnerId,
  }) {
    return DayPlanModel(
      breakfastId: breakfastId ?? this.breakfastId,
      lunchId: lunchId ?? this.lunchId,
      dinnerId: dinnerId ?? this.dinnerId,
    );
  }
}