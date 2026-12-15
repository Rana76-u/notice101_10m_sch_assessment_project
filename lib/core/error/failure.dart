sealed class NoticesFailure implements Exception {
  const NoticesFailure();
}

final class NetworkFailure extends NoticesFailure {
  const NetworkFailure();
}

final class ServerFailure extends NoticesFailure {
  const ServerFailure();
}

final class DataFailure extends NoticesFailure {
  const DataFailure();
}
