import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/digital_content.dart';

class CatalogService {
  CatalogService({http.Client? client}) : _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 15);
  static const _searchFields = [
    'identifier',
    'title',
    'mediatype',
    'year',
    'subject',
    'collection',
    'series',
    'season',
    'episode',
  ];

  final http.Client _client;

  void close() => _client.close();

  Future<List<DigitalContent>> fetchContents({
    DigitalContentCategory? category,
    int limit = 28,
  }) async {
    if (category != null) {
      return _fetchCategory(category, limit);
    }

    final perCategoryLimit = (limit / 7).ceil();
    final categories = [
      DigitalContentCategory.movies,
      DigitalContentCategory.tvSeries,
      DigitalContentCategory.videos,
      DigitalContentCategory.documents,
      DigitalContentCategory.software,
      DigitalContentCategory.archives,
      DigitalContentCategory.music,
    ];
    final batches = await Future.wait(
      categories.map((category) => _fetchCategory(category, perCategoryLimit)),
    );
    final unique = <String, DigitalContent>{};
    for (final item in batches.expand((items) => items)) {
      unique.putIfAbsent(item.id, () => item);
    }
    return unique.values.toList();
  }

  Future<List<DigitalContent>> _fetchCategory(
    DigitalContentCategory category,
    int limit,
  ) async {
    final query = switch (category) {
      DigitalContentCategory.movies =>
        'mediatype:movies AND collection:feature_films',
      DigitalContentCategory.tvSeries =>
        'mediatype:movies AND collection:classic_tv',
      DigitalContentCategory.videos =>
        'mediatype:movies AND NOT collection:feature_films '
            'AND NOT collection:classic_tv',
      DigitalContentCategory.documents => 'mediatype:texts',
      DigitalContentCategory.software => 'mediatype:software',
      DigitalContentCategory.archives => 'mediatype:data',
      DigitalContentCategory.music => 'mediatype:audio',
      DigitalContentCategory.otherFiles => null,
    };
    if (query == null) return [];

    final uri = _searchUri(query, limit);
    final response = await _getJson(uri);
    final responseData = response['response'];
    if (responseData is! Map<String, dynamic> ||
        responseData['docs'] is! List) {
      throw const FormatException(
        'Format hasil pencarian Internet Archive tidak valid.',
      );
    }
    final documents = responseData['docs'] as List<dynamic>;
    final mapped = documents
        .whereType<Map<String, dynamic>>()
        .map(
          (document) =>
              DigitalContent.fromArchiveSearch(document, category: category),
        )
        .where((item) => item.category == category)
        .toList();
    return mapped;
  }

  Future<DigitalContentDetails> fetchDetails(String identifier) async {
    final encodedIdentifier = Uri.encodeComponent(identifier);
    final results = await Future.wait([
      _getJson(
        Uri.https('archive.org', '/metadata/$encodedIdentifier/metadata'),
      ),
      _getJson(
        Uri.https('archive.org', '/metadata/$encodedIdentifier/files', {
          'start': '0',
          'count': '100',
        }),
      ),
    ]);

    final metadataResponse = results[0]['result'];
    if (metadataResponse is! Map<String, dynamic>) {
      throw const FormatException(
        'Metadata item Internet Archive tidak valid.',
      );
    }
    final filesResponse = results[1]['result'];
    final files = filesResponse is List
        ? filesResponse
              .whereType<Map<String, dynamic>>()
              .map((file) => _parseFile(identifier, file))
              .whereType<DigitalContentFile>()
              .toList()
        : <DigitalContentFile>[];
    files.sort((a, b) {
      final aOriginal = a.source == 'original' ? 0 : 1;
      final bOriginal = b.source == 'original' ? 0 : 1;
      return aOriginal.compareTo(bOriginal);
    });

    return DigitalContentDetails(
      description: _asText(metadataResponse['description']),
      genre: _asText(metadataResponse['subject']),
      rights:
          _asText(metadataResponse['licenseurl']) ??
          _asText(metadataResponse['rights']),
      seriesTitle: _asText(metadataResponse['series']),
      season: _asText(metadataResponse['season']),
      episode: _asText(metadataResponse['episode']),
      files: files.take(30).toList(),
    );
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception(
        'Internet Archive merespons dengan status ${response.statusCode}.',
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Respons Internet Archive bukan objek JSON.');
    }
    return decoded;
  }

  Uri _searchUri(String query, int limit) {
    final fixedParameters = {
      'q': query,
      'rows': '$limit',
      'page': '1',
      'output': 'json',
    };
    final parameters = [
      for (final entry in fixedParameters.entries)
        '${Uri.encodeQueryComponent(entry.key)}=${Uri.encodeQueryComponent(entry.value)}',
      for (final field in _searchFields)
        'fl%5B%5D=${Uri.encodeQueryComponent(field)}',
    ].join('&');
    return Uri.parse('https://archive.org/advancedsearch.php?$parameters');
  }

  DigitalContentFile? _parseFile(String identifier, Map<String, dynamic> json) {
    final name = _asText(json['name']);
    if (name == null ||
        name.endsWith('_meta.xml') ||
        name.endsWith('_files.xml') ||
        name.endsWith('.torrent') ||
        name.contains('.thumbs/')) {
      return null;
    }
    final rawSize = json['size'];
    final size = rawSize is num ? rawSize.toInt() : int.tryParse('$rawSize');
    final format = _asText(json['format']) ?? _extension(name);
    final encodedName = name.split('/').map(Uri.encodeComponent).join('/');
    return DigitalContentFile(
      name: name,
      title: _asText(json['title']),
      format: format,
      fileSize: size,
      downloadUrl:
          'https://archive.org/download/${Uri.encodeComponent(identifier)}/$encodedName',
      source: _asText(json['source']),
    );
  }

  String? _asText(dynamic value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is num) return value.toString();
    if (value is List) {
      final values = value.map(_asText).whereType<String>().toList();
      if (values.isNotEmpty) return values.join(', ');
    }
    return null;
  }

  String? _extension(String name) {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return null;
    return name.substring(dot + 1).toUpperCase();
  }
}
