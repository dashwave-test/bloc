import 'package:bloc_lint/src/rules/rules.dart';
import 'package:test/test.dart';

import '../lint_test_helper.dart';

void main() {
  group(UseEmitSynchronously, () {
    lintTest(
      'lints when emit is called in an async method after an await in a bloc',
      rule: UseEmitSynchronously.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

class CounterBloc extends Bloc<int, int> {
  CounterBloc() : super(0);

  void foo() async {
    await Future.delayed(Duration.zero);
    emit(1);
   ^^^^
  }
}
''',
    );

    lintTest(
      'lints when emit is called in an async method after an await in a cubit',
      rule: UseEmitSynchronously.new,
      path: 'counter_cubit.dart',
      content: '''
import 'package:bloc/bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);

  void foo() async {
    await Future.delayed(Duration.zero);
    emit(1);
   ^^^^
  }
}
''',
    );

    lintTest(
      'does not lint when emit is called synchronously in a bloc',
      rule: UseEmitSynchronously.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

class CounterBloc extends Bloc<int, int> {
  CounterBloc() : super(0);

  void foo() {
    emit(1);
  }
}
''',
    );

    lintTest(
      'does not lint when emit is called synchronously in a cubit',
      rule: UseEmitSynchronously.new,
      path: 'counter_cubit.dart',
      content: '''
import 'package:bloc/bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);

  void foo() {
    emit(1);
  }
}
''',
    );

    lintTest(
      'does not lint when isClosed is checked before emit in a bloc',
      rule: UseEmitSynchronously.new,
      path: 'counter_bloc.dart',
      content: '''
import 'package:bloc/bloc.dart';

class CounterBloc extends Bloc<int, int> {
  CounterBloc() : super(0);

  void foo() async {
    await Future.delayed(Duration.zero);
    if (isClosed) return;
    emit(1);
  }
}
''',
    );

    lintTest(
      'does not lint when isClosed is checked before emit in a cubit',
      rule: UseEmitSynchronously.new,
      path: 'counter_cubit.dart',
      content: '''
import 'package:bloc/bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);

  void foo() async {
    await Future.delayed(Duration.zero);
    if (isClosed) return;
    emit(1);
  }
}
''',
    );

    lintTest(
      'does not lint when method is not in a bloc or cubit',
      rule: UseEmitSynchronously.new,
      path: 'helper.dart',
      content: '''
class Helper {
  void emit(int i) {}

  void foo() async {
    await Future.delayed(Duration.zero);
    emit(1);
  }
}
''',
    );
  });
}
