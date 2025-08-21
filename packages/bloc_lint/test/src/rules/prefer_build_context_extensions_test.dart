import 'package:bloc_lint/bloc_lint.dart';
import 'package:test/test.dart';

import '../lint_test_helper.dart';

void main() {
  group('PreferBuildContextExtensions', () {
    lintTest(
      'BlocProvider.of(context)',
      rule: PreferBuildContextExtensions.new,
      path: 'lib/main.dart',
      content: '''
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final counterCubit = BlocProvider.of<CounterCubit>(context);
                         ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    return Container();
  }
}
''',
    );

    lintTest(
      'BlocProvider.of(context, listen: true)',
      rule: PreferBuildContextExtensions.new,
      path: 'lib/main.dart',
      content: '''
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final counterCubit = BlocProvider.of<CounterCubit>(context, listen: true);
                         ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    return Container();
  }
}
''',
    );

    lintTest(
      'BlocProvider.of(context, listen: false)',
      rule: PreferBuildContextExtensions.new,
      path: 'lib/main.dart',
      content: '''
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final counterCubit = BlocProvider.of<CounterCubit>(context, listen: false);
                         ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^
    return Container();
  }
}
''',
    );

    lintTest(
      'No lint for context.read',
      rule: PreferBuildContextExtensions.new,
      path: 'lib/main.dart',
      content: '''
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final counterCubit = context.read<CounterCubit>();
    return Container();
  }
}
''',
    );

    lintTest(
      'No lint for context.watch',
      rule: PreferBuildContextExtensions.new,
      path: 'lib/main.dart',
      content: '''
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final counterCubit = context.watch<CounterCubit>();
    return Container();
  }
}
''',
    );
  });
}
