import 'package:flutter_test/flutter_test.dart';
import 'package:tapni_app/models/social_link.dart';
import 'package:tapni_app/utils/draw_social_links.dart';

void main() {
  test('facebook wave link becomes open_facebook with proper URL', () {
    final link = SocialLink(
      id: '1',
      platform: SocialPlatform.wave,
      customLabel: 'Facebook',
      value: 'myfbpage',
    );
    final opts = drawSocialOptionsFromLinks([link]);
    expect(opts.length, 1);
    expect(opts.first.kind, 'open_facebook');
    expect(opts.first.url, contains('facebook.com'));
  });

  test('snapchat link is included', () {
    final link = SocialLink(
      id: '2',
      platform: SocialPlatform.snapchat,
      value: 'mysnap',
    );
    final opts = drawSocialOptionsFromLinks([link]);
    expect(opts.length, 1);
    expect(opts.first.kind, 'open_snapchat');
    expect(opts.first.url, contains('snapchat.com'));
  });
}