import 'package:equatable/equatable.dart';

sealed class PosCheckoutState extends Equatable {
  const PosCheckoutState();

  @override
  List<Object?> get props => [];
}

class PosCheckoutIdle extends PosCheckoutState {
  const PosCheckoutIdle();
}

class PosCheckoutLoading extends PosCheckoutState {
  const PosCheckoutLoading();
}

class PosCheckoutSuccess extends PosCheckoutState {
  final String transactionNumber;
  const PosCheckoutSuccess(this.transactionNumber);

  @override
  List<Object?> get props => [transactionNumber];
}

class PosCheckoutError extends PosCheckoutState {
  final String message;
  const PosCheckoutError(this.message);

  @override
  List<Object?> get props => [message];
}
