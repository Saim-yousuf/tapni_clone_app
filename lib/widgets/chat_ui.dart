import 'package:flutter/material.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';
import 'package:tapni_app/widgets/profile_photo_avatar.dart'
    show BarqodyProfilePhoto;

class ChatAvatar extends StatelessWidget {
  final String photoUrl;
  final double size;

  const ChatAvatar({super.key, required this.photoUrl, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: BarqodyProfilePhoto.networkOrPlaceholder(photoUrl: photoUrl),
      ),
    );
  }
}

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;
  final bool centerTitle;

  const ChatAppBar({
    super.key,
    required this.title,
    this.actions,
    this.centerTitle = true,
  });

  static Widget titleText(String text) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: WaUi.toolsTitleOf(size: 20, weight: FontWeight.w700),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 64,
      backgroundColor: WaUi.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      leadingWidth: 64,
      titleSpacing: 0,
      centerTitle: centerTitle,
      leading: Center(
        child: CircleBackButton(onTap: () => Navigator.of(context).pop()),
      ),
      title: title,
      actions: actions,
    );
  }
}

class ChatSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final double? heightFactor;

  const ChatSheet({
    super.key,
    required this.title,
    required this.child,
    this.heightFactor,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final fixed = heightFactor != null;
    return Container(
      height: fixed ? media.size.height * heightFactor! : null,
      constraints: BoxConstraints(maxHeight: media.size.height * 0.88),
      decoration: const BoxDecoration(
        color: WaUi.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BarqodyChrome.sheetRadius),
        ),
      ),
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: fixed ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(title: title),
            if (fixed) Expanded(child: child) else Flexible(child: child),
          ],
        ),
      ),
    );
  }
}

class ChatSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const ChatSearchField({
    super.key,
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(WaUi.radiusPill)),
      borderSide: BorderSide.none,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        style: WaUi.body,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: WaUi.body.copyWith(color: BarqodyChrome.secondaryText),
          isDense: true,
          filled: true,
          fillColor: BarqodyChrome.searchBg,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 22,
            color: BarqodyChrome.secondaryText,
          ),
          border: border,
          enabledBorder: border,
          focusedBorder: border,
        ),
      ),
    );
  }
}

class ChatRowTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback onTap;
  final Color titleColor;

  const ChatRowTile({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle = '',
    this.leading,
    this.trailing = const Icon(
      Icons.chevron_right_rounded,
      size: 22,
      color: BarqodyChrome.secondaryText,
    ),
    this.titleColor = WaUi.primaryText,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: BarqodyChrome.fieldFill,
      borderRadius: BorderRadius.circular(WaUi.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(WaUi.radiusLg),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: WaUi.body.copyWith(
                          fontWeight: FontWeight.w600,
                          color: titleColor,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: WaUi.caption.copyWith(fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ChatEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const ChatEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle = '',
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: BarqodyChrome.fieldFill,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: WaUi.primaryText),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: WaUi.toolsTitleOf(size: 17, weight: FontWeight.w700),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: WaUi.caption.copyWith(height: 1.4),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}

class ChatLoader extends StatelessWidget {
  final Color color;

  const ChatLoader({super.key, this.color = Colors.black});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
      ),
    );
  }
}
