import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';

import '../models/ebook.dart';

enum EbookSort { recent, title, author }

class EbookApiException implements Exception {
  EbookApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class EbookApi {
  EbookApi({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  factory EbookApi.local() {
    const fromDefine = String.fromEnvironment('API_BASE_URL');
    return EbookApi(
      baseUrl: fromDefine.isEmpty ? 'http://localhost:3000/api' : fromDefine,
    );
  }

  final String baseUrl;
  final http.Client _client;

  Future<List<Ebook>> fetchEbooks({
    String query = '',
    EbookSort sort = EbookSort.recent,
    String? fileType,
  }) async {
    final endpoint = query.trim().isEmpty ? '/ebooks' : '/ebooks/search';
    final uri = Uri.parse('$baseUrl$endpoint').replace(queryParameters: {
      if (query.trim().isNotEmpty) 'q': query.trim(),
      if (sort != EbookSort.recent) 'sort': sort.name,
      if (fileType != null && fileType != 'ALL') 'file_type': fileType,
    });

    final response = await _client.get(uri);
    final body = _decode(response);
    return (body['data'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(Ebook.fromJson)
        .toList();
  }

  Future<Ebook> uploadEbook({
    required PlatformFile file,
    required String title,
    required String author,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/ebooks'));
    request.fields['title'] = title;
    request.fields['author'] = author;

    if (file.bytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          file.bytes!,
          filename: file.name,
          contentType: _contentTypeFor(file.name),
        ),
      );
    } else if (file.path != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path!,
          contentType: _contentTypeFor(file.name),
        ),
      );
    } else {
      throw EbookApiException('This platform did not provide a readable file path.');
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final body = _decode(response);

    if (response.statusCode != 201) {
      throw EbookApiException(_errorMessage(body));
    }

    return Ebook.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<File> download(Ebook ebook) async {
    final response = await _client.get(Uri.parse(ebook.downloadUrl));
    if (response.statusCode != 200) {
      throw EbookApiException('Download failed. Please try again.');
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/${ebook.originalFilename}');
    await file.writeAsBytes(response.bodyBytes);
    return file;
  }

  Future<void> delete(Ebook ebook) async {
    final response = await _client.delete(Uri.parse('$baseUrl/ebooks/${ebook.id}'));
    if (response.statusCode != 204) {
      throw EbookApiException('Could not delete ${ebook.title}.');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);
    if (response.statusCode >= 400) {
      throw EbookApiException(_errorMessage(decoded as Map<String, dynamic>));
    }
    return decoded as Map<String, dynamic>;
  }

  String _errorMessage(Map<String, dynamic> body) {
    final errors = body['errors'];
    if (errors is List && errors.isNotEmpty) return errors.join('\n');
    return body['error'] as String? ?? 'Something went wrong.';
  }

  MediaType _contentTypeFor(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.epub')) return MediaType('application', 'epub+zip');
    return MediaType('application', 'pdf');
  }
}
