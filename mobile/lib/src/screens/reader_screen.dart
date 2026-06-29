import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../models/ebook.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({required this.ebook, super.key});

  final Ebook ebook;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final _controller = PdfViewerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ebook.title),
        actions: [
          IconButton(
            tooltip: 'Zoom in',
            onPressed: () => _controller.zoomLevel += .25,
            icon: const Icon(Icons.zoom_in),
          ),
          IconButton(
            tooltip: 'Zoom out',
            onPressed: () => _controller.zoomLevel = (_controller.zoomLevel - .25).clamp(1, 4),
            icon: const Icon(Icons.zoom_out),
          ),
        ],
      ),
      body: widget.ebook.fileType == 'PDF'
          ? SfPdfViewer.network(
              widget.ebook.readerUrl,
              controller: _controller,
              canShowPaginationDialog: true,
            )
          : const Center(
              child: Text('EPUB files can be downloaded. In-app EPUB reading is a known limitation.'),
            ),
    );
  }
}
