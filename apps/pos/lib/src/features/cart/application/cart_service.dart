import 'package:core/core.dart';
import 'package:data/data.dart';
import 'package:drift/drift.dart' as drift;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../domain/cart_item.dart';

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
      // Exist, increment qty
      final item = stateList[index];
      stateList[index] = item.copyWith(quantity: item.quantity + 1);
    } else {
      // Not exist, add new
      stateList.add(CartItem(menuItem: menuItem, quantity: 1));
    }
    state = stateList;
  }

  void removeItem(String menuItemId) {
    final stateList = state.toList();
    stateList.removeWhere((item) => item.menuItem.id == menuItemId);
    state = stateList;
  }

  void updateQuantity(String menuItemId, int quantity) {
    if (quantity <= 0) {
      removeItem(menuItemId);
      return;
    }
    final stateList = state.toList();
    final index = stateList.indexWhere((item) => item.menuItem.id == menuItemId);
    if (index >= 0) {
      final item = stateList[index];
      stateList[index] = item.copyWith(quantity: quantity);
      state = stateList;
    }
  }

  double get subtotal {
    return state.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  void clearCart() {
    state = [];
  }

  Future<void> checkout(String customerName) async {
    if (state.isEmpty) return;

    final orderDao = ref.read(orderDaoProvider);
    final orderId = DateTime.now().millisecondsSinceEpoch.toString();

    // Mapping CartItems to LocalOrderItemsCompanion
    final items = state.map((cartItem) {
      return LocalOrderItemsCompanion.insert(
        id: '${orderId}_${cartItem.menuItem.id}',
        orderId: orderId,
        menuItemId: cartItem.menuItem.id,
        qty: cartItem.quantity,
        unitPrice: cartItem.menuItem.basePrice,
        notes: cartItem.notes != null ? drift.Value(cartItem.notes!) : const drift.Value.absent(),
      );
    }).toList();

    final order = LocalOrdersCompanion.insert(
      id: orderId,
      outletId: 'default_outlet', // Hardcoded for now
      orderNumber: 'ORD-$orderId',
      source: 'pos_counter',
      status: 'completed',
      paymentTiming: 'pay_first',
      subtotal: drift.Value(subtotal),
      grandTotal: drift.Value(subtotal),
      createdAt: DateTime.now(),
    );

    await orderDao.insertOrderWithItems(order, items);
    clearCart();
  }
}
