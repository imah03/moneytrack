/// Domain entity minimal untuk kalkulasi saldo.
/// Di P4, Drift `Transaction` akan di-map ke class ini.
class TransactionEntry {
  final String id;
  final String accountId;
  final String? destinationAccountId;

  /// income | expense | transfer | refund | adjustment
  final String type;
  final int amount;
  final bool isDeleted;

  const TransactionEntry({
    required this.id,
    required this.accountId,
    this.destinationAccountId,
    required this.type,
    required this.amount,
    this.isDeleted = false,
  });
}
