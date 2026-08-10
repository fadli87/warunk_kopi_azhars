import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables.dart';

import 'daos/order_dao.dart';

part 'database.g.dart';

@DriftDatabase(tables: [LocalOrders, LocalOrderItems], daos: [OrderDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'warunk_kopi_azhars.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
