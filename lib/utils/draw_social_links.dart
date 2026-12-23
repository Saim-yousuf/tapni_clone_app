import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/models/social_link.dart';

class DrawSocialLinkOption {
  const DrawSocialLinkOption({
    required this.id,
    required this.kind,
    required this.label,
    required this.url,
  });

  final String id;
  final String kind;
  final String label;
  final String url;
}

String? drawOpenKindForLink(
  SocialPlatform platform,
  String url, {
  String? label,
}) {
  final u = url.toLowerCase();
  final lab = (label ?? '').toLowerCase();
  if (u.contains('youtube.com') || u.contains('youtu.be')) {
    return 'open_youtube';
  }
  if (u.contains('facebook.com') ||
      u.contains('fb.watch') ||
      u.contains('fb.com') ||
      lab.contains('facebook')) {
    return 'open_facebook';
  }
  if (u.contains('instagram.com') || u.contains('threads.net')) {
    return 'open_instagram';
  }
  if (u.contains('tiktok.com')) return 'open_tiktok';
  if (u.contains('snapchat.com') || lab.contains('snapchat')) {
    return 'open_snapchat';
  }
  switch (platform) {
    case SocialPlatform.instagram:
    case SocialPlatform.threads:
      return 'open_instagram';
    case SocialPlatform.tiktok:
      return 'open_tiktok';
    case SocialPlatform.snapchat:
      return 'open_snapchat';
    default:
      return null;
  }
}

String drawSocialLaunchUrl(SocialLink link, String url, String kind) {
  final lower = url.toLowerCase();
  if (kind == 'open_facebook' &&
      !lower.contains('facebook') &&
      !lower.contains('fb.')) {
    final raw = link.value.trim().replaceFirst(RegExp(r'^@'), '');
    if (raw.isNotEmpty && !raw.startsWith('http')) {
      return 'https://facebook.com/$raw';
    }
  }
  return url;
}

List<DrawSocialLinkOption> drawSocialOptionsFromLinks(List<SocialLink> links) {
  final out = <DrawSocialLinkOption>[];
  var idx = 0;
  for (final link in links) {
    if (!link.isActive || !link.isPublic) continue;
    if (link.isCatalogLink || link.isBusinessWebsiteLink) continue;

    void addOption(String url, String label) {
      final trimmed = url.trim();
      if (trimmed.isEmpty || trimmed.startsWith('gallery:')) return;
      final kind = drawOpenKindForLink(
        link.platform,
        trimmed,
        label: link.platformName,
      );
      if (kind == null) return;
      final launchUrl = drawSocialLaunchUrl(link, trimmed, kind);
      out.add(
        DrawSocialLinkOption(
          id: 'link_${link.id ?? idx}_${idx++}',
          kind: kind,
          label: label,
          url: launchUrl,
        ),
      );
    }

    if (link.hasMultipleEntries || (link.entries != null && link.entries!.length > 1)) {
      for (final entry in link.publicEntries) {
        final url = link.urlForValue(entry.value);
        addOption(url, '${link.platformName} · ${entry.name}');
      }
    } else {
      addOption(link.fullUrl, link.platformName);
    }
  }
  return out;
}

List<DrawCondition> buildSocialGiveawayConditions({
  bool followBarqody = true,
  Iterable<DrawSocialLinkOption> selectedLinks = const [],
  bool inviteBonus = true,
}) {
  final conditions = <DrawCondition>[];
  if (followBarqody) {
    conditions.add(
      DrawCondition(
        id: 'follow',
        kind: 'follow_barqody',
        label: 'Follow on BarQody',
        required: true,
      ),
    );
  }
  for (final opt in selectedLinks) {
    conditions.add(
      DrawCondition(
        id: opt.id,
        kind: opt.kind,
        label: 'Visit ${opt.label}',
        detail: opt.url,
        required: true,
      ),
    );
  }
  if (inviteBonus) {
    conditions.add(
      DrawCondition(
        id: 'invite',
        kind: 'invite_friend',
        label: 'Invite a friend',
        required: false,
        bonusEntries: 1,
        maxBonus: 5,
      ),
    );
  }
  return conditions;
}