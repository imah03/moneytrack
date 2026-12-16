import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/features/accounts/domain/balance_calculator.dart';
import 'package:moneytrack/features/transactions/domain/transaction_entry.dart';

void main() {
  group('BalanceCalculator', () {
    test('saldo awal saja tanpa transaksi', () {
      final balance = BalanceCalculator.compute(
        accountId: 'A',
        openingBalance: 100000,
        entries: const [],
      );
      expect(balance, 100000);
    });

    test('income menambah saldo', () {
      final balance = BalanceCalculator.compute(
        accountId: 'A',
        openingBalance: 0,
        entries: const [
          TransactionEntry(
            id: '1',
            accountId: 'A',
            type: 'income',
            amount: 50000,
          ),
        ],
      );
      expect(balance, 50000);
    });

    test('expense mengurangi saldo', () {
      final balance = BalanceCalculator.compute(
        accountId: 'A',
        openingBalance: 100000,
        entries: const [
          TransactionEntry(
            id: '1',
            accountId: 'A',
            type: 'expense',
            amount: 30000,
          ),
        ],
      );
      expect(balance, 70000);
    });

    test('transfer mengurangi sumber & menambah tujuan', () {
      const entries = [
        TransactionEntry(
          id: '1',
          accountId: 'A',
          destinationAccountId: 'B',
          type: 'transfer',
          amount: 40000,
        ),
      ];
      final balA = BalanceCalculator.compute(
        accountId: 'A',
        openingBalance: 100000,
        entries: entries,
      );
      final balB = BalanceCalculator.compute(
        accountId: 'B',
        openingBalance: 0,
        entries: entries,
      );
      expect(balA, 60000);
      expect(balB, 40000);
    });

    test('total tidak berubah setelah transfer', () {
      const entries = [
        TransactionEntry(
          id: '1',
          accountId: 'A',
          destinationAccountId: 'B',
          type: 'transfer',
          amount: 40000,
        ),
      ];
      final total = BalanceCalculator.computeTotal(
        openingBalances: {'A': 100000, 'B': 0},
        entries: entries,
      );
      expect(total, 100000);
    });

    test('transaksi soft-deleted diabaikan', () {
      final balance = BalanceCalculator.compute(
        accountId: 'A',
        openingBalance: 100000,
        entries: const [
          TransactionEntry(
            id: '1',
            accountId: 'A',
            type: 'expense',
            amount: 50000,
            isDeleted: true,
          ),
        ],
      );
      expect(balance, 100000);
    });
  });
}
