import 'package:flutter_test/flutter_test.dart';
import 'package:magnetflow/data/models/digital_content.dart';

void main() {
  test(
    'maps optional Internet Archive metadata without requiring movie data',
    () {
      final content = DigitalContent.fromArchiveSearch({
        'identifier': 'sample-document',
        'title': 'Panduan',
        'mediatype': 'texts',
        'subject': ['manual', 'education'],
      }, category: DigitalContentCategory.documents);

      expect(content.id, 'sample-document');
      expect(content.category, DigitalContentCategory.documents);
      expect(content.genre, 'manual, education');
      expect(content.year, isNull);
      expect(content.fileFormat, isNull);
      expect(content.isSampleData, isFalse);
    },
  );

  test('detects an episode only from metadata present in the source title', () {
    final content = DigitalContent.fromArchiveSearch({
      'identifier': 'series-episode',
      'title': 'Example Series - S02E03',
    }, category: DigitalContentCategory.videos);

    expect(content.category, DigitalContentCategory.tvSeries);
    expect(content.seriesTitle, 'Example Series');
    expect(content.season, '02');
    expect(content.episode, '03');
  });

  test('sample series explicitly marks its example episodes', () {
    final series = sampleDigitalCatalog.firstWhere(
      (item) => item.category == DigitalContentCategory.tvSeries,
    );

    expect(series.isSampleData, isTrue);
    expect(series.files, hasLength(2));
    expect(series.files.every((file) => file.isSampleData), isTrue);
  });
}
