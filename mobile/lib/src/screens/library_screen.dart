import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';

import '../models/ebook.dart';
import '../services/ebook_api.dart';
import '../widgets/ebook_card.dart';
import 'reader_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({required this.api, super.key});

  final EbookApi api;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _searchController = TextEditingController();
  List<Ebook> _ebooks = const [];
  bool _loading = true;
  String? _error;
  String _query = '';
  String _fileType = 'ALL';
  EbookSort _sort = EbookSort.recent;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final ebooks = await widget.api.fetchEbooks(
        query: _query,
        sort: _sort,
        fileType: _fileType,
      );
      if (!mounted) return;
      setState(() => _ebooks = ebooks);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      _query = value;
      _load();
    });
  }

  Future<void> _upload() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'epub'],
      withData: true,
    );
    if (picked == null || picked.files.isEmpty) return;
    if (!mounted) return;

    final file = picked.files.single;
    final titleController = TextEditingController(
      text: file.name.replaceAll(RegExp(r'\.(pdf|epub)$', caseSensitive: false), ''),
    );
    final authorController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add ebook'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: authorController,
              decoration: const InputDecoration(labelText: 'Author'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Upload')),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await widget.api.uploadEbook(
        file: file,
        title: titleController.text.trim(),
        author: authorController.text.trim(),
      );
      await _load();
      _toast('Ebook uploaded');
    } catch (error) {
      _toast(error.toString());
    }
  }

  Future<void> _download(Ebook ebook) async {
    try {
      final file = await widget.api.download(ebook);
      await OpenFilex.open(file.path);
      _toast('Downloaded ${ebook.title}');
    } catch (error) {
      _toast(error.toString());
    }
  }

  Future<void> _delete(Ebook ebook) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete ebook?'),
        content: Text('${ebook.title} will be removed from your library.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await widget.api.delete(ebook);
      setState(() => _ebooks = _ebooks.where((item) => item.id != ebook.id).toList());
      _toast('Deleted ${ebook.title}');
    } catch (error) {
      _toast(error.toString());
    }
  }

  void _openReader(Ebook ebook) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReaderScreen(ebook: ebook)),
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital Ebook Library'),
        actions: [
          IconButton(
            tooltip: 'Upload ebook',
            icon: const Icon(Icons.upload_file),
            onPressed: _upload,
          ),
        ],
      ),
      body: Column(
        children: [
          _Toolbar(
            controller: _searchController,
            sort: _sort,
            fileType: _fileType,
            onSearch: _onSearch,
            onSortChanged: (sort) {
              setState(() => _sort = sort);
              _load();
            },
            onFileTypeChanged: (type) {
              setState(() => _fileType = type);
              _load();
            },
          ),
          Expanded(child: _content()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _upload,
        icon: const Icon(Icons.add),
        label: const Text('Add ebook'),
      ),
    );
  }

  Widget _content() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _MessageState(
        icon: Icons.wifi_off,
        title: 'Library unavailable',
        message: _error!,
        action: FilledButton(onPressed: _load, child: const Text('Try again')),
      );
    }

    if (_ebooks.isEmpty && _query.trim().isNotEmpty) {
      return const _MessageState(
        icon: Icons.search_off,
        title: 'No matching ebooks',
        message: 'Try a different title, author, or file name.',
      );
    }

    if (_ebooks.isEmpty) {
      return _MessageState(
        icon: Icons.menu_book,
        title: 'Your shelf is empty',
        message: 'Upload a PDF or EPUB to start building your library.',
        action: FilledButton.icon(
          onPressed: _upload,
          icon: const Icon(Icons.upload_file),
          label: const Text('Upload ebook'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
            sliver: SliverGrid.builder(
              itemCount: _ebooks.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 230,
                mainAxisSpacing: 26,
                crossAxisSpacing: 18,
                childAspectRatio: .67,
              ),
              itemBuilder: (context, index) {
                final ebook = _ebooks[index];
                return EbookCard(
                  ebook: ebook,
                  onOpen: () => _openReader(ebook),
                  onDownload: () => _download(ebook),
                  onDelete: () => _delete(ebook),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.controller,
    required this.sort,
    required this.fileType,
    required this.onSearch,
    required this.onSortChanged,
    required this.onFileTypeChanged,
  });

  final TextEditingController controller;
  final EbookSort sort;
  final String fileType;
  final ValueChanged<String> onSearch;
  final ValueChanged<EbookSort> onSortChanged;
  final ValueChanged<String> onFileTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xffead9be),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 360,
              child: SearchBar(
                controller: controller,
                leading: const Icon(Icons.search),
                hintText: 'Search title, author, or file name',
                onChanged: onSearch,
              ),
            ),
            SegmentedButton<EbookSort>(
              segments: const [
                ButtonSegment(value: EbookSort.recent, icon: Icon(Icons.schedule), label: Text('Recent')),
                ButtonSegment(value: EbookSort.title, icon: Icon(Icons.sort_by_alpha), label: Text('Title')),
                ButtonSegment(value: EbookSort.author, icon: Icon(Icons.person), label: Text('Author')),
              ],
              selected: {sort},
              onSelectionChanged: (value) => onSortChanged(value.first),
            ),
            DropdownButton<String>(
              value: fileType,
              items: const [
                DropdownMenuItem(value: 'ALL', child: Text('All files')),
                DropdownMenuItem(value: 'PDF', child: Text('PDF')),
                DropdownMenuItem(value: 'EPUB', child: Text('EPUB')),
              ],
              onChanged: (value) {
                if (value != null) onFileTypeChanged(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 14),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: 18),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
