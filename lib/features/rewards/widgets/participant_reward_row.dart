import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../theme/colors.dart';
import '../../../theme/radii.dart';
import '../../../theme/spacing.dart';
import '../../../theme/typography.dart';
import '../../events/data/participant_repository.dart';
import '../../events/domain/admin_participant.dart';
import '../domain/reward_milestone.dart';

/// One participant's progress towards the event's prizes, with a toggle per
/// reached milestone to record that the prize was handed over.
class ParticipantRewardRow extends StatelessWidget {
  const ParticipantRewardRow({
    super.key,
    required this.eventId,
    required this.participant,
    required this.possiblePoints,
    required this.rewards,
  });

  final String eventId;
  final AdminParticipant participant;
  final int possiblePoints;
  final List<RewardMilestone> rewards;

  Future<void> _toggle(BuildContext context, RewardMilestone reward, bool claimed) async {
    try {
      await context.read<ParticipantRepository>().setRewardClaimed(
            eventId: eventId,
            participantId: participant.uid,
            percent: reward.percent,
            claimed: claimed,
          );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update the prize. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fraction = possiblePoints <= 0 ? 0.0 : (participant.totalPoints / possiblePoints).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs8),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md20, vertical: AppSpacing.sm12),
      decoration: BoxDecoration(color: AppColors.navyPanel, borderRadius: AppRadii.card),
      child: Row(
        children: [
          SizedBox(
            width: 200,
            child: Text(
              participant.displayName,
              style: AppTypography.body(fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 110,
            child: Text(
              '${participant.totalPoints} / $possiblePoints',
              style: AppTypography.body(fontWeight: FontWeight.w700, color: AppColors.gold),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: AppRadii.button,
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 8,
                    color: AppColors.gold,
                    backgroundColor: AppColors.navyPanel2,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs4),
                Text('${(fraction * 100).floor()}%', style: AppTypography.body(fontSize: 12, color: AppColors.creamDim)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md20),
          for (final reward in rewards) ...[
            _PrizeChip(
              reward: reward,
              reached: reward.isReachedBy(participant.totalPoints, possiblePoints),
              claimed: participant.rewardsClaimed.contains(reward.percent),
              onChanged: (claimed) => _toggle(context, reward, claimed),
            ),
            const SizedBox(width: AppSpacing.xs8),
          ],
        ],
      ),
    );
  }
}

class _PrizeChip extends StatelessWidget {
  const _PrizeChip({required this.reward, required this.reached, required this.claimed, required this.onChanged});

  final RewardMilestone reward;
  final bool reached;
  final bool claimed;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final String tooltip;
    if (claimed) {
      tooltip = '${reward.title} handed over. Click to undo.';
    } else if (reached) {
      tooltip = '${reward.title} unlocked. Click once it has been handed over.';
    } else {
      tooltip = '${reward.title} not reached yet.';
    }
    return Tooltip(
      message: tooltip,
      child: FilterChip(
        label: Text('${reward.percent}%'),
        avatar: Icon(
          claimed ? Icons.check_circle : (reached ? Icons.card_giftcard : Icons.lock_outline),
          size: 16,
          color: claimed ? AppColors.teal : (reached ? AppColors.gold : AppColors.creamDim),
        ),
        showCheckmark: false,
        selected: claimed,
        // A prize already handed over can always be unticked, even if the
        // player's points later dropped (e.g. a corrected bonus).
        onSelected: reached || claimed ? onChanged : null,
      ),
    );
  }
}
