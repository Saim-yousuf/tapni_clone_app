import 'package:flutter/material.dart';
import 'package:tapni_app/widgets/cached_app_image.dart';

class StampCard extends StatelessWidget {
  final String title;
  final String? businessName;
  final String? photo;
  final String rule;
  final String reward;
  final int total;
  final int done;
  final VoidCallback? onTap;
  final double? width;

  const StampCard({
    super.key,
    required this.title,
    this.businessName,
    this.photo,
    required this.rule,
    required this.reward,
    required this.total,
    this.done = 0,
    this.onTap,
    this.width,
  });

  static const _soft = Color(0xB3FFFFFF);
  static const _maxDots = 12;

  @override
  Widget build(BuildContext context) {
    final filled = done.clamp(0, total);
    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF34343A), Color(0xFF0B0B0C)],
            ),
            border: Border.all(color: const Color(0x1FFFFFFF)),
            borderRadius: BorderRadius.circular(22),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _avatar(),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if ((businessName ?? '').isNotEmpty)
                              Text(
                                businessName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _soft,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (done > 0)
                        Text(
                          '$filled/$total',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _progress(filled),
                  const SizedBox(height: 14),
                  Text(
                    rule,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _soft, fontSize: 12),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$total stamps = $reward',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatar() {
    const fallback = ColoredBox(
      color: Color(0x1FFFFFFF),
      child: Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 20),
    );
    final url = photo ?? '';
    return ClipOval(
      child: SizedBox(
        width: 38,
        height: 38,
        child: url.isEmpty
            ? fallback
            : CachedAppImage(
                url: url,
                width: 38,
                height: 38,
                fit: BoxFit.cover,
                placeholder: fallback,
                error: fallback,
              ),
      ),
    );
  }

  Widget _progress(int filled) {
    if (total > _maxDots) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          minHeight: 10,
          value: total == 0 ? 0 : filled / total,
          backgroundColor: const Color(0x29FFFFFF),
          color: Colors.white,
        ),
      );
    }
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        for (var i = 0; i < total; i++)
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < filled ? Colors.white : Colors.transparent,
              border: Border.all(color: const Color(0x66FFFFFF)),
            ),
            child: Icon(
              i == total - 1
                  ? Icons.card_giftcard_rounded
                  : Icons.check_rounded,
              size: 15,
              color: i < filled
                  ? Colors.black
                  : (i == total - 1 ? Colors.white : const Color(0x40FFFFFF)),
            ),
          ),
      ],
    );
  }
}
