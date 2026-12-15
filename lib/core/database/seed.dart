// ignore_for_file: unused_import
//
// SEED KATEGORI BAWAAN — REFERENSI PERTEMUAN 1
//
// Tabel `categories` baru dibuat resmi di Pertemuan 3, jadi kode di bawah
// sengaja DIKOMENTARI supaya `flutter analyze` tetap bersih.
// Di Pertemuan 3: tambahkan tabel Categories, generate ulang, lalu
// hapus tanda komentar (/* ... */) pada seluruh kode di bawah.

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'app_database.dart';

/*
/// Data kategori bawaan MoneyTrack.
/// Akan dipakai di Pertemuan 2 saat user membuat workspace baru.
const _defaultCategories = <({String name, String type, String icon})>[
  // Expense (pengeluaran)
  (name: 'Makan & Minum', type: 'expense', icon: 'restaurant'),
  (name: 'Transportasi', type: 'expense', icon: 'directions_car'),
  (name: 'Belanja', type: 'expense', icon: 'shopping_bag'),
  (name: 'Tagihan', type: 'expense', icon: 'receipt_long'),
  (name: 'Hiburan', type: 'expense', icon: 'movie'),
  (name: 'Kesehatan', type: 'expense', icon: 'local_hospital'),
  (name: 'Pendidikan', type: 'expense', icon: 'school'),
  (name: 'Lain-lain', type: 'expense', icon: 'more_horiz'),
  // Income (pemasukan)
  (name: 'Gaji', type: 'income', icon: 'payments'),
  (name: 'Bonus', type: 'income', icon: 'redeem'),
  (name: 'Investasi', type: 'income', icon: 'trending_up'),
  (name: 'Hadiah', type: 'income', icon: 'card_giftcard'),
  (name: 'Lain-lain', type: 'income', icon: 'more_horiz'),
];

/// Membuat kategori bawaan untuk sebuah workspace.
///
/// WAJIB dipanggil di dalam `db.transaction(() async { ... })`
/// bersamaan dengan insert workspace, supaya kalau gagal
/// tidak menyisakan workspace tanpa kategori.
///
/// Return: jumlah kategori yang dibuat.
Future<int> seedDefaultCategories(
  AppDatabase db,
  String workspaceId,
) async {
  const uuid = Uuid();

  for (final cat in _defaultCategories) {
    await db.into(db.categories).insert(
          CategoriesCompanion.insert(
            id: uuid.v4(),
            workspaceId: workspaceId,
            name: cat.name,
            type: cat.type,
            icon: Value(cat.icon),
            isSystem: const Value(true),
          ),
        );
  }

  return _defaultCategories.length;
}
*/
