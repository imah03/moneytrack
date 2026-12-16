import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'app_database.dart';

/// Data kategori bawaan MoneyTrack (8 expense + 5 income = 13).
const defaultCategories = <({String name, String type, String icon})>[
  // --- Expense ---
  (name: 'Makan & Minum', type: 'expense', icon: 'restaurant'),
  (name: 'Transportasi', type: 'expense', icon: 'directions_car'),
  (name: 'Belanja', type: 'expense', icon: 'shopping_bag'),
  (name: 'Tagihan', type: 'expense', icon: 'receipt_long'),
  (name: 'Hiburan', type: 'expense', icon: 'movie'),
  (name: 'Kesehatan', type: 'expense', icon: 'local_hospital'),
  (name: 'Pendidikan', type: 'expense', icon: 'school'),
  (name: 'Lain-lain', type: 'expense', icon: 'more_horiz'),
  // --- Income ---
  (name: 'Gaji', type: 'income', icon: 'payments'),
  (name: 'Bonus', type: 'income', icon: 'redeem'),
  (name: 'Investasi', type: 'income', icon: 'trending_up'),
  (name: 'Hadiah', type: 'income', icon: 'card_giftcard'),
  (name: 'Lain-lain', type: 'income', icon: 'more_horiz'),
];

/// Insert kategori default untuk sebuah workspace.
/// Return jumlah kategori yang dibuat.
Future<int> seedDefaultCategories(
  AppDatabase db,
  String workspaceId,
) async {
  const uuid = Uuid();
  final now = DateTime.now();
  for (final cat in defaultCategories) {
    await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            id: uuid.v4(),
            workspaceId: workspaceId,
            name: cat.name,
            type: cat.type,
            icon: Value(cat.icon),
            isSystem: const Value(true),
            createdAt: now,
          ),
        );
  }
  return defaultCategories.length;
}

/// Cek apakah sebuah workspace sudah punya kategori.
Future<bool> hasCategories(AppDatabase db, String workspaceId) async {
  final countExp = db.categories.id.count();
  final count = await (db.selectOnly(db.categories)
        ..addColumns([countExp])
        ..where(db.categories.workspaceId.equals(workspaceId)))
      .map((row) => row.read(countExp))
      .getSingle();
  return (count ?? 0) > 0;
}

/// Lazy seed untuk workspace lama (dibuat di P2).
///
/// Dibungkus transaction supaya dua pemanggil bersamaan
/// (mis. tab Pengeluaran & Pemasukan) tidak membuat kategori ganda.
Future<int> ensureCategoriesSeeded(
  AppDatabase db,
  String workspaceId,
) {
  return db.transaction(() async {
    if (await hasCategories(db, workspaceId)) return 0;
    return seedDefaultCategories(db, workspaceId);
  });
}
