import 'package:flutter/material.dart';

import '../data/models.dart';
import '../l10n/chrome.dart';

/// One line for the current language. Never two lines.
class ShopNameText extends StatelessWidget {
  const ShopNameText({
    super.key,
    required this.shop,
    this.nameStyle,
  });

  final ShopRow shop;
  final TextStyle? nameStyle;

  @override
  Widget build(BuildContext context) {
    return Text(
      shopLineName(shop, appLanguageOf(context)),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: nameStyle ??
          const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
    );
  }
}
