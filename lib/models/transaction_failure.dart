class TransactionFailure {
  final String code;
  final String message;

  TransactionFailure({required this.code, required this.message});

  @override
  String toString() {
    return {'code': code, 'message': message}.toString();
  }
}
