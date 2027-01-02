import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../data/hangouts.dart';
import '../data/models.dart';
import '../data/social.dart';
import '../data/tea_repository.dart';
import '../data/tea_types.dart';
import '../l10n/chrome.dart';
import '../grading/grade.dart';
import '../theme/tokens.dart';
import '../widgets/base_toggles.dart';
import '../widgets/percent_slider.dart';
import '../widgets/shop_name_field.dart';
import '../widgets/new_catalog_dialogs.dart';
import '../widgets/tea_type_chip.dart';
import '../data/toppings_layout.dart';
import '../widgets/grade_picker.dart';
import '../widgets/logger_toppings_picker.dart';
import '../widgets/with_companions_line.dart';

String drinkLoggerTitle({required bool editing, BuildContext? context}) {
  if (context == null) {
    return editing ? 'Edit drink' : 'Log a drink';
  }
  return editing
      ? tr(context, (l) => l.editDrink, 'Edit drink')
      : tr(context, (l) => l.logDrink, 'Log a drink');
}

const kFixedLevelLabel = 'Fixed';

bool loggerCanSave({
  required String shop,
  required String tea,
  required String priceText,
  required LetterGrade? grade,
  required bool sugarFixed,
  required bool iceFixed,
  required double sugar,
  required double ice,
  required bool saving,
}) {
  final price = double.tryParse(priceText.trim());
  final sugarOk = sugarFixed || (sugar >= 0 && sugar <= 100);
  final iceOk = iceFixed || (ice >= 0 && ice <= 100);
  return shop.trim().isNotEmpty &&
      tea.trim().isNotEmpty &&
      price != null &&
      price >= 0 &&
      grade != null &&
      sugarOk &&
      iceOk &&
      !saving;
}

class DrinkLoggerScreen extends StatefulWidget {
  const DrinkLoggerScreen({
    super.key,
    required this.repo,
    this.entryId,
    this.hangoutPrefill,
  });

  final TeaRepository repo;
  final String? entryId;
  final HangoutLogPrefill? hangoutPrefill;

  bool get isEditing => entryId != null && entryId!.isNotEmpty;

  @override
  State<DrinkLoggerScreen> createState() => _DrinkLoggerScreenState();
}

class _DrinkLoggerScreenState extends State<DrinkLoggerScreen> {
  final _shop = TextEditingController();
  final _tea = TextEditingController();
  final _price = TextEditingController();
  final _notes = TextEditingController();
  final _teaTypeNote = TextEditingController();

  DateTime _day = DateTime.now();
  bool _milk = false;
  bool _fruit = false;
  String? _teaTypeId;
  late double _sugar;
  late double _ice;
  bool _sugarFixed = false;
  bool _iceFixed = false;
  bool _defaultsApplied = false;
  bool _touchedLevels = false;
  LetterGrade? _grade;
  LetterGrade? _ratingTea;
  LetterGrade? _ratingToppings;
  LetterGrade? _ratingTaste;
  LetterGrade? _ratingPrice;
  final _selected = <String>{};
  bool _saving = false;
  String? _banner;
  bool _hydratedEdit = false;
  bool _missingEdit = false;
  bool _hangoutApplied = false;
  final _companionIds = <String>{};
  List<DirectoryProfile> _friends = const [];

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      _sugar = 50;
      _ice = 50;
      _defaultsApplied = true;
      _hydrateEditIfNeeded(notify: false);
    } else {
      final account = widget.repo.account;
      if (account != null) {
        _sugar = account.defaultSugarPercent.toDouble();
        _ice = account.defaultIcePercent.toDouble();
        _defaultsApplied = true;
      } else {
        _sugar = 50;
        _ice = 50;
      }
    }
    widget.repo.addListener(_onRepo);
    _loadFriends();
    _applyHangoutPrefill();
  }

  void _onRepo() {
    if (widget.isEditing) {
      _hydrateEditIfNeeded();
      return;
    }
    _applyDefaultsIfNeeded();
  }

  DrinkEntryRow? _existingEntry() {
    final id = widget.entryId;
    if (id == null) return null;
    final entries = widget.repo.profile?.entries ?? const <DrinkEntryRow>[];
    for (final e in entries) {
      if (e.id == id) return e;
    }
    return null;
  }

  void _hydrateEditIfNeeded({bool notify = true}) {
    if (_hydratedEdit) return;
    final entry = _existingEntry();
    if (entry == null) {
      if (widget.repo.profile != null &&
          !widget.repo.loading &&
          widget.repo.loadError == null) {
        _missingEdit = true;
        if (notify && mounted) setState(() {});
      }
      return;
    }
    final language = widget.repo.account?.appLanguage ?? AppLanguage.mix;
    _shop.text = entry.shop == null
        ? ''
        : shopLineName(entry.shop!, language);
    _tea.text = entry.teaName;
    _price.text = entry.price == entry.price.roundToDouble()
        ? entry.price.round().toString()
        : entry.price.toString();
    _notes.text = entry.notes ?? '';
    _day = DateTime(
      entry.loggedAt.year,
      entry.loggedAt.month,
      entry.loggedAt.day,
    );
    final toggles = togglesFromDrinkType(entry.drinkType);
    _milk = toggles.milk;
    _fruit = toggles.fruit;
    _teaTypeId = entry.teaTypeId;
    _teaTypeNote.text = entry.teaTypeNote ?? '';
    _sugarFixed = entry.sugarLevel == null;
    _iceFixed = entry.iceLevel == null;
    _sugar = snapPercent(entry.sugarLevel ?? 50).toDouble();
    _ice = snapPercent(entry.iceLevel ?? 50).toDouble();
    _grade = entry.letter;
    _ratingTea = entry.teaRating;
    _ratingToppings = entry.toppingsRating;
    _ratingTaste = entry.tasteRating;
    _ratingPrice = entry.priceRating;
    _selected
      ..clear()
      ..addAll(entry.toppings.map((t) => t.id));
    _companionIds
      ..clear()
      ..addAll(entry.companions.map((c) => c.userId));
    _hydratedEdit = true;
    _missingEdit = false;
    _defaultsApplied = true;
    _touchedLevels = true;
    if (notify && mounted) setState(() {});
  }

  void _applyDefaultsIfNeeded() {
    if (widget.isEditing || _defaultsApplied || _touchedLevels) return;
    final account = widget.repo.account;
    if (account == null || !mounted) return;
    setState(() {
      _sugar = account.defaultSugarPercent.toDouble();
      _ice = account.defaultIcePercent.toDouble();
      _defaultsApplied = true;
    });
  }

  @override
  void dispose() {
    widget.repo.removeListener(_onRepo);
    _shop.dispose();
    _tea.dispose();
    _price.dispose();
    _notes.dispose();
    _teaTypeNote.dispose();
    super.dispose();
  }

  bool get _canSave => loggerCanSave(
    shop: _shop.text,
    tea: _tea.text,
    priceText: _price.text,
    grade: _grade,
    sugarFixed: _sugarFixed,
    iceFixed: _iceFixed,
    sugar: _sugar,
    ice: _ice,
    saving: _saving,
  );

  List<ToppingRow> get _catalog => widget.repo.toppings;

  String get _drinkType => drinkTypeFromToggles(milk: _milk, fruit: _fruit);

  List<TeaTypeRow> get _typeCatalog {
    final live = widget.repo.teaTypes;
    if (live.isNotEmpty) return live;
    return [
      for (final s in newUserTeaTypeSeeds)
        TeaTypeRow(
          id: 'seed:${s.name}',
          name: s.name,
          userId: null,
          isPrimary: s.isPrimary,
          isUserAdded: false,
          colorHex: s.colorHex,
        ),
    ];
  }

  Future<void> _loadFriends() async {
    try {
      final directory = await widget.repo.loadDirectory();
      final friendships = await widget.repo.loadFriendships();
      final me = widget.repo.userId ?? '';
      if (!mounted) return;
      setState(() {
        _friends = acceptedFriendsOnly(
          me: me,
          friendships: friendships,
          directory: directory,
        );
      });
    } catch (_) {}
  }

  void _applyHangoutPrefill() {
    final prefill = widget.hangoutPrefill;
    if (prefill == null || widget.isEditing || _hangoutApplied) return;
    _day = prefill.localDay;
    _shop.text = prefill.shopName;
    _companionIds.add(prefill.friendUserId);
    _hangoutApplied = true;
  }

  Future<void> _pickCompanions() async {
    final picked = await showCompanionsSheet(
      context: context,
      friends: _friends,
      selected: _companionIds,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _companionIds
        ..clear()
        ..addAll(picked);
    });
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2018),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _day = picked);
  }

  void _toggleTopping(ToppingRow topping) {
    setState(() {
      if (_selected.contains(topping.id)) {
        _selected.remove(topping.id);
      } else {
        _selected.add(topping.id);
      }
      if (_selected.isEmpty) {
        _ratingToppings = null;
      }
    });
  }

  Future<void> _addTopping() async {
    final draft = await showNewToppingDialog(
      context: context,
      existingHexes: _catalog.map((t) => t.colorHex),
    );
    if (draft == null || !mounted) return;
    final needle = draft.name.toLowerCase();
    for (final t in _catalog) {
      if (t.name.trim().toLowerCase() == needle) {
        setState(() => _selected.add(t.id));
        return;
      }
    }
    try {
      final row = await widget.repo.matchOrCreateTopping(
        draft.name,
        colorHex: draft.colorHex,
        colorIntensity: draft.intensity,
      );
      if (!mounted) return;
      setState(() => _selected.add(row.id));
    } catch (e) {
      setState(
        () => _banner = tr(
          context,
          (l) => l.addToppingFailed,
          'Couldn’t add that topping.',
        ),
      );
    }
  }

  Future<void> _toggleTeaType(TeaTypeRow t) async {
    if (_teaTypeId == t.id) {
      setState(() => _teaTypeId = null);
      return;
    }
    var id = t.id;
    if (id.startsWith('seed:')) {
      try {
        final row = await widget.repo.matchOrCreateTeaType(t.name);
        id = row.id;
      } catch (_) {
        setState(
          () => _banner = tr(
            context,
            (l) => l.saveTeaTypeFailed,
            'Couldn’t save that tea type. Paste supabase/tea_types.sql first.',
          ),
        );
        return;
      }
    }
    if (!mounted) return;
    setState(() => _teaTypeId = id);
  }

  Future<void> _addTeaType() async {
    final name = await showNewTeaTypeDialog(context: context);
    if (name == null || !mounted) return;
    final needle = name.toLowerCase();
    for (final t in _typeCatalog) {
      if (t.name.trim().toLowerCase() == needle) {
        if (_teaTypeId != t.id) await _toggleTeaType(t);
        return;
      }
    }
    try {
      final row = await widget.repo.matchOrCreateTeaType(
        name,
        colorHex: colorHexForNewTeaType(
          name,
          existingHexes: _typeCatalog.map(effectiveTeaTypeColorHex),
        ),
      );
      if (!mounted) return;
      setState(() => _teaTypeId = row.id);
    } catch (_) {
      setState(
        () => _banner = tr(
          context,
          (l) => l.addTeaTypeFailed,
          'Couldn’t add that tea type. Paste supabase/tea_types.sql first.',
        ),
      );
    }
  }

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() {
      _saving = true;
      _banner = null;
    });
    try {
      final selectedRows = _catalog
          .where((t) => _selected.contains(t.id))
          .toList();
      if (widget.isEditing) {
        final shopId = await widget.repo.updateDrink(
          drinkId: widget.entryId!,
          localDay: _day,
          shopName: _shop.text,
          teaName: _tea.text,
          price: double.parse(_price.text.trim()),
          drinkType: _drinkType,
          sugarLevel: _sugarFixed ? null : snapPercent(_sugar.round()),
          iceLevel: _iceFixed ? null : snapPercent(_ice.round()),
          teaTypeId: _teaTypeId,
          teaTypeNote: _teaTypeNote.text,
          selectedToppings: selectedRows,
          grade: _grade!,
          ratingTea: _ratingTea,
          ratingToppings: persistableToppingsRating(
            hasSelectedToppings: selectedRows.isNotEmpty,
            rating: _ratingToppings,
          ),
          ratingTaste: _ratingTaste,
          ratingPrice: _ratingPrice,
          notes: _notes.text,
          companionUserIds: _companionIds.toList(),
        );
        if (!mounted) return;
        context.go('/shops/$shopId');
      } else {
        await widget.repo.saveDrink(
          localDay: _day,
          shopName: _shop.text,
          teaName: _tea.text,
          price: double.parse(_price.text.trim()),
          drinkType: _drinkType,
          sugarLevel: _sugarFixed ? null : snapPercent(_sugar.round()),
          iceLevel: _iceFixed ? null : snapPercent(_ice.round()),
          teaTypeId: _teaTypeId,
          teaTypeNote: _teaTypeNote.text,
          selectedToppings: selectedRows,
          grade: _grade!,
          ratingTea: _ratingTea,
          ratingToppings: persistableToppingsRating(
            hasSelectedToppings: selectedRows.isNotEmpty,
            rating: _ratingToppings,
          ),
          ratingTaste: _ratingTaste,
          ratingPrice: _ratingPrice,
          notes: _notes.text,
          companionUserIds: _companionIds.toList(),
          hangoutPrefill: widget.hangoutPrefill,
        );
        if (!mounted) return;
        context.go('/');
      }
    } catch (e) {
      setState(
        () =>
            _banner = tr(
              context,
              (l) => l.saveDrinkFailed,
              'Couldn’t save this drink. Check the form and try again.',
            ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.repo,
      builder: (context, _) {
        final shops = widget.repo.profile?.shops ?? const <ShopRow>[];
        if (widget.isEditing && !_hydratedEdit) {
          return Column(
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/');
                          }
                        },
                        icon: const Icon(Icons.close),
                      ),
                      Text(
                        drinkLoggerTitle(editing: true, context: context),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: _missingEdit
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            tr(
                              context,
                              (l) => l.visitMissing,
                              'That visit isn’t in your log.',
                            ),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : const CircularProgressIndicator(),
                ),
              ),
            ],
          );
        }
        final tokens = TeaThemeTokens.of(context);
        final now = DateTime.now();
        final isToday =
            _day.year == now.year &&
            _day.month == now.month &&
            _day.day == now.day;
        final datePillLabel = isToday
            ? tr(context, (l) => l.today, 'Today')
            : DateFormat.MMMd().format(_day);
        final selectedFriends = [
          for (final f in _friends)
            if (_companionIds.contains(f.id)) f.username,
        ];

        return Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 16, 6),
                child: Row(
                  children: [
                    Material(
                      color: tokens.surfaceAlt,
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: IconButton(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/');
                          }
                        },
                        icon: Icon(Icons.close, color: tokens.ink, size: 20),
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        drinkLoggerTitle(
                          editing: widget.isEditing,
                          context: context,
                        ),
                        style: Theme.of(context).textTheme.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: tr(context, (l) => l.dateVisited, 'Date visited'),
                      child: Material(
                        color: tokens.accentSoft,
                        shape: StadiumBorder(
                          side: BorderSide(color: tokens.borderColor),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          key: const ValueKey('logger-date-pill'),
                          onTap: _pickDay,
                          customBorder: const StadiumBorder(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 14,
                                  color: tokens.ink,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  datePillLabel,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_banner != null)
              MaterialBanner(
                content: Text(_banner!),
                backgroundColor: AppColors.gradeDPlus.withValues(alpha: 0.15),
                actions: [
                  TextButton(
                    onPressed: () => setState(() => _banner = null),
                    child: Text(tr(context, (l) => l.dismiss, 'Dismiss')),
                  ),
                ],
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  // 1. The Order
                  _LoggerSectionCard(
                    eyebrow: tr(
                      context,
                      (l) => l.loggerSectionOrder,
                      'The order',
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ShopNameField(
                          controller: _shop,
                          shops: shops,
                          onChanged: () => setState(() {}),
                          searchOtherShops: widget.repo.searchOtherUsersShops,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: TextField(
                                controller: _tea,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: tr(context, (l) => l.drink, 'Drink'),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller: _price,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9.]'),
                                  ),
                                ],
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  labelText: tr(context, (l) => l.price, 'Price'),
                                  prefixText: 'NT\$ ',
                                  hintText: '65',
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2. Tea & Base (generous dedicated section)
                  _LoggerSectionCard(
                    eyebrow: tr(
                      context,
                      (l) => l.loggerSectionTeaBase,
                      'Tea & base',
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(context, (l) => l.teaType, 'Tea type'),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: tokens.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TeaTypePrimaryRow(
                          types: primaryTeaTypes(_typeCatalog),
                          selectedId: _teaTypeId,
                          onToggle: _toggleTeaType,
                        ),
                        const SizedBox(height: 10),
                        TeaTypeSecondaryScroller(
                          types: secondaryTeaTypes(_typeCatalog),
                          selectedId: _teaTypeId,
                          onToggle: _toggleTeaType,
                          onAddNew: _addTeaType,
                        ),
                        const SizedBox(height: 10),
                        TeaTypeNoteField(controller: _teaTypeNote),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1, color: tokens.borderColor),
                        ),
                        Text(
                          tr(context, (l) => l.base, 'Base'),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: tokens.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        BaseToggles(
                          milk: _milk,
                          fruit: _fruit,
                          onMilk: (v) => setState(() => _milk = v),
                          onFruit: (v) => setState(() => _fruit = v),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1, color: tokens.borderColor),
                        ),
                        _LevelSliderRow(
                          label: tr(context, (l) => l.sugar, 'Sugar'),
                          value: _sugar,
                          strongColor: AppColors.sugarRed,
                          fixed: _sugarFixed,
                          onFixed: (v) => setState(() {
                            _sugarFixed = v;
                            _touchedLevels = true;
                          }),
                          onChanged: (v) {
                            _touchedLevels = true;
                            setState(() => _sugar = v);
                          },
                        ),
                        const SizedBox(height: 6),
                        _LevelSliderRow(
                          label: tr(context, (l) => l.ice, 'Ice'),
                          value: _ice,
                          strongColor: AppColors.iceBlue,
                          fixed: _iceFixed,
                          onFixed: (v) => setState(() {
                            _iceFixed = v;
                            _touchedLevels = true;
                          }),
                          onChanged: (v) {
                            _touchedLevels = true;
                            setState(() => _ice = v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 3. Toppings (own dedicated section)
                  _LoggerSectionCard(
                    eyebrow: tr(
                      context,
                      (l) => l.loggerSectionToppings,
                      'Toppings',
                    ),
                    trailing: _selected.isEmpty
                        ? null
                        : Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.accentSoft,
                              borderRadius: BorderRadius.circular(AppRadii.chip),
                            ),
                            child: Text(
                              '${_selected.length}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: tokens.ink,
                              ),
                            ),
                          ),
                    child: LoggerToppingsPicker(
                      catalog: _catalog,
                      selectedIds: _selected,
                      lastUsedAt: toppingLastUsedAt(
                        widget.repo.profile?.entries ??
                            const <DrinkEntryRow>[],
                      ),
                      joinCounts: toppingJoinCounts(
                        widget.repo.profile?.entries ??
                            const <DrinkEntryRow>[],
                      ),
                      onToggle: _toggleTopping,
                      onAddNew: _addTopping,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 4. Verdict (Overall + immediately visible Optional Subratings + Notes + Companions)
                  _LoggerSectionCard(
                    eyebrow: tr(
                      context,
                      (l) => l.loggerSectionVerdict,
                      'Verdict',
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(context, (l) => l.grade, 'Grade'),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: tokens.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        GradeSegments(
                          selected: _grade,
                          onPick: (g) => setState(() => _grade = g),
                        ),
                        SubratingBlock(
                          tea: _ratingTea,
                          toppings: _ratingToppings,
                          taste: _ratingTaste,
                          price: _ratingPrice,
                          showToppings: _selected.isNotEmpty,
                          onChanged: (kind, value) {
                            setState(() {
                              switch (kind) {
                                case SubratingKind.tea:
                                  _ratingTea = value;
                                case SubratingKind.toppings:
                                  _ratingToppings = value;
                                case SubratingKind.taste:
                                  _ratingTaste = value;
                                case SubratingKind.price:
                                  _ratingPrice = value;
                              }
                            });
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1, color: tokens.borderColor),
                        ),
                        TextField(
                          controller: _notes,
                          minLines: 2,
                          maxLines: 5,
                          decoration: InputDecoration(
                            labelText: tr(
                              context,
                              (l) => l.notesOptional,
                              'Notes (optional)',
                            ),
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Material(
                          color: tokens.surfaceAlt,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: tokens.borderColor),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _pickCompanions,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.group_add_outlined,
                                    size: 20,
                                    color: tokens.muted,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tr(
                                            context,
                                            (l) => l.withAnyone,
                                            kWithAnyoneLabel,
                                          ),
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color: tokens.ink,
                                          ),
                                        ),
                                        if (selectedFriends.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            withCompanionsCopy(selectedFriends),
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: tokens.muted,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: tokens.muted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Shell already pads for the nav + home indicator. Skip SafeArea
            // so Save sits just above the bar while Add stays `watching`.
            DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.canvas,
                border: Border(
                  top: BorderSide(color: tokens.borderColor),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: _canSave ? _save : null,
                    child: Text(
                      _saving
                          ? tr(context, (l) => l.saving, 'Saving…')
                          : tr(context, (l) => l.save, 'Save'),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LoggerSectionCard extends StatelessWidget {
  const _LoggerSectionCard({
    required this.eyebrow,
    required this.child,
    this.trailing,
  });

  final String eyebrow;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    eyebrow.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                      color: tokens.muted,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _LevelSliderRow extends StatelessWidget {
  const _LevelSliderRow({
    required this.label,
    required this.value,
    required this.strongColor,
    required this.fixed,
    required this.onFixed,
    required this.onChanged,
  });

  final String label;
  final double value;
  final Color strongColor;
  final bool fixed;
  final ValueChanged<bool> onFixed;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    final fixedLabel = tr(context, (l) => l.fixed, kFixedLevelLabel);
    return PercentGradientSlider(
      label: label,
      value: value,
      strongColor: strongColor,
      enabled: !fixed,
      disabledValueText: fixedLabel,
      onChanged: onChanged,
      trailing: Semantics(
        toggled: fixed,
        button: true,
        label: fixedLabel,
        child: Material(
          color: fixed ? tokens.accent : tokens.surfaceAlt,
          shape: StadiumBorder(
            side: BorderSide(
              color: fixed ? tokens.accent : tokens.borderColor,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onFixed(!fixed),
            customBorder: const StadiumBorder(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (fixed) ...[
                    Icon(Icons.lock_rounded, size: 12, color: tokens.onAccent),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    fixedLabel,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: fixed ? tokens.onAccent : tokens.muted,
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
