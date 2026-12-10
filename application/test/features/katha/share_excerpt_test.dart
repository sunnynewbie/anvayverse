import 'package:bhaktivaani/features/katha/domain/entities/content_block.dart';
import 'package:bhaktivaani/features/katha/domain/entities/scene_helpers.dart';
import 'package:flutter_test/flutter_test.dart';

KathaContentBlock _block(ContentBlockType type, String text) =>
    KathaContentBlock(id: text, type: type, text: text);

void main() {
  test('uses the first paragraph, not a heading or a quote', () {
    final excerpt = shareExcerpt([
      _block(ContentBlockType.heading, 'Scene 1'),
      _block(ContentBlockType.quote, 'A quote'),
      _block(ContentBlockType.paragraph, 'Once upon a time.'),
      _block(ContentBlockType.paragraph, 'Second.'),
    ]);
    expect(excerpt, 'Once upon a time.');
  });

  test('a long paragraph is cut at a word with an ellipsis', () {
    final long = List.filled(60, 'wisdom').join(' ');
    final excerpt = shareExcerpt([_block(ContentBlockType.paragraph, long)])!;
    expect(excerpt.length, lessThanOrEqualTo(221));
    expect(excerpt.endsWith('…'), isTrue);
    expect(excerpt.substring(0, excerpt.length - 1).endsWith('wisdom'), isTrue);
  });

  test('a scene with no running text has no excerpt', () {
    expect(shareExcerpt([_block(ContentBlockType.heading, 'Only a title')]), isNull);
    expect(shareExcerpt(const []), isNull);
  });
}
