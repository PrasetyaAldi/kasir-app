import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/cart_item.dart';

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(CartItem item) {
    final idx = state.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      state = [
        ...state.sublist(0, idx),
        state[idx].copyWith(quantity: state[idx].quantity + 1),
        ...state.sublist(idx + 1),
      ];
    } else {
      state = [...state, item];
    }
  }

  void increment(String id) {
    state = state
        .map((e) => e.id == id ? e.copyWith(quantity: e.quantity + 1) : e)
        .toList();
  }

  void decrement(String id) {
    final idx = state.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    if (state[idx].quantity <= 1) {
      state = [...state.sublist(0, idx), ...state.sublist(idx + 1)];
    } else {
      state = state
          .map((e) => e.id == id ? e.copyWith(quantity: e.quantity - 1) : e)
          .toList();
    }
  }

  void clear() => state = [];
}

final cartProvider =
    StateNotifierProvider<CartNotifier, List<CartItem>>(
  (ref) => CartNotifier(),
);

final cartTotalProvider = Provider<int>((ref) {
  return ref.watch(cartProvider).fold(0, (sum, item) => sum + item.subtotal);
});
