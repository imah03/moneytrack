import '../../transactions/domain/transaction_entry.dart';

/// Kalkulator saldo akun (pure domain, tanpa Flutter/Drift).
///
/// - Semua nominal integer rupiah
/// - Transfer mengurangi sumber dan menambah tujuan
/// - Refund menambah saldo
/// - Transaksi soft-deleted tidak dihitung
class BalanceCalculator {
  BalanceCalculator._();

  /// Saldo terkini sebuah akun.
  static int compute({
    required String accountId,
    required int openingBalance,
    required List<TransactionEntry> entries,
  }) {
    var balance = openingBalance;
    for (final e in entries) {
      if (e.isDeleted) continue;
      switch (e.type) {
        case 'income':
        case 'refund':
        case 'adjustment':
          if (e.accountId == accountId) balance += e.amount;
        case 'expense':
          if (e.accountId == accountId) balance -= e.amount;
        case 'transfer':
          if (e.accountId == accountId) balance -= e.amount;
          if (e.destinationAccountId == accountId) balance += e.amount;
      }
    }
    return balance;
  }

  /// Total saldo semua akun. Transfer tidak mengubah total.
  static int computeTotal({
    required Map<String, int> openingBalances, // accountId -> openingBalance
    required List<TransactionEntry> entries,
  }) {
    var total = 0;
    for (final opening in openingBalances.values) {
      total += opening;
    }
    for (final e in entries) {
      if (e.isDeleted) continue;
      switch (e.type) {
        case 'income':
        case 'refund':
        case 'adjustment':
          total += e.amount;
        case 'expense':
          total -= e.amount;
        case 'transfer':
          break; // uang pindah tempat, total tetap
      }
    }
    return total;
  }
}
