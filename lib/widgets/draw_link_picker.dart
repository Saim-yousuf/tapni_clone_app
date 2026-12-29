import 'package:flutter/material.dart';
import 'package:tapni_app/models/draw_models.dart';
import 'package:tapni_app/utils/draw_social_links.dart';
import 'package:tapni_app/widgets/draw_ui_kit.dart';

Future<String?> pickDrawConditionLink(
  BuildContext context,
  DrawCondition condition,
) async {
  final links = drawConditionLinks(condition);
  if (links.length < 2) return condition.detail;
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Choose one', style: DrawRef.h2),
            const SizedBox(height: 8),
            for (final link in links)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                title: Text(link.label, style: DrawRef.body),
                subtitle: Text(
                  link.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: DrawRef.caption,
                ),
                trailing: const Icon(Icons.open_in_new_rounded, size: 20),
                onTap: () => Navigator.pop(ctx, link.url),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );
}
