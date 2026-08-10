import 'package:drift/drift.dart';

/// Tabel lokal untuk menyimpan order (Draft / Sync queue)
@DataClassName('LocalOrder')
class LocalOrders extends Table {
  TextColumn get id => text()();
  TextColumn get outletId => text()();
  TextColumn get orderNumber => text()();
  TextColumn get source => text()(); // pos_counter, dine_in_qr, dll
  TextColumn get status => text()(); // pending, confirmed, dll
  TextColumn get paymentTiming => text()();
  RealColumn get subtotal => real().withDefault(const Constant(0.0))();
  RealColumn get grandTotal => real().withDefault(const Constant(0.0))();
  DateTimeColumn get createdAt => dateTime()();
  
  // Penanda untuk offline sync (false berarti belum dikirim ke Supabase)
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Tabel lokal untuk order items
@DataClassName('LocalOrderItem')
class LocalOrderItems extends Table {
  TextColumn get id => text()();
  TextColumn get orderId => text().references(LocalOrders, #id)();
  TextColumn get menuItemId => text()();
  IntColumn get qty => integer()();
  RealColumn get unitPrice => real()();
  TextColumn get notes => text().nullable()();
  
  @override
  Set<Column> get primaryKey => {id};
}
