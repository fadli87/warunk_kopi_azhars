import '../enums/app_enums.dart';

class Order {
  final String id;
  final String outletId;
  final String orderNumber;
  final OrderSource source;
  final String? tableId;
  final String? customerId;
  final String? staffId;
  final OrderStatus status;
  final PaymentTiming paymentTiming;
  final int? queueNumber;
  final double subtotal;
  final double discountTotal;
  final double taxTotal;
  final double grandTotal;
  final String? promotionId;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Relations
  final List<OrderItem>? items;

  Order({
    required this.id,
    required this.outletId,
    required this.orderNumber,
    required this.source,
    this.tableId,
    this.customerId,
    this.staffId,
    this.status = OrderStatus.pending,
    this.paymentTiming = PaymentTiming.upfront,
    this.queueNumber,
    this.subtotal = 0,
    this.discountTotal = 0,
    this.taxTotal = 0,
    this.grandTotal = 0,
    this.promotionId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      outletId: json['outlet_id'] as String,
      orderNumber: json['order_number'] as String,
      source: OrderSourceExt.fromValue(json['source'] as String),
      tableId: json['table_id'] as String?,
      customerId: json['customer_id'] as String?,
      staffId: json['staff_id'] as String?,
      status: OrderStatusExt.fromValue(json['status'] as String),
      paymentTiming: PaymentTimingExt.fromValue(json['payment_timing'] as String),
      queueNumber: json['queue_number'] as int?,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      discountTotal: (json['discount_total'] as num?)?.toDouble() ?? 0,
      taxTotal: (json['tax_total'] as num?)?.toDouble() ?? 0,
      grandTotal: (json['grand_total'] as num?)?.toDouble() ?? 0,
      promotionId: json['promotion_id'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      items: json['order_items'] != null
          ? (json['order_items'] as List).map((e) => OrderItem.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'outlet_id': outletId,
      'order_number': orderNumber,
      'source': source.value,
      'table_id': tableId,
      'customer_id': customerId,
      'staff_id': staffId,
      'status': status.value,
      'payment_timing': paymentTiming.value,
      'queue_number': queueNumber,
      'subtotal': subtotal,
      'discount_total': discountTotal,
      'tax_total': taxTotal,
      'grand_total': grandTotal,
      'promotion_id': promotionId,
      'notes': notes,
    };
  }
}

class OrderItem {
  final String id;
  final String orderId;
  final String menuItemId;
  final int qty;
  final double unitPrice;
  final String? notes;
  final DateTime createdAt;

  final List<OrderItemVariant>? variants;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.menuItemId,
    required this.qty,
    required this.unitPrice,
    this.notes,
    required this.createdAt,
    this.variants,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      menuItemId: json['menu_item_id'] as String,
      qty: json['qty'] as int,
      unitPrice: (json['unit_price'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      variants: json['variants'] != null
          ? (json['variants'] as List).map((e) => OrderItemVariant.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'menu_item_id': menuItemId,
      'qty': qty,
      'unit_price': unitPrice,
      'notes': notes,
    };
  }
}

class OrderItemVariant {
  final String id;
  final String orderItemId;
  final String variantOptionId;
  final double priceDelta;

  OrderItemVariant({
    required this.id,
    required this.orderItemId,
    required this.variantOptionId,
    this.priceDelta = 0,
  });

  factory OrderItemVariant.fromJson(Map<String, dynamic> json) {
    return OrderItemVariant(
      id: json['id'] as String,
      orderItemId: json['order_item_id'] as String,
      variantOptionId: json['variant_option_id'] as String,
      priceDelta: (json['price_delta'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_item_id': orderItemId,
      'variant_option_id': variantOptionId,
      'price_delta': priceDelta,
    };
  }
}
