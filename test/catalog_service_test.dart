import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:magnetflow/data/models/digital_content.dart';
import 'package:magnetflow/data/services/catalog_service.dart';

void main() {
  test('loads category-specific Internet Archive search results', () async {
    late Uri requestedUri;
    final service = CatalogService(
      client: MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode({
            'response': {
              'docs': [
                {
                  'identifier': 'demo-audio',
                  'title': 'Audio sample',
                  'mediatype': 'audio',
                  'year': 2020,
                },
              ],
            },
          }),
          200,
        );
      }),
    );
    addTearDown(service.close);

    final contents = await service.fetchContents(
      category: DigitalContentCategory.music,
      limit: 6,
    );

    expect(requestedUri.host, 'archive.org');
    expect(requestedUri.queryParameters['q'], 'mediatype:audio');
    expect(requestedUri.queryParameters['rows'], '6');
    expect(requestedUri.queryParametersAll['fl[]'], contains('identifier'));
    expect(contents.single.id, 'demo-audio');
    expect(contents.single.category, DigitalContentCategory.music);
    expect(contents.single.isSampleData, isFalse);
  });

  test(
    'loads file details with bounded file listing and download reference',
    () async {
      final service = CatalogService(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/metadata')) {
            return http.Response(
              jsonEncode({
                'result': {
                  'description': 'Sample description',
                  'subject': 'animation',
                  'licenseurl': 'https://creativecommons.org/licenses/by/3.0/',
                },
              }),
              200,
            );
          }
          expect(request.url.path, '/metadata/demo-item/files');
          expect(request.url.queryParameters['count'], '100');
          return http.Response(
            jsonEncode({
              'result': [
                {
                  'name': 'sample/video.mp4',
                  'format': 'MPEG4',
                  'size': '2048',
                  'source': 'original',
                },
                {'name': 'demo-item_meta.xml', 'source': 'metadata'},
              ],
            }),
            200,
          );
        }),
      );
      addTearDown(service.close);

      final details = await service.fetchDetails('demo-item');

      expect(details.description, 'Sample description');
      expect(details.rights, contains('creativecommons.org'));
      expect(details.files, hasLength(1));
      expect(details.files.single.fileSize, 2048);
      expect(
        details.files.single.downloadUrl,
        'https://archive.org/download/demo-item/sample/video.mp4',
      );
    },
  );

  test(
    'surfaces non-success status codes instead of returning empty data',
    () async {
      final service = CatalogService(
        client: MockClient((_) async => http.Response('unavailable', 503)),
      );
      addTearDown(service.close);

      await expectLater(
        service.fetchContents(category: DigitalContentCategory.documents),
        throwsA(isA<Exception>()),
      );
    },
  );
}
