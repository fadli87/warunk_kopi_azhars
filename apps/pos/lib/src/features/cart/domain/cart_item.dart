import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:core/core.dart';

part 'cart_item.freezed.dart';

@freezed
sealed class CartItem with _$CartItem {
  const factory CartItem({
    required MenuItem menuItem,
    @Default(1) int quantity,
    String? notes,
  }) = _CartItem;

  const CartItem._();

  double get totalPrice => menuItem.basePrice * quantity;
}
