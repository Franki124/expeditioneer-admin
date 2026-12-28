/// One prize a player unlocks by collecting [percent]% of the points an
/// event offers. Mirrors the player app's `RewardMilestone`: the percents
/// are fixed (50 / 80 / 100) and each event names its prizes in the event
/// doc's `rewards` list.
class RewardMilestone {
  const RewardMilestone({required this.percent, required this.title, this.description = ''});

  final int percent;
  final String title;
  final String description;

  static const defaults = [
    RewardMilestone(percent: 50, title: 'First prize'),
    RewardMilestone(percent: 80, title: 'Second prize'),
    RewardMilestone(percent: 100, title: 'Third prize'),
  ];

  /// Always the three milestones in order; a missing or blank entry falls
  /// back to its default name.
  static List<RewardMilestone> listFromData(Object? raw) {
    final entries = raw is List ? raw.whereType<Map>().toList() : const <Map>[];
    return [
      for (final fallback in defaults)
        () {
          final match = entries.where((e) => (e['percent'] as num?)?.toInt() == fallback.percent).firstOrNull;
          final title = (match?['title'] as String?)?.trim() ?? '';
          return RewardMilestone(
            percent: fallback.percent,
            title: title.isEmpty ? fallback.title : title,
            description: (match?['description'] as String?)?.trim() ?? '',
          );
        }(),
    ];
  }

  Map<String, Object> toMap() => {'percent': percent, 'title': title, 'description': description};

  /// Whether [earnedPoints] out of [possiblePoints] reaches this milestone.
  bool isReachedBy(int earnedPoints, int possiblePoints) =>
      possiblePoints > 0 && earnedPoints * 100 >= percent * possiblePoints;
}
