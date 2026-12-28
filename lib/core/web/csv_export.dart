import 'dart:convert';
import 'dart:typed_data';

import '../../features/events/domain/admin_participant.dart';
import '../../features/rewards/domain/reward_milestone.dart';
import 'browser_download.dart';

void exportParticipantsCsv({
  required String eventName,
  required List<AdminParticipant> participants,
  required int possiblePoints,
  required List<RewardMilestone> rewards,
}) {
  final rewardHeaders = [for (final reward in rewards) _escape('${reward.percent}% ${reward.title}')];
  final buffer = StringBuffer(
    ['Name', 'Points', 'Possible Points', 'Progress %', ...rewardHeaders, 'Quests Collected', 'Last Scan', 'Joined']
        .join(','),
  )..writeln();
  for (final participant in participants) {
    final progress = possiblePoints <= 0 ? 0 : (participant.totalPoints * 100 / possiblePoints).floor().clamp(0, 100);
    buffer.writeln([
      _escape(participant.displayName),
      '${participant.totalPoints}',
      '$possiblePoints',
      '$progress',
      for (final reward in rewards)
        participant.rewardsClaimed.contains(reward.percent)
            ? 'handed over'
            : (reward.isReachedBy(participant.totalPoints, possiblePoints) ? 'reached' : ''),
      '${participant.collectedCount}',
      participant.lastScanAt?.toIso8601String() ?? '',
      participant.joinedAt.toIso8601String(),
    ].join(','));
  }
  downloadBytes(
    bytes: Uint8List.fromList(utf8.encode(buffer.toString())),
    filename: '${_safeFilename(eventName)}-rewards.csv',
    mimeType: 'text/csv',
  );
}

String _escape(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

String _safeFilename(String raw) => raw.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
