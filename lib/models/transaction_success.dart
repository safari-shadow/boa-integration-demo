class TransactionSuccess {
  final String transactionId;
  final String transactionReference;
  final String amount;
  final String phoneNumber;

  TransactionSuccess({
    required this.transactionId,
    required this.transactionReference,
    required this.amount,
    required this.phoneNumber,
  });

  @override
  String toString() {
    return {
      'transactionId': transactionId,
      'transactionReference': transactionReference,
      'amount': amount,
      'phoneNumber': phoneNumber,
    }.toString();
  }
}
