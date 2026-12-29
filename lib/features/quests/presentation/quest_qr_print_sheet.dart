import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/web/browser_download.dart';
import '../../events/domain/admin_journal.dart';

/// Phase-1 "cut-sheet": a printable grid of QR codes for every quest that
/// has an asset attached, via the browser's own print dialog.
class QuestQrPrintSheet extends StatelessWidget {
  const QuestQrPrintSheet({super.key, required this.journals, required this.eventName});

  final List<AdminJournal> journals;
  final String eventName;

  /// Four tiles per row in a strip about as wide as an A4 / Letter page at
  /// 96 dpi. The browser prints the page as drawn, without laying it out
  /// again for paper, so anything wider would be cut off at the right edge.
  static const _sheetWidth = 728.0;
  static const _tileWidth = 176.0;
  static const _tileHeight = 206.0;

  @override
  Widget build(BuildContext context) {
    final printable = journals.where((j) => j.hasAsset && j.manualCode != null).toList();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: Text('Print QR codes — $eventName'),
        actions: [IconButton(icon: const Icon(Icons.print), tooltip: 'Print', onPressed: printCurrentPage)],
      ),
      body: printable.isEmpty
          ? const Center(
              child: Text('No quests with an attached asset yet.', style: TextStyle(color: Colors.black54)),
            )
          : Align(
              alignment: Alignment.topLeft,
              child: Container(
                width: _sheetWidth + 32,
                padding: const EdgeInsets.all(16),
                // Fixed-size tiles packed together, the same however wide the
                // window is, so the sheet on screen is what ends up on paper.
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: _tileWidth,
                    mainAxisExtent: _tileHeight,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: printable.length,
                  itemBuilder: (context, index) => _QrTile(journal: printable[index]),
                ),
              ),
            ),
    );
  }
}

/// One cut-out tile: QR code, quest name and the manual code, inside a light
/// thin outline to cut along.
class _QrTile extends StatelessWidget {
  const _QrTile({required this.journal});

  final AdminJournal journal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black26),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          QrImageView(data: journal.manualCode!, size: 132, padding: const EdgeInsets.all(4)),
          const SizedBox(height: 6),
          Text(
            journal.title,
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700, fontSize: 13, height: 1.2),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Text(
            journal.manualCode!,
            style: const TextStyle(
              color: Colors.black87,
              fontFamily: 'monospace',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
