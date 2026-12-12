import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/inventory_providers.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/labels.dart';
import '../../l10n/app_localizations.dart';
import '../../models/inventory_item.dart';
import '../../models/shopping_item.dart';

/// What the "Running low?" sheet was closed with: an existing pantry item, a
/// free-text name for something that isn't in the pantry yet, or a card that's
/// already on the shopping list (to edit it rather than add a second one).
class RunningLowPick {
  final InventoryItem? item;
  final String? newName;
  final ShoppingItem? onList;
  const RunningLowPick.item(InventoryItem this.item)
      : newName = null,
        onList = null;
  const RunningLowPick.newName(String this.newName)
      : item = null,
        onList = null;
  const RunningLowPick.onList(ShoppingItem this.onList)
      : item = null,
        newName = null;
}

/// Case-insensitive name key used to spot pantry items already on the list.
String _key(String s) => s.trim().toLowerCase();

/// Quick "running low?" flow: search the pantry AND the shopping list. Items
/// already on the list show up front (in their own section, and as an "On list"
/// badge on pantry rows), so a duplicate is visible before anything is added.
/// Returns the pick (or null if dismissed); the caller opens the Add sheet,
/// prefilled, AFTER this sheet has closed.
Future<RunningLowPick?> showRunningLowSheet(BuildContext context) {
  return showModalBottomSheet<RunningLowPick>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _RunningLowSheet(),
  );
}

class _RunningLowSheet extends ConsumerStatefulWidget {
  const _RunningLowSheet();

  @override
  ConsumerState<_RunningLowSheet> createState() => _RunningLowSheetState();
}

class _RunningLowSheetState extends ConsumerState<_RunningLowSheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = ref.watch(inventoryProvider).valueOrNull ?? [];
    final shopping = ref.watch(shoppingProvider).valueOrNull ?? [];
    final q = _query.trim().toLowerCase();
    final typed = _searchCtrl.text.trim();

    int byName(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());
    final pantryHits = (q.isEmpty
        ? [...items]
        : items.where((i) => i.name.toLowerCase().contains(q)).toList())
      ..sort((a, b) => byName(a.name, b.name));
    // The list is only searched once something is typed — with an empty query
    // the "On list" badges on pantry rows already tell the story.
    final listHits = q.isEmpty
        ? <ShoppingItem>[]
        : (shopping.where((s) => s.name.toLowerCase().contains(q)).toList()
          ..sort((a, b) => byName(a.name, b.name)));
    // Name → the card already on the list (an unticked one wins over a
    // ticked one), so tapping a badged pantry row opens THAT card instead of
    // adding a second copy.
    final onListByKey = <String, ShoppingItem>{};
    for (final s in shopping) {
      final k = _key(s.name);
      final prev = onListByKey[k];
      if (prev == null || (prev.checked && !s.checked)) onListByKey[k] = s;
    }
    // No "Add 'X'" when X is already exactly on the list — the list row above
    // is the way to change it.
    final showAddTyped = q.isNotEmpty &&
        pantryHits.isEmpty &&
        !onListByKey.containsKey(_key(typed));

    Widget header(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Text(text,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: scheme.primary)),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (context, scrollController) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: [
                    Icon(Icons.remove_shopping_cart, color: scheme.primary),
                    const SizedBox(width: 10),
                    Text(l.runningLowTitle,
                        style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _searchCtrl,
                  autofocus: true,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: l.runningLowSearchHint,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    // Already on the list — first, so a duplicate is obvious
                    // before anything gets added. Tapping opens that card.
                    if (listHits.isNotEmpty) ...[
                      header(l.runningLowOnListSection),
                      for (final s in listHits) _OnListTile(item: s),
                    ],
                    if (pantryHits.isNotEmpty) ...[
                      if (listHits.isNotEmpty) header(l.runningLowPantrySection),
                      for (final item in pantryHits)
                        _RunningLowTile(
                          item: item,
                          onList: onListByKey[_key(item.name)],
                        ),
                    ],
                    if (pantryHits.isEmpty && listHits.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 32, 20, 0),
                        child: Text(
                          items.isEmpty && q.isEmpty
                              ? l.runningLowPantryEmpty
                              : l.shoppingNoMatches(typed),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: scheme.outline),
                        ),
                      ),
                    if (showAddTyped)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        child: Center(
                          child: FilledButton.icon(
                            icon: const Icon(Icons.add_shopping_cart),
                            label: Text(l.runningLowAddToList(typed)),
                            onPressed: () => Navigator.of(context)
                                .pop(RunningLowPick.newName(typed)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RunningLowTile extends StatelessWidget {
  final InventoryItem item;

  /// The matching card already on the shopping list, if any.
  final ShoppingItem? onList;
  const _RunningLowTile({required this.item, required this.onList});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final qty = item.quantity % 1 == 0
        ? item.quantity.toInt().toString()
        : item.quantity.toString();
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: scheme.primaryContainer,
        child: Icon(categoryIconFor(item.category, item.customCategory),
            color: scheme.onPrimaryContainer),
      ),
      title: Text(item.name),
      subtitle: Text('$qty ${unitLabelOf(l, item.unit)}'
          '  ·  ${locationLabelOf(l, item.location)}'),
      // Flag a pantry item that's already on the list, right in the results.
      trailing: onList != null
          ? Chip(
              avatar: Icon(Icons.playlist_add_check,
                  size: 16, color: scheme.onTertiaryContainer),
              label: Text(l.runningLowOnListBadge),
              labelStyle: TextStyle(
                  fontSize: 12, color: scheme.onTertiaryContainer),
              backgroundColor: scheme.tertiaryContainer,
              side: BorderSide.none,
              visualDensity: VisualDensity.compact,
            )
          : const Icon(Icons.add_shopping_cart),
      // Return the pick; Home opens the prefilled Add sheet once we're closed —
      // or, if it's already on the list, that existing card to edit.
      onTap: () => Navigator.of(context).pop(onList != null
          ? RunningLowPick.onList(onList!)
          : RunningLowPick.item(item)),
    );
  }
}

/// A card that's already on the shopping list. Tapping opens it for editing
/// (e.g. to bump the quantity) instead of adding a second copy.
class _OnListTile extends StatelessWidget {
  final ShoppingItem item;
  const _OnListTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final store = (item.store ?? '').trim();
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: scheme.tertiaryContainer,
        child: Icon(Icons.playlist_add_check, color: scheme.onTertiaryContainer),
      ),
      // Ticked off (bought, not yet put away) reads as struck through, the
      // same way the shopping list shows it.
      title: Text(item.name,
          style: item.checked
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: scheme.outline)
              : null),
      subtitle: Text('${item.quantityLabel} ${unitLabelOf(l, item.unit)}'
          '${store.isEmpty ? '' : '  ·  $store'}'),
      trailing: const Icon(Icons.edit_outlined),
      onTap: () => Navigator.of(context).pop(RunningLowPick.onList(item)),
    );
  }
}
