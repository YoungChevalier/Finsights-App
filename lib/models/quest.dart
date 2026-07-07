class Quest {
  final str id;
  final str templateId;
  final str name;
  final str description;
  final int durationDays;
  final Map<str, dynamic> reward;
  final str status; // ACTIVE, COMPLETED, SUGGESTED
  final double progress; // 0.0 to 1.0

  Quest({
    required this.id,
    required this.templateId,
    required this.name,
    required this.description,
    required this.durationDays,
    required this.reward,
    required this.status,
    required this.progress,
  });

  factory Quest.fromJson(Map<str, dynamic> json, {str statusOverride = 'SUGGESTED'}) {
    return Quest(
      id: json['_id'] ?? '',
      templateId: json['template_id'],
      name: json['name'],
      description: json['description'],
      durationDays: json['duration_days'],
      reward: json['reward'],
      status: json['status'] ?? statusOverride,
      progress: (json['progress'] ?? 0.0).toDouble(),
    );
  }
}
