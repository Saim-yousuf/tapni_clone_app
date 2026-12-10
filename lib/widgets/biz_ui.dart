import 'package:flutter/material.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';

class BizUi {
  BizUi._();

  static const Color pageBg = Color(0xFFF6F6F7);
  static const Color border = Color(0xFFEBEBEF);
  static const Color iconBg = Color(0xFFF2F2F5);
  static const Color muted = Color(0xFF7C7C85);
  static const Color liveFg = Color(0xFF1B6B3F);
  static const Color liveBg = Color(0xFFE6F5EC);
  static const Color draftFg = Color(0xFF8A5300);
  static const Color draftBg = Color(0xFFFFF3DD);
  static const Color danger = Color(0xFFD93A33);

  static BoxDecoration card = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: border),
  );

  static TextStyle title(double size, {Color color = Colors.black}) =>
      WaUi.toolsTitleOf(size: size, weight: FontWeight.w700, color: color);

  static TextStyle sub([double size = 12.5]) =>
      WaUi.body.copyWith(fontSize: size, height: 1.35, color: muted);
}

class BizSectionTitle extends StatelessWidget {
  const BizSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Text(text, style: BizUi.title(15)),
    );
  }
}

class BizGroup extends StatelessWidget {
  const BizGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: BizUi.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 64, color: BizUi.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class BizRow extends StatelessWidget {
  const BizRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle = '',
    this.onTap,
    this.trailing,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? BizUi.danger : Colors.black;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: danger ? const Color(0xFFFDEDEC) : BizUi.iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: BizUi.title(15, color: color)),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: BizUi.sub(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            trailing ??
                (onTap == null
                    ? const SizedBox.shrink()
                    : const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFFC2C2C9),
                      )),
          ],
        ),
      ),
    );
  }
}

class BizPill extends StatelessWidget {
  const BizPill({
    super.key,
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: WaUi.body.copyWith(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class BizSegment extends StatelessWidget {
  const BizSegment({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: BizUi.iconBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: i == index
                        ? const [
                            BoxShadow(
                              color: Color(0x14000000),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BizUi.title(
                      13,
                      color: i == index ? Colors.black : BizUi.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
