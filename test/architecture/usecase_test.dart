import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:core_shared/src/architecture/usecase.dart';
import 'package:core_shared/src/error/failure.dart';

class TestParams {
  final String value;
  const TestParams(this.value);
}

class TestUseCase extends UseCase<String, TestParams> {
  @override
  Future<Either<Failure, String>> call(TestParams params) async {
    if (params.value.isEmpty) {
      return const Left(ValidationFailure(message: 'Empty value'));
    }
    return Right('Result: ${params.value}');
  }
}

class TestStreamUseCase extends StreamUseCase<String, TestParams> {
  @override
  Stream<Either<Failure, String>> call(TestParams params) async* {
    if (params.value.isEmpty) {
      yield const Left(ValidationFailure(message: 'Empty value'));
      return;
    }
    yield Right('Result: ${params.value}');
  }
}

void main() {
  group('UseCase', () {
    test('call method executes successfully', () async {
      final useCase = TestUseCase();
      final result = await useCase.call(const TestParams('test'));

      expect(result.isRight(), isTrue);
      result.fold(
        (l) => fail('Should not return failure'),
        (r) => expect(r, equals('Result: test')),
      );
    });

    test('call method handles failure', () async {
      final useCase = TestUseCase();
      final result = await useCase.call(const TestParams(''));

      expect(result.isLeft(), isTrue);
      result.fold(
        (l) => expect(l, isA<ValidationFailure>()),
        (r) => fail('Should not return success'),
      );
    });
  });

  group('NoParams', () {
    test('creates NoParams instance', () {
      const params = NoParams();
      expect(params, isA<NoParams>());
    });

    test('NoParams instances are equal', () {
      const params1 = NoParams();
      const params2 = NoParams();
      expect(params1, equals(params2));
    });
  });

  group('StreamUseCase', () {
    test('call method emits success', () async {
      final useCase = TestStreamUseCase();
      final stream = useCase.call(const TestParams('test'));

      await expectLater(
        stream,
        emits(
          predicate<Either<Failure, String>>(
            (either) => either.fold((l) => false, (r) => r == 'Result: test'),
          ),
        ),
      );
    });

    test('call method emits failure', () async {
      final useCase = TestStreamUseCase();
      final stream = useCase.call(const TestParams(''));

      await expectLater(
        stream,
        emits(
          predicate<Either<Failure, String>>(
            (either) =>
                either.fold((l) => l is ValidationFailure, (r) => false),
          ),
        ),
      );
    });
  });
}
