import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tapni_app/models/chat_message.dart';
import 'package:tapni_app/models/loyalty_card_design.dart';
import 'package:tapni_app/widgets/loyalty_card_design_renderer.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';

class ChatLinkCard extends StatelessWidget {
  final ChatCardPayload card;
  final bool isOutgoing;
  final VoidCallback? onTap;
  final Widget? footer;

  const ChatLinkCard({
    super.key,
    required this.card,
    this.isOutgoing = false,
    this.onTap,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final title = card.title;
    final subtitle = card.subtitle;
    final Object? rawDesign = card.kind == 'reward'
        ? (card.snapshot ?? const <String, dynamic>{})['design']
        : null;
    if (rawDesign is Map) {
      LoyaltyCardDesign? design;
      try {
        design = LoyaltyCardDesign.fromJson(
          Map<String, dynamic>.from(rawDesign),
        );
      } catch (_) {}
      if (design != null && design.hasLayers) {
        return Align(
          alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
          child: SizedBox(
            width: math.min(MediaQuery.sizeOf(context).width * 0.62, 280),
            child: Material(
              color: WaUi.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: BarqodyChrome.divider),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: LoyaltyCardDesignRenderer(
                          design: design,
                          borderRadius: 14,
                          shadows: const [],
                        ),
                      ),
                      if (footer != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(6, 4, 6, 2),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: footer,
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
    }
    return Align(
      alignment: isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: SizedBox(
        width: math.min(MediaQuery.sizeOf(context).width * 0.72, 320),
        child: Material(
          color: WaUi.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: BarqodyChrome.divider),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (card.imageUrl != null && card.imageUrl!.isNotEmpty)
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      card.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: WaUi.divider,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.image_outlined,
                          color: WaUi.promoIconFg,
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    height: 72,
                    color: BarqodyChrome.fieldFill,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.link_rounded,
                      size: 32,
                      color: WaUi.promoIconFg,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: WaUi.body.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: WaUi.caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: BarqodyChrome.divider),
                    ),
                  ),
                  child: Text(
                    'Open in app',
                    style: WaUi.body.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (footer != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: footer,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
