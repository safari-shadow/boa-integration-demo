class TransactionSuccess {
  final String transactionId;
  final String transactionReference;
  final String amount;
  final String currency;
  final String status;
  final String beneficiaryName;
  final String phoneNumber;

  TransactionSuccess({
    required this.transactionId,
    required this.transactionReference,
    required this.amount,
    required this.currency,
    required this.status,
    required this.beneficiaryName,
    required this.phoneNumber,
  });
}
