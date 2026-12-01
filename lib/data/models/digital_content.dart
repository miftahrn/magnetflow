enum DigitalContentCategory {
  movies,
  tvSeries,
  videos,
  documents,
  software,
  archives,
  music,
  otherFiles,
}

extension DigitalContentCategoryLabel on DigitalContentCategory {
  String get label => switch (this) {
    DigitalContentCategory.movies => 'Film',
    DigitalContentCategory.tvSeries => 'Serial TV',
    DigitalContentCategory.videos => 'Video',
    DigitalContentCategory.documents => 'Dokumen',
    DigitalContentCategory.software => 'Software',
    DigitalContentCategory.archives => 'Arsip',
    DigitalContentCategory.music => 'Musik',
    DigitalContentCategory.otherFiles => 'File lain',
  };
}

class DigitalContent {
  const DigitalContent({
    required this.id,
    required this.title,
    required this.category,
    this.description,
    this.thumbnailUrl,
    this.year,
    this.genre,
    this.fileName,
    this.fileFormat,
    this.fileSize,
    this.downloadUrl,
    this.source = 'Internet Archive',
    this.isSampleData = false,
    this.seriesTitle,
    this.season,
    this.episode,
    this.files = const [],
  });

  final String id;
  final String title;
  final String? description;
  final DigitalContentCategory category;
  final String? thumbnailUrl;
  final String? year;
  final String? genre;
  final String? fileName;
  final String? fileFormat;
  final int? fileSize;
  final String? downloadUrl;
  final String source;
  final bool isSampleData;
  final String? seriesTitle;
  final String? season;
  final String? episode;
  final List<DigitalContentFile> files;

  factory DigitalContent.fromArchiveSearch(
    Map<String, dynamic> json, {
    required DigitalContentCategory category,
  }) {
    final id = _asText(json['identifier']) ?? 'unknown-item';
    final title = _asText(json['title']) ?? id;
    final explicitSeries = _asText(json['series']);
    final season = _asText(json['season']);
    final episode = _asText(json['episode']);
    final titleEpisode = _episodeFromTitle(title);
    final isMovieContent = {
      DigitalContentCategory.movies,
      DigitalContentCategory.tvSeries,
      DigitalContentCategory.videos,
    }.contains(category);
    final isSeries =
        isMovieContent &&
        (explicitSeries != null ||
            season != null ||
            episode != null ||
            titleEpisode != null);

    return DigitalContent(
      id: id,
      title: title,
      category: isSeries ? DigitalContentCategory.tvSeries : category,
      thumbnailUrl: 'https://archive.org/services/img/$id',
      year: _asText(json['year']),
      genre: _asText(json['subject']),
      seriesTitle: explicitSeries ?? titleEpisode?.$1,
      season: season ?? titleEpisode?.$2,
      episode: episode ?? titleEpisode?.$3,
    );
  }

  static (String, String, String)? _episodeFromTitle(String title) {
    final match = RegExp(
      r'^(.*?)\s*[- ]\s*(?:S|V)(\d{1,2})E(\d{1,3})\b',
      caseSensitive: false,
    ).firstMatch(title);
    if (match == null) return null;
    final seriesTitle = match[1]?.trim() ?? '';
    if (seriesTitle.isEmpty) return null;
    return (seriesTitle, match[2]!, match[3]!);
  }

  static String? _asText(dynamic value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is num) return value.toString();
    if (value is List) {
      final values = value.map(_asText).whereType<String>().toList();
      if (values.isNotEmpty) return values.join(', ');
    }
    return null;
  }
}

class DigitalContentFile {
  const DigitalContentFile({
    required this.name,
    this.title,
    this.format,
    this.fileSize,
    this.downloadUrl,
    this.source,
    this.isSampleData = false,
    this.isEpisode = false,
  });

  final String name;
  final String? title;
  final String? format;
  final int? fileSize;
  final String? downloadUrl;
  final String? source;
  final bool isSampleData;
  final bool isEpisode;

  String get displayName => title?.trim().isNotEmpty == true ? title! : name;
}

class DigitalContentDetails {
  const DigitalContentDetails({
    this.description,
    this.genre,
    this.rights,
    this.seriesTitle,
    this.season,
    this.episode,
    this.files = const [],
  });

  final String? description;
  final String? genre;
  final String? rights;
  final String? seriesTitle;
  final String? season;
  final String? episode;
  final List<DigitalContentFile> files;
}

const sampleDigitalCatalog = <DigitalContent>[
  DigitalContent(
    id: 'sample-public-film',
    title: 'Film Pendek Contoh',
    description:
        'Contoh konten video untuk demonstrasi katalog MagnetFlow Lite.',
    category: DigitalContentCategory.movies,
    year: '2024',
    genre: 'Film pendek',
    source: 'Katalog contoh MagnetFlow',
    isSampleData: true,
    files: [
      DigitalContentFile(
        name: 'film_pendek_contoh.mp4',
        format: 'MP4',
        fileSize: 84 * 1024 * 1024,
        isSampleData: true,
      ),
    ],
  ),
  DigitalContent(
    id: 'sample-series',
    title: 'Serial Demo',
    description: 'Serial fiktif untuk memperagakan daftar episode. Seluruh episode di bawah adalah data contoh.',
    category: DigitalContentCategory.tvSeries,
    source: 'Katalog contoh MagnetFlow',
    isSampleData: true,
    seriesTitle: 'Serial Demo',
    season: '1',
    files: [
      DigitalContentFile(
        name: 'serial_demo_s01e01.mp4',
        title: 'Episode contoh 01',
        format: 'MP4',
        fileSize: 42 * 1024 * 1024,
        isSampleData: true,
        isEpisode: true,
      ),
      DigitalContentFile(
        name: 'serial_demo_s01e02.mp4',
        title: 'Episode contoh 02',
        format: 'MP4',
        fileSize: 46 * 1024 * 1024,
        isSampleData: true,
        isEpisode: true,
      ),
    ],
  ),
  DigitalContent(
    id: 'sample-video',
    title: 'Video Tutorial Contoh',
    description: 'Video tutorial fiktif untuk simulasi antrean.',
    category: DigitalContentCategory.videos,
    source: 'Katalog contoh MagnetFlow',
    isSampleData: true,
    files: [
      DigitalContentFile(
        name: 'tutorial_contoh.mp4',
        format: 'MP4',
        fileSize: 28 * 1024 * 1024,
        isSampleData: true,
      ),
    ],
  ),
  DigitalContent(
    id: 'sample-document',
    title: 'Panduan Praktikum',
    description: 'Dokumen PDF contoh untuk pengujian UI dan antrean.',
    category: DigitalContentCategory.documents,
    year: '2025',
    source: 'Katalog contoh MagnetFlow',
    isSampleData: true,
    files: [
      DigitalContentFile(
        name: 'panduan_praktikum.pdf',
        format: 'PDF',
        fileSize: 3 * 1024 * 1024,
        isSampleData: true,
      ),
    ],
  ),
  DigitalContent(
    id: 'sample-software',
    title: 'Utilitas Contoh',
    description: 'Paket utilitas fiktif untuk demo kategori software.',
    category: DigitalContentCategory.software,
    source: 'Katalog contoh MagnetFlow',
    isSampleData: true,
    files: [
      DigitalContentFile(
        name: 'utilitas_contoh.zip',
        format: 'ZIP',
        fileSize: 18 * 1024 * 1024,
        isSampleData: true,
      ),
    ],
  ),
  DigitalContent(
    id: 'sample-archive',
    title: 'Arsip Foto Contoh',
    description: 'Arsip ZIP fiktif untuk demonstrasi manajemen berkas.',
    category: DigitalContentCategory.archives,
    source: 'Katalog contoh MagnetFlow',
    isSampleData: true,
    files: [
      DigitalContentFile(
        name: 'arsip_foto_contoh.zip',
        format: 'ZIP',
        fileSize: 12 * 1024 * 1024,
        isSampleData: true,
      ),
    ],
  ),
  DigitalContent(
    id: 'sample-music',
    title: 'Instrumental Contoh',
    description: 'Audio fiktif untuk demonstrasi kategori musik.',
    category: DigitalContentCategory.music,
    source: 'Katalog contoh MagnetFlow',
    isSampleData: true,
    files: [
      DigitalContentFile(
        name: 'instrumental_contoh.mp3',
        format: 'MP3',
        fileSize: 8 * 1024 * 1024,
        isSampleData: true,
      ),
    ],
  ),
  DigitalContent(
    id: 'sample-other',
    title: 'Berkas Contoh Lainnya',
    description: 'Berkas data fiktif untuk kategori file lainnya.',
    category: DigitalContentCategory.otherFiles,
    source: 'Katalog contoh MagnetFlow',
    isSampleData: true,
    files: [
      DigitalContentFile(
        name: 'data_contoh.bin',
        format: 'BIN',
        fileSize: 1024 * 1024,
        isSampleData: true,
      ),
    ],
  ),
];
