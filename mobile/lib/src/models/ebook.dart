class Ebook {
  const Ebook({
    required this.id,
    required this.title,
    required this.author,
    required this.originalFilename,
    required this.fileType,
    required this.fileSizeLabel,
    required this.uploadedAt,
    required this.downloadUrl,
    required this.readerUrl,
  });

  final int id;
  final String title;
  final String author;
  final String originalFilename;
  final String fileType;
  final String fileSizeLabel;
  final DateTime uploadedAt;
  final String downloadUrl;
  final String readerUrl;

  factory Ebook.fromJson(Map<String, dynamic> json) {
    return Ebook(
      id: json['id'] as int,
      title: (json['raw_title'] ?? json['title']) as String,
      author: (json['raw_author'] ?? json['author']) as String,
      originalFilename: json['original_filename'] as String,
      fileType: json['file_type'] as String,
      fileSizeLabel: json['file_size_label'] as String,
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
      downloadUrl: json['download_url'] as String,
      readerUrl: json['reader_url'] as String,
    );
  }
}
