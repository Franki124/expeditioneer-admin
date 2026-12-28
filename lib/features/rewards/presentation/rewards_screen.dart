import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/web/csv_export.dart';
import '../../../theme/colors.dart';
import '../../../theme/radii.dart';
import '../../../theme/spacing.dart';
import '../../../theme/typography.dart';
import '../../events/data/journal_repository.dart';
import '../../events/data/participant_repository.dart';
import '../../events/domain/admin_event.dart';
import '../../events/domain/admin_journal.dart';
import '../../events/domain/admin_participant.dart';
import '../../events/widgets/event_picker.dart';
import '../widgets/participant_reward_row.dart';
import '../widgets/reward_settings_card.dart';

/// Replaces the leaderboard: name each event's prizes, see who has reached
/// which milestone, and tick off prizes as they're handed over.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rewards', style: AppTypography.display(fontSize: 24)),
              const SizedBox(height: AppSpacing.md20),
              Expanded(
                child: EventPicker(builder: (context, event) => _EventRewards(key: ValueKey(event.id), event: event)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventRewards extends StatelessWidget {
  const _EventRewards({super.key, required this.event});

  final AdminEvent event;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AdminJournal>>(
      stream: context.read<JournalRepository>().watchJournals(event.id),
      builder: (context, journalsSnapshot) {
        if (!journalsSnapshot.hasData) return const Center(child: CircularProgressIndicator());
        // A quiz's `points` is already the sum of its questions' points.
        final possiblePoints = journalsSnapshot.data!.fold<int>(0, (total, j) => total + j.points);
        return StreamBuilder<List<AdminParticipant>>(
          stream: context.read<ParticipantRepository>().watchByPoints(event.id),
          builder: (context, snapshot) {
            final participants = snapshot.data ?? const <AdminParticipant>[];
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: RewardSettingsCard(event: event, possiblePoints: possiblePoints)),
                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md20)),
                SliverToBoxAdapter(
                  child: _SummaryRow(event: event, participants: participants, possiblePoints: possiblePoints),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm12)),
                if (participants.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg32),
                      child: Center(
                        child: Text(
                          'No one has joined "${event.name}" yet.',
                          style: AppTypography.body(color: AppColors.creamDim),
                        ),
                      ),
                    ),
                  )
                else
                  SliverList.builder(
                    itemCount: participants.length,
                    itemBuilder: (context, index) => ParticipantRewardRow(
                      eventId: event.id,
                      participant: participants[index],
                      possiblePoints: possiblePoints,
                      rewards: event.rewards,
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.event, required this.participants, required this.possiblePoints});

  final AdminEvent event;
  final List<AdminParticipant> participants;
  final int possiblePoints;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: AppSpacing.xs8,
            runSpacing: AppSpacing.xs8,
            children: [
              for (final reward in event.rewards)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm12, vertical: AppSpacing.xs6),
                  decoration: BoxDecoration(color: AppColors.navyPanel, borderRadius: AppRadii.button),
                  child: Text(
                    '${reward.percent}% ${reward.title}: '
                    '${participants.where((p) => reward.isReachedBy(p.totalPoints, possiblePoints)).length} reached, '
                    '${participants.where((p) => p.rewardsClaimed.contains(reward.percent)).length} handed over',
                    style: AppTypography.body(fontSize: 13, color: AppColors.creamDim),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm12),
        OutlinedButton.icon(
          onPressed: participants.isEmpty
              ? null
              : () => exportParticipantsCsv(
                    eventName: event.name,
                    participants: participants,
                    possiblePoints: possiblePoints,
                    rewards: event.rewards,
                  ),
          icon: const Icon(Icons.download, size: 18),
          label: const Text('Export CSV'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.cream,
            side: BorderSide(color: AppColors.cream.withValues(alpha: 0.3)),
            shape: RoundedRectangleBorder(borderRadius: AppRadii.button),
          ),
        ),
      ],
    );
  }
}
