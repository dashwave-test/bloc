import 'package:bloc_lint/bloc_lint.dart';
import 'package:test/test.dart';

import '../lint_test_helper.dart';

void main() {
  group(EmitAfterAsyncGap, () {
    lintTest(
      'does not lint when emit is used synchronously',
      rule: EmitAfterAsyncGap.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

enum CounterEvent { increment, decrement }

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0) {
    on<CounterEvent>((event, emit) {
      emit(state + 1);
    });
  }
}
''',
      expectedDiagnostics: [],
    );

    lintTest(
      'does not lint when emit is used in async method with isClosed check',
      rule: EmitAfterAsyncGap.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

enum CounterEvent { increment, decrement }

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0) {
    on<CounterEvent>((event, emit) async {
      await Future.delayed(Duration(seconds: 1));
      if (!isClosed) {
        emit(state + 1);
      }
    });
  }
}
''',
      expectedDiagnostics: [],
    );

    lintTest(
      'lints when emit is used after async gap without isClosed check',
      rule: EmitAfterAsyncGap.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

enum CounterEvent { increment, decrement }

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0) {
    on<CounterEvent>((event, emit) async {
      await Future.delayed(Duration(seconds: 1));
      emit(state + 1);
    });
  }
}
''',
      expectedDiagnostics: [
        Diagnostic(
          range: Range(
            start: Position(line: 10, character: 5),
            end: Position(line: 10, character: 6),
          ),
          source: 'bloc',
          message: 'Avoid using emit across async gaps without checking if the instance is closed.',
          description: 'https://bloclibrary.dev/lint-rules/emit_after_async_gap',
          hint: 'Check if the instance is closed before calling emit after an async gap. For example: if (!isClosed) emit(...)',
          code: 'emit_after_async_gap',
          severity: Severity.warning,
        ),
      ],
    );

    lintTest(
      'lints when emit is used in cubit after async gap without isClosed check',
      rule: EmitAfterAsyncGap.new,
      path: 'counter_cubit.dart',
      content: '''
import 'package:bloc/bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);

  Future<void> increment() async {
    await Future.delayed(Duration(seconds: 1));
    emit(state + 1);
  }
}
''',
      expectedDiagnostics: [
        Diagnostic(
          range: Range(
            start: Position(line: 8, character: 3),
            end: Position(line: 8, character: 4),
          ),
          source: 'bloc',
          message: 'Avoid using emit across async gaps without checking if the instance is closed.',
          description: 'https://bloclibrary.dev/lint-rules/emit_after_async_gap',
          hint: 'Check if the instance is closed before calling emit after an async gap. For example: if (!isClosed) emit(...)',
          code: 'emit_after_async_gap',
          severity: Severity.warning,
        ),
      ],
    );
  });
}