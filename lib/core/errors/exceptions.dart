class ServerException implements Exception {
  final String message;
  final int? statusCode;
  const ServerException({required this.message, this.statusCode});

  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String message;
  const NetworkException({required this.message});

  @override
  String toString() => message;
}

class UnauthorizedException implements Exception {
  const UnauthorizedException();

  @override
  String toString() => 'Session expired. Please sign in again.';
}
