/// Konstanta tipe kategori (sama dengan nilai di DB).
class CategoryKind {
  CategoryKind._();

  static const String income = 'income';
  static const String expense = 'expense';

  static const List<String> all = [income, expense];

  static String label(String kind) =>
      kind == income ? 'Pemasukan' : 'Pengeluaran';
}
