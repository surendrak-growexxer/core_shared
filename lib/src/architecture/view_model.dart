import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import '../../core_shared.dart';

enum ViewState { idle, busy, error, success }

abstract class BaseViewModel extends ChangeNotifier {
  ViewState _state = ViewState.idle;
  Failure? _failure;
  String? _errorMessage;

  ViewState get state => _state;
  Failure? get failure => _failure;
  String? get errorMessage => _errorMessage;

  bool get isBusy => _state == ViewState.busy;
  bool get isError => _state == ViewState.error;
  bool get isSuccess => _state == ViewState.success;

  void setState(ViewState viewState) {
    _state = viewState;
    notifyListeners();
  }

  void setError(Failure failure) {
    _failure = failure;
    _errorMessage = failure.message;
    setState(ViewState.error);
  }

  void setSuccess() {
    _failure = null;
    _errorMessage = null;
    setState(ViewState.success);
  }

  void setBusy() {
    _failure = null;
    _errorMessage = null;
    setState(ViewState.busy);
  }

  void setIdle() {
    setState(ViewState.idle);
  }

  /// Helper to execute a UseCase and handle state automatically
  Future<void> safeOperation<T>(
    Future<Either<Failure, T>> Function() operation, {
    void Function(T data)? onSuccess,
    void Function(Failure failure)? onError,
  }) async {
    setBusy();
    final result = await operation();
    result.fold(
      (l) {
        setError(l);
        onError?.call(l);
      },
      (r) {
        setSuccess();
        onSuccess?.call(r);
      },
    );
  }
}
