import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../providers/auth_providers.dart';
import '../../l10n/app_localizations.dart';
import '../../models/inventory_item.dart';
import '../../models/shopping_item.dart';

/// Adds a pantry item to the shopping list, carrying its name, quantity, store
/// and note (e.g. size). Shows a snackbar with Undo. Used by the pantry-item
/// and archive "add to shopping" actions.
Future<void> sendItemToShopping(
  BuildContext context,
  WidgetRef ref,
  InventoryItem item,
) async {
  final householdId = ref.read(householdIdProvider);
  final uid = ref.read(authStateProvider).valueOrNull?.uid;
  if (householdId == null || uid == null) return;

  final svc = ref.read(firestoreServiceProvider);
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final l = AppLocalizations.of(context);

  // Carry ALL fields (category, unit, location, expiry, photo, note, store) so
  // the card can come back to the pantry later with nothing lost.
  final shoppingItem = ShoppingItem.fromInventory(
    item,
    id: const Uuid().v4(),
    quantity: item.quantity,
    addedBy: uid,
  );
  await svc.addShoppingItem(householdId, shoppingItem);

  // Show on the next frame, not in the middle of this route-change/rebuild.
  // When a snackbar is shown mid-transition its entrance animation can skip the
  // "completed" callback that arms the auto-dismiss timer, so it sticks forever.
  // We also close it on an explicit timer as a backstop, so dismissal never
  // depends on that fragile internal timer.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    messenger.hideCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        content: Text(l.shoppingAddedToList(item.name)),
        action: SnackBarAction(
          label: l.commonUndo,
          onPressed: () => svc.deleteShoppingItem(householdId, shoppingItem.id),
        ),
      ),
    );
    Future.delayed(const Duration(seconds: 4, milliseconds: 300), controller.close);
  });
}

/// Moves [moveQty] of a pantry [item] to the shopping list. If [moveQty] is at
/// or above the item's quantity, the pantry item is removed entirely (the old
/// "remove & add to shopping" behaviour); otherwise the pantry item stays and
/// its quantity is reduced by [moveQty]. Carries the store and note over, and
/// shows a snackbar whose Undo reverses BOTH sides — it deletes the new
/// shopping item and restores the pantry item to exactly how it was.
Future<void> moveItemToShopping(
  BuildContext context,
  WidgetRef ref,
  InventoryItem item,
  double moveQty,
) async {
  if (moveQty <= 0) return;
  final householdId = ref.read(householdIdProvider);
  final uid = ref.read(authStateProvider).valueOrNull?.uid;
  if (householdId == null || uid == null) return;

  final svc = ref.read(firestoreServiceProvider);
  final messenger = ScaffoldMessenger.of(context);
  final l = AppLocalizations.of(context);

  // The full requested amount goes on the list — even if it's more than is in
  // stock. Stock itself can only go to zero: at or above the amount on hand the
  // pantry item is removed; below it, it's reduced.
  final emptiesStock = moveQty >= item.quantity;

  final shoppingItem = ShoppingItem.fromInventory(
    item,
    id: const Uuid().v4(),
    quantity: moveQty,
    addedBy: uid,
  );
  await svc.addShoppingItem(householdId, shoppingItem);

  if (emptiesStock) {
    await svc.deleteItem(householdId, item.id);
  } else {
    await svc
        .updateItem(householdId, item.copyWith(quantity: item.quantity - moveQty));
  }

  // "Moved <name>" only when it exactly empties stock; otherwise show the
  // amount, since that can now exceed what was on hand.
  final movedExactlyAll = moveQty == item.quantity;
  final label = shoppingItem.quantityLabel;
  final msg = movedExactlyAll
      ? l.shoppingMovedToList(item.name)
      : l.shoppingMovedQtyToList(label, item.name);

  // Restoring the pantry item to its original state works the same whether we
  // deleted it (recreates the doc) or reduced it (overwrites the reduced doc),
  // because addItem does a set() on the item's own id with its original data.
  Future<void> undo() async {
    await svc.deleteShoppingItem(householdId, shoppingItem.id);
    await svc.addItem(householdId, item);
  }

  // Shown on the next frame with a backstop close, for the same reason as
  // sendItemToShopping — a snackbar shown mid rebuild can otherwise stick.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    messenger.hideCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        content: Text(msg),
        action: SnackBarAction(label: l.commonUndo, onPressed: undo),
      ),
    );
    Future.delayed(const Duration(seconds: 4, milliseconds: 300), controller.close);
  });
}
