import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ebook.dart';

class EbookCard extends StatelessWidget {
  const EbookCard({
    required this.ebook,
    required this.onOpen,
    required this.onDownload,
    required this.onDelete,
    super.key,
  });

  final Ebook ebook;
  final VoidCallback onOpen;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = _coverColors(ebook.id);
    return Column(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onOpen,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(colors: colors),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 12, offset: Offset(0, 8)),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 16, color: Colors.black.withValues(alpha: .16)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ebook.title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ebook.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .88),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${ebook.fileType} · ${ebook.fileSizeLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Colors.brown.shade900,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Container(
          height: 16,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: const BoxDecoration(
            color: Color(0xff8b5a2b),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(6)),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 3))],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat.yMMMd().format(ebook.uploadedAt),
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            IconButton(
              tooltip: 'Read',
              onPressed: onOpen,
              icon: const Icon(Icons.chrome_reader_mode),
            ),
            IconButton(
              tooltip: 'Download',
              onPressed: onDownload,
              icon: const Icon(Icons.download),
            ),
            IconButton(
              tooltip: 'Delete',
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ],
    );
  }

  List<Color> _coverColors(int seed) {
    const palettes = [
      [Color(0xff795548), Color(0xff4e342e)],
      [Color(0xff00695c), Color(0xff003d33)],
      [Color(0xff5d4037), Color(0xff2f1b16)],
      [Color(0xff455a64), Color(0xff263238)],
      [Color(0xff8d6e63), Color(0xff4e342e)],
    ];
    return palettes[seed % palettes.length];
  }
}
