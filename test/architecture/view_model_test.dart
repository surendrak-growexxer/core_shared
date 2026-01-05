import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:core_shared/src/architecture/view_model.dart';
import 'package:core_shared/src/error/failure.dart';

class TestViewModel extends BaseViewModel {
  void testSetState(ViewState state) {
    setState(state);
  }

  void testSetError(Failure failure) {
    setError(failure);
  }

  void testSetSuccess() {
    setSuccess();
  }

  void testSetBusy() {
    setBusy();
  }

  void testSetIdle() {
    setIdle();
  }
}

void main() {
  group('BaseViewModel', () {
    late TestViewModel viewModel;

    setUp(() {
      viewModel = TestViewModel();
    });

    test('initial state is idle', () {
      expect(viewModel.state, equals(ViewState.idle));
      expect(viewModel.isBusy, isFalse);
      expect(viewModel.isError, isFalse);
      expect(viewModel.isSuccess, isFalse);
    });

    test('setState updates state', () {
      viewModel.testSetState(ViewState.busy);
      expect(viewModel.state, equals(ViewState.busy));
    });

    test('setBusy sets busy state', () {
      viewModel.testSetBusy();
      expect(viewModel.state, equals(ViewState.busy));
      expect(viewModel.isBusy, isTrue);
      expect(viewModel.failure, isNull);
      expect(viewModel.errorMessage, isNull);
    });

    test('setIdle sets idle state', () {
      viewModel.testSetIdle();
      expect(viewModel.state, equals(ViewState.idle));
      expect(viewModel.isBusy, isFalse);
    });

    test('setSuccess sets success state', () {
      viewModel.testSetSuccess();
      expect(viewModel.state, equals(ViewState.success));
      expect(viewModel.isSuccess, isTrue);
      expect(viewModel.failure, isNull);
      expect(viewModel.errorMessage, isNull);
    });

    test('setError sets error state', () {
      const failure = NetworkFailure(message: 'Test error');
      viewModel.testSetError(failure);

      expect(viewModel.state, equals(ViewState.error));
      expect(viewModel.isError, isTrue);
      expect(viewModel.failure, equals(failure));
      expect(viewModel.errorMessage, equals('Test error'));
    });

    test('setError clears previous success state', () {
      viewModel.testSetSuccess();
      const failure = NetworkFailure(message: 'Test error');
      viewModel.testSetError(failure);

      expect(viewModel.state, equals(ViewState.error));
      expect(viewModel.failure, equals(failure));
    });

    test('setSuccess clears previous error state', () {
      const failure = NetworkFailure(message: 'Test error');
      viewModel.testSetError(failure);
      viewModel.testSetSuccess();

      expect(viewModel.state, equals(ViewState.success));
      expect(viewModel.failure, isNull);
      expect(viewModel.errorMessage, isNull);
    });

    test('setBusy clears previous error state', () {
      const failure = NetworkFailure(message: 'Test error');
      viewModel.testSetError(failure);
      viewModel.testSetBusy();

      expect(viewModel.state, equals(ViewState.busy));
      expect(viewModel.failure, isNull);
      expect(viewModel.errorMessage, isNull);
    });

    group('safeOperation', () {
      test('sets busy state before operation', () async {
        await viewModel.safeOperation(() async {
          expect(viewModel.isBusy, isTrue);
          return const Right('success');
        });

        expect(viewModel.isBusy, isFalse);
      });

      test('handles success case', () async {
        var onSuccessCalled = false;
        await viewModel.safeOperation(
          () async => const Right('success'),
          onSuccess: (data) {
            onSuccessCalled = true;
            expect(data, equals('success'));
          },
        );

        expect(viewModel.isSuccess, isTrue);
        expect(onSuccessCalled, isTrue);
        expect(viewModel.failure, isNull);
      });

      test('handles error case', () async {
        const failure = NetworkFailure(message: 'Test error');
        var onErrorCalled = false;

        await viewModel.safeOperation(
          () async => const Left(failure),
          onError: (error) {
            onErrorCalled = true;
            expect(error, equals(failure));
          },
        );

        expect(viewModel.isError, isTrue);
        expect(onErrorCalled, isTrue);
        expect(viewModel.failure, equals(failure));
      });

      test('works without callbacks', () async {
        await viewModel.safeOperation(() async => const Right('success'));

        expect(viewModel.isSuccess, isTrue);
      });

      test('handles error without callbacks', () async {
        const failure = NetworkFailure(message: 'Test error');
        await viewModel.safeOperation(() async => const Left(failure));

        expect(viewModel.isError, isTrue);
        expect(viewModel.failure, equals(failure));
      });
    });
  });
}
