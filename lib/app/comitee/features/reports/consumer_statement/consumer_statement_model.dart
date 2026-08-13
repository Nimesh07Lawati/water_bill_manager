/// Model for GET /api/KhaneyPaniReport/ConsumerStatement?houseHoldId=...
library;

class ConsumerStatementTransaction {
  const ConsumerStatementTransaction({
    required this.date,
    required this.referenceNumber,
    required this.transactionType,
    required this.description,
    required this.debit,
    required this.credit,
    required this.balance,
  });

  factory ConsumerStatementTransaction.fromJson(Map<String, dynamic> json) {
    return ConsumerStatementTransaction(
      date: json['date'] as String? ?? '',
      referenceNumber: json['referenceNumber'] as String? ?? '',
      transactionType: json['transactionType'] as String? ?? '',
      description: json['description'] as String? ?? '',
      debit: (json['debit'] as num?) ?? 0,
      credit: (json['credit'] as num?) ?? 0,
      balance: (json['balance'] as num?) ?? 0,
    );
  }

  final String date;
  final String referenceNumber;
  final String transactionType;
  final String description;
  final num debit;
  final num credit;
  final num balance;
}

class ConsumerStatement {
  const ConsumerStatement({
    required this.houseHoldId,
    required this.consumerName,
    required this.consumerId,
    required this.meterNumber,
    required this.totalBilled,
    required this.totalPaid,
    required this.outStandingAmount,
    required this.transactions,
  });

  factory ConsumerStatement.fromJson(Map<String, dynamic> json) {
    final rawTransactions = json['transactions'] as List<dynamic>? ?? [];
    return ConsumerStatement(
      houseHoldId: json['houseHoldId'] as String? ?? '',
      consumerName: json['consumerName'] as String? ?? '',
      consumerId: json['consumerId'] as String? ?? '',
      meterNumber: json['meterNumber'] as String? ?? '',
      totalBilled: (json['totalBilled'] as num?) ?? 0,
      totalPaid: (json['totalPaid'] as num?) ?? 0,
      outStandingAmount: (json['outStandingAmount'] as num?) ?? 0,
      transactions: rawTransactions
          .whereType<Map<String, dynamic>>()
          .map(ConsumerStatementTransaction.fromJson)
          .toList(),
    );
  }

  final String houseHoldId;
  final String consumerName;
  final String consumerId;
  final String meterNumber;
  final num totalBilled;
  final num totalPaid;
  final num outStandingAmount;
  final List<ConsumerStatementTransaction> transactions;
}
