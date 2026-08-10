import 'package:drift/drift.dart';
import '../database.dart';
import '../tables.dart';

part 'order_dao.g.dart';

@DriftAccessor(tables: [LocalOrders, LocalOrderItems])
class OrderDao extends DatabaseAccessor<AppDatabase> with _$OrderDaoMixin {
  OrderDao(AppDatabase db) : super(db);

  /// Menyimpan order baru beserta item-itemnya dalam satu transaksi
  Future<void> insertOrderWithItems(
      LocalOrdersCompanion order, List<LocalOrderItemsCompanion> items) async {
    await transaction(() async {
      await into(localOrders).insert(order);
      for (final item in items) {
        await into(localOrderItems).insert(item);
      }
    });
  }

  /// Mengambil semua order lokal yang belum di-sinkronisasi
  Future<List<LocalOrder>> getPendingOrders() {
    return (select(localOrders)..where((t) => t.isSynced.equals(false))).get();
  }

  /// Menandai order sebagai sudah tersinkronisasi
  Future<void> markOrderAsSynced(String orderId) {
    return (update(localOrders)..where((t) => t.id.equals(orderId)))
        .write(const LocalOrdersCompanion(isSynced: Value(true)));
  }

  /// Mengambil detail item dari sebuah order
  Future<List<LocalOrderItem>> getOrderItems(String orderId) {
    return (select(localOrderItems)..where((t) => t.orderId.equals(orderId))).get();
  }
}
