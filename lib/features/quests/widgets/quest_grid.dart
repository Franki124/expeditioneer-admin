import 'dart:math';

import 'package:flutter/material.dart';

import '../../../theme/colors.dart';
import '../../../theme/radii.dart';
import '../../../theme/spacing.dart';
import '../../events/domain/admin_journal.dart';
import 'quest_card.dart';

/// Lays the event's quests out as a grid of cards, as many columns as the
/// window fits. Drag a card by its handle and drop it on another card to
/// move it into that card's place.
class QuestGrid extends StatelessWidget {
  const QuestGrid({
    super.key,
    required this.journals,
    required this.onMove,
    required this.onEdit,
    required this.onDelete,
    required this.onSaveToLibrary,
  });

  final List<AdminJournal> journals;

  /// Called with the dragged card's index and the index of the card it was
  /// dropped on.
  final void Function(int fromIndex, int toIndex) onMove;
  final void Function(AdminJournal journal) onEdit;
  final void Function(AdminJournal journal) onDelete;
  final Future<void> Function(AdminJournal journal) onSaveToLibrary;

  static const _minCardWidth = 340.0;
  static const _gap = AppSpacing.sm16;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = max(1, ((constraints.maxWidth + _gap) / (_minCardWidth + _gap)).floor());
        final cardWidth = (constraints.maxWidth - _gap * (columns - 1)) / columns;
        final rowCount = (journals.length / columns).ceil();
        return ListView.separated(
          itemCount: rowCount,
          separatorBuilder: (_, _) => const SizedBox(height: _gap),
          itemBuilder: (context, row) {
            final start = row * columns;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var column = 0; column < columns; column++) ...[
                    if (column > 0) const SizedBox(width: _gap),
                    Expanded(
                      child: start + column < journals.length
                          ? _buildCell(start + column, cardWidth)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCell(int index, double cardWidth) {
    final journal = journals[index];
    QuestCard card({Widget? dragHandle, bool highlighted = false}) => QuestCard(
          key: ValueKey(journal.id),
          index: index,
          journal: journal,
          dragHandle: dragHandle,
          highlighted: highlighted,
          onEdit: () => onEdit(journal),
          onDelete: () => onDelete(journal),
          onSaveToLibrary: () => onSaveToLibrary(journal),
        );

    final handle = Draggable<int>(
      data: index,
      feedback: Material(
        color: Colors.transparent,
        elevation: 8,
        shadowColor: Colors.black.withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
        child: SizedBox(width: cardWidth, child: IntrinsicHeight(child: card())),
      ),
      child: Tooltip(
        message: 'Drag to reorder',
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          child: Icon(Icons.drag_indicator, color: AppColors.creamDim),
        ),
      ),
    );

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != index,
      onAcceptWithDetails: (details) => onMove(details.data, index),
      builder: (context, candidates, _) => card(dragHandle: handle, highlighted: candidates.isNotEmpty),
    );
  }
}
