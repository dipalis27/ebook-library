import 'package:ebook_library/src/models/ebook.dart';
import 'package:ebook_library/src/screens/library_screen.dart';
import 'package:ebook_library/src/services/ebook_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeEbookApi extends EbookApi {
  FakeEbookApi(this.items) : super(baseUrl: 'http://example.test/api');

  final List<Ebook> items;
  String lastQuery = '';
  var deleted = <int>[];

  @override
  Future<List<Ebook>> fetchEbooks({
    String query = '',
    EbookSort sort = EbookSort.recent,
    String? fileType,
  }) async {
    lastQuery = query;
    return items
        .where((ebook) => query.isEmpty || ebook.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<void> delete(Ebook ebook) async {
    deleted.add(ebook.id);
  }
}

void main() {
  testWidgets('renders the empty shelf state', (tester) async {
    await tester.pumpWidget(MaterialApp(home: LibraryScreen(api: FakeEbookApi(const []))));
    await tester.pumpAndSettle();

    expect(find.text('Your shelf is empty'), findsOneWidget);
    expect(find.text('Upload ebook'), findsWidgets);
  });

  testWidgets('renders ebook cards', (tester) async {
    final api = FakeEbookApi([_ebook(title: 'Pragmatic Rails')]);

    await tester.pumpWidget(MaterialApp(home: LibraryScreen(api: api)));
    await tester.pumpAndSettle();

    expect(find.text('Pragmatic Rails'), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsOneWidget);
  });

  testWidgets('debounces search and shows no result state', (tester) async {
    final api = FakeEbookApi([_ebook(title: 'Pragmatic Rails')]);

    await tester.pumpWidget(MaterialApp(home: LibraryScreen(api: api)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(SearchBar), 'missing');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(api.lastQuery, 'missing');
    expect(find.text('No matching ebooks'), findsOneWidget);
  });

  testWidgets('asks before deleting', (tester) async {
    final api = FakeEbookApi([_ebook(title: 'Pragmatic Rails')]);

    await tester.pumpWidget(MaterialApp(home: LibraryScreen(api: api)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete ebook?'), findsOneWidget);
  });
}

Ebook _ebook({required String title}) {
  return Ebook(
    id: 1,
    title: title,
    author: 'Ada Lovelace',
    originalFilename: 'book.pdf',
    fileType: 'PDF',
    fileSizeLabel: '12 KB',
    uploadedAt: DateTime(2026, 1, 1),
    downloadUrl: 'http://example.test/api/ebooks/1/download',
    readerUrl: 'http://example.test/api/ebooks/1/download',
  );
}
