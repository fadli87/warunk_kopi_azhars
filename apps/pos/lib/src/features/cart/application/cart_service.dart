import 'package:core/core.dart';
import 'package:data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../domain/cart_item.dart';
import '../../auth/application/auth_controller.dart';

part 'cart_service.g.dart';

@riverpod
class CartService extends _$CartService {
  @override
  List<CartItem> build() {
    return [];
  }

  void addItem(MenuItem menuItem) {
    final stateList = state.toList();
    final index = stateList.indexWhere((item) => item.menuItem.id == menuItem.id);

    if (index >= 0) {
      final item = stateList[index];
      stateList[index] = item.copyWith(quantity: item.quantity + 1);
    } else {
      stateList.add(CartItem(menuItem: menuItem, quantity: 1));
    }
    state = stateList;
  }

  void removeItem(String menuItemId) {
    state = state.where((item) => item.menuItem.id != menuItemId).toList();
  }

  void updateQuantity(String menuItemId, int quantity) {
    if (quantity <= 0) {
      removeItem(menuItemId);
      return;
    }
    state = state.map((item) {
      if (item.menuItem.id == menuItemId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();
  }

  double get subtotal {
    return state.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  void clearCart() {
    state = [];
  }

  /// Checkout: save order to Supabase and return the order number
  Future<String> checkout(String orderType) async {
    if (state.isEmpty) throw Exception('Cart is empty');

    final staff = ref.read(authControllerProvider).value;
    if (staff == null) throw Exception('Not logged in');

    final orderRepo = ref.read(orderRepositoryProvider);

    final items = state
        .map((cartItem) => {
              'menu_item_id': cartItem.menuItem.id,
              'qty': cartItem.quantity,
              'unit_price': cartItem.menuItem.basePrice,
            })
        .toList();

    final orderNumber = await orderRepo.createOrder(
      outletId: staff.outletId,
      staffId: staff.id,
      orderType: orderType,
      items: items,
      subtotal: subtotal,
    );

    clearCart();
    return orderNumber;
  }
}

