import 'dart:async';

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/shop_search.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';

export '../data/shop_search.dart';

/// One-column shop picker: text field plus a matching list (not overlay chips).
class ShopNameField extends StatefulWidget {
  const ShopNameField({
    super.key,
    required this.controller,
    required this.shops,
    required this.onChanged,
    this.searchOtherShops,
  });

  final TextEditingController controller;
  final List<ShopRow> shops;
  final VoidCallback onChanged;
  final Future<List<ShopRow>> Function(String query)? searchOtherShops;

  @override
  State<ShopNameField> createState() => _ShopNameFieldState();
}

class _ShopNameFieldState extends State<ShopNameField> {
  Timer? _debounce;
  List<ShopRow> _others = const [];
  int _searchToken = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onTextChanged(String _) {
    widget.onChanged();
    _scheduleOtherSearch();
  }

  void _scheduleOtherSearch() {
    _debounce?.cancel();
    final text = widget.controller.text;
    if (ownCatalogMatchesQuery(widget.shops, text) || text.trim().isEmpty) {
      if (_others.isNotEmpty) {
        setState(() => _others = const []);
      }
      return;
    }
    if (widget.searchOtherShops == null) return;
    _debounce = Timer(const Duration(milliseconds: 280), () {
      unawaited(_loadOthers(text));
    });
  }

  Future<void> _loadOthers(String text) async {
    final search = widget.searchOtherShops;
    if (search == null) return;
    final token = ++_searchToken;
    try {
      final rows = await search(text);
      if (!mounted || token != _searchToken) return;
      if (ownCatalogMatchesQuery(widget.shops, widget.controller.text)) {
        setState(() => _others = const []);
        return;
      }
      setState(() => _others = rows);
    } catch (_) {
      if (!mounted || token != _searchToken) return;
      setState(() => _others = const []);
    }
  }

  void _pick(ShopRow shop) {
    final line = shopLineName(shop, appLanguageOf(context));
    widget.controller.text = line;
    widget.controller.selection = TextSelection.collapsed(
      offset: line.length,
    );
    widget.onChanged();
    if (_others.isNotEmpty) {
      setState(() => _others = const []);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final suggestions = shopLoggerSuggestions(
      ownShops: widget.shops,
      otherShops: _others,
      query: widget.controller.text,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          onChanged: _onTextChanged,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: tr(context, (l) => l.shop, 'Shop'),
            hintText: tr(context, (l) => l.shopHint, 'English or 中文'),
            prefixIcon: Icon(
              Icons.storefront_outlined,
              size: 20,
              color: tokens.muted,
            ),
            isDense: true,
          ),
        ),
        if (suggestions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Material(
              color: tokens.surfaceAlt.withValues(alpha: 0.65),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: tokens.borderColor),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < suggestions.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: tokens.borderColor),
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 2,
                      ),
                      minLeadingWidth: 24,
                      leading: Icon(
                        Icons.storefront_outlined,
                        size: 18,
                        color: tokens.muted,
                      ),
                      title: Text(
                        shopLineName(
                          suggestions[i].shop,
                          appLanguageOf(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: suggestions[i].createdByAnotherUser
                          ? Text(
                              tr(
                                context,
                                (l) => l.createdByAnotherUser,
                                kCreatedByAnotherUserSubtitle,
                              ),
                            )
                          : null,
                      onTap: () => _pick(suggestions[i].shop),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
