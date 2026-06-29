import 'package:flutter/material.dart';

import 'src/screens/library_screen.dart';
import 'src/services/ebook_api.dart';

void main() {
  runApp(const EbookLibraryApp());
}

class EbookLibraryApp extends StatelessWidget {
  const EbookLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digital Ebook Library',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff7a4f2a),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xfff6efe3),
        fontFamily: 'Roboto',
      ),
      home: LibraryScreen(api: EbookApi.local()),
    );
  }
}
