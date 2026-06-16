class Subscription {
  const Subscription({
    required this.planCode,
    required this.status,
    this.periodEnd,
  });
  final String planCode;
  final String status;
  final DateTime? periodEnd;

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
    planCode: json['plan_code'] as String,
    status: json['status'] as String,
    periodEnd: json['current_period_end'] == null
        ? null
        : DateTime.parse(json['current_period_end'] as String),
  );
}
