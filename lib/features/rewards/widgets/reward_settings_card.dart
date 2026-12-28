import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../theme/colors.dart';
import '../../../theme/radii.dart';
import '../../../theme/spacing.dart';
import '../../../theme/typography.dart';
import '../../events/data/event_repository.dart';
import '../../events/domain/admin_event.dart';
import '../domain/reward_milestone.dart';

/// Lets staff name the three prizes (50 / 80 / 100% of points) for one
/// event. Players see these names on the app's Rewards tab.
class RewardSettingsCard extends StatefulWidget {
  const RewardSettingsCard({super.key, required this.event, required this.possiblePoints});

  final AdminEvent event;
  final int possiblePoints;

  @override
  State<RewardSettingsCard> createState() => _RewardSettingsCardState();
}

class _RewardSettingsCardState extends State<RewardSettingsCard> {
  late final List<TextEditingController> _titles;
  late final List<TextEditingController> _descriptions;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titles = [for (final reward in widget.event.rewards) TextEditingController(text: reward.title)];
    _descriptions = [for (final reward in widget.event.rewards) TextEditingController(text: reward.description)];
  }

  @override
  void dispose() {
    for (final controller in [..._titles, ..._descriptions]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final rewards = [
      for (var i = 0; i < RewardMilestone.defaults.length; i++)
        RewardMilestone(
          percent: RewardMilestone.defaults[i].percent,
          title: _titles[i].text.trim().isEmpty ? RewardMilestone.defaults[i].title : _titles[i].text.trim(),
          description: _descriptions[i].text.trim(),
        ),
    ];
    try {
      await context.read<EventRepository>().updateRewards(widget.event.id, rewards);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prizes saved.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the prizes. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md20),
      decoration: BoxDecoration(color: AppColors.navyPanel, borderRadius: AppRadii.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Prizes', style: AppTypography.body(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(width: AppSpacing.sm12),
              Text(
                '${widget.possiblePoints} points available in this event',
                style: AppTypography.body(color: AppColors.creamDim),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving…' : 'Save prizes'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs8),
          for (var i = 0; i < RewardMilestone.defaults.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm14),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      '${RewardMilestone.defaults[i].percent}% · '
                      '${(RewardMilestone.defaults[i].percent * widget.possiblePoints / 100).ceil()} pts',
                      style: AppTypography.body(fontWeight: FontWeight.w700, color: AppColors.gold),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _titles[i],
                      style: AppTypography.body(),
                      decoration: InputDecoration(labelText: 'Prize', hintText: RewardMilestone.defaults[i].title),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm12),
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _descriptions[i],
                      style: AppTypography.body(),
                      decoration: const InputDecoration(labelText: 'Details shown to players (optional)'),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
