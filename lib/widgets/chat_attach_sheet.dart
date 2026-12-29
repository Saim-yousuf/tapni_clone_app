import 'package:flutter/material.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/chat_ui.dart';

class ChatAttachSheet extends StatelessWidget {
  final ValueChanged<String> onPickKind;

  const ChatAttachSheet({super.key, required this.onPickKind});

  @override
  Widget build(BuildContext context) {
    const media = [
      ('camera', 'Camera', Icons.photo_camera_rounded),
      ('image', 'Gallery', Icons.photo_rounded),
      ('video', 'Video', Icons.videocam_rounded),
      ('file', 'Document', Icons.insert_drive_file_rounded),
      ('voice', 'Audio', Icons.headphones_rounded),
    ];
    const barqody = [
      ('menu_item', 'Menu', Icons.restaurant_menu_outlined),
      ('product', 'Product', Icons.shopping_bag_outlined),
      ('service', 'Service', Icons.content_cut_outlined),
      ('portfolio', 'Portfolio', Icons.palette_outlined),
      ('coupon', 'Offer', Icons.local_offer_outlined),
      ('reward', 'Reward', Icons.card_giftcard_outlined),
      ('draw', 'Draw', Icons.celebration_outlined),
      ('profile', 'Profile', Icons.person_outline_rounded),
    ];

    return ChatSheet(
      title: 'Share',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                for (final item in media)
                  Expanded(
                    child: _MediaButton(
                      label: item.$2,
                      icon: item.$3,
                      onTap: () => onPickKind(item.$1),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 1, color: BarqodyChrome.divider),
            const SizedBox(height: 16),
            Text(
              'Share from BarQody',
              style: WaUi.toolsTitleOf(size: 15, weight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, box) {
                const columns = 4;
                final width = (box.maxWidth - 8 * (columns - 1)) / columns;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in barqody)
                      SizedBox(
                        width: width,
                        child: _Tile(
                          label: item.$2,
                          icon: item.$3,
                          onTap: () => onPickKind(item.$1),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _MediaButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(WaUi.radiusLg),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: WaUi.buttonDark,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: WaUi.label.copyWith(color: WaUi.primaryText),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _Tile({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BarqodyChrome.fieldFill,
      borderRadius: BorderRadius.circular(WaUi.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(WaUi.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          child: Column(
            children: [
              Icon(icon, size: 24, color: WaUi.primaryText),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: WaUi.label.copyWith(color: WaUi.primaryText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
