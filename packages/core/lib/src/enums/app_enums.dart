enum StaffRole { owner, manager, cashier, barista }

enum OrderSource { posCounter, dineInQr, pickup, delivery }

enum PaymentTiming { upfront, pending }

enum OrderStatus { pending, confirmed, inProgress, ready, completed, cancelled }

enum PaymentMethod { cash, qris, card, ewallet }

enum PaymentStatus { unpaid, paid, refunded, failed }

// Extensions for JSON serialization
extension StaffRoleExt on StaffRole {
  String get value => name;
  static StaffRole fromValue(String val) => StaffRole.values.firstWhere((e) => e.name == val, orElse: () => StaffRole.cashier);
}

extension OrderSourceExt on OrderSource {
  String get value {
    switch (this) {
      case OrderSource.posCounter: return 'pos_counter';
      case OrderSource.dineInQr: return 'dine_in_qr';
      case OrderSource.pickup: return 'pickup';
      case OrderSource.delivery: return 'delivery';
    }
  }
  static OrderSource fromValue(String val) {
    switch (val) {
      case 'pos_counter': return OrderSource.posCounter;
      case 'dine_in_qr': return OrderSource.dineInQr;
      case 'pickup': return OrderSource.pickup;
      case 'delivery': return OrderSource.delivery;
      default: return OrderSource.posCounter;
    }
  }
}

extension PaymentTimingExt on PaymentTiming {
  String get value => name;
  static PaymentTiming fromValue(String val) => PaymentTiming.values.firstWhere((e) => e.name == val, orElse: () => PaymentTiming.upfront);
}

extension OrderStatusExt on OrderStatus {
  String get value {
    switch (this) {
      case OrderStatus.inProgress: return 'in_progress';
      default: return name;
    }
  }
  static OrderStatus fromValue(String val) {
    if (val == 'in_progress') return OrderStatus.inProgress;
    return OrderStatus.values.firstWhere((e) => e.name == val, orElse: () => OrderStatus.pending);
  }
}

extension PaymentMethodExt on PaymentMethod {
  String get value => name;
  static PaymentMethod fromValue(String val) => PaymentMethod.values.firstWhere((e) => e.name == val, orElse: () => PaymentMethod.cash);
}

extension PaymentStatusExt on PaymentStatus {
  String get value => name;
  static PaymentStatus fromValue(String val) => PaymentStatus.values.firstWhere((e) => e.name == val, orElse: () => PaymentStatus.unpaid);
}
