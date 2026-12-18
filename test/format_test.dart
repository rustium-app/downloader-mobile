import 'package:flutter_test/flutter_test.dart';
import 'package:rustium_downloader/format.dart' as f;

void main() {
  test('sizes read like the desktop app', () {
    expect(f.size(512), '512 B');
    expect(f.size(589000000), '589 MB');
    expect(f.size(1200000000), '1.20 GB');
    expect(f.size(null), 'Unknown size');
    expect(f.speed(11300000), '11.3 MB/s');
  });

  test('times are short', () {
    expect(f.eta(53), '53 s');
    expect(f.eta(64), '1 min 4 s');
    expect(f.eta(7260), '2 h 1 min');
  });

  test('links are sorted by what they are', () {
    expect(f.linkKind('https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.12.tar.xz'), f.LinkKind.web);
    expect(f.linkKind('magnet:?xt=urn:btih:abc'), f.LinkKind.magnet);
    expect(f.linkKind('https://www.youtube.com/watch?v=jNQXAC9IVRw'), f.LinkKind.video);
    expect(f.linkKind('https://youtu.be/jNQXAC9IVRw'), f.LinkKind.video);
    expect(f.linkKind('not a link'), f.LinkKind.none);
    expect(f.linkKind('ftp://example.com/a'), f.LinkKind.none);
  });

  test('the first link is found in shared text', () {
    expect(f.firstLink('Look at this https://example.com/file.zip today'), 'https://example.com/file.zip');
    expect(f.firstLink('magnet:?xt=urn:btih:abc&dn=x'), 'magnet:?xt=urn:btih:abc&dn=x');
    expect(f.firstLink('nothing here'), isNull);
  });
}
