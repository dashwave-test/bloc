import 'package:bloc_lint/src/rules/avoid_build_context_extensions.dart';
import 'package:test/test.dart';

import '../lint_test_helper.dart';

void main() {
  group(AvoidBuildContextExtensions, () {
    group('lints when', () {
      group('context.read', () {
        lintTest(
          'is used in a field assignment',
          rule: AvoidBuildContextExtensions.new,
          path: 'my_widget.dart',
          content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MyBloc>();
    return Container();
  }
}
''',
          expectedLints: [
            'Avoid using BuildContext extensions (context.read).',
          ],
        );

        lintTest(
          'is used in a method call',
          rule: AvoidBuildContextExtensions.new,
          path: 'my_widget.dart',
          content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<MyBloc>().add(MyEvent());
    return Container();
  }
}
''',
          expectedLints: [
            'Avoid using BuildContext extensions (context.read).',
          ],
        );
      });

      group('context.watch', () {
        lintTest(
          'is used in a field assignment',
          rule: AvoidBuildContextExtensions.new,
          path: 'my_widget.dart',
          content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<MyBloc>();
    return Container();
  }
}
''',
          expectedLints: [
            'Avoid using BuildContext extensions (context.watch).',
          ],
        );

        lintTest(
          'is used in a method call',
          rule: AvoidBuildContextExtensions.new,
          path: 'my_widget.dart',
          content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<MyBloc>().state;
    return Container();
  }
}
''',
          expectedLints: [
            'Avoid using BuildContext extensions (context.watch).',
          ],
        );
      });

      group('context.select', () {
        lintTest(
          'is used in a field assignment',
          rule: AvoidBuildContextExtensions.new,
          path: 'my_widget.dart',
          content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final value = context.select<MyBloc, int>((bloc) => bloc.state.value);
    return Container();
  }
}
''',
          expectedLints: [
            'Avoid using BuildContext extensions (context.select).',
          ],
        );
      });
    });

    group('does not lint when', () {
      lintTest(
        'context is used without extensions',
        rule: AvoidBuildContextExtensions.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<MyBloc>(context);
    return Container();
  }
}
''',
        expectedLints: [],
      );

      lintTest(
        'context.read is used with a non-bloc type',
        rule: AvoidBuildContextExtensions.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final value = context.read<String>();
    return Container();
  }
}
''',
        expectedLints: [],
      );

      lintTest(
        'context.watch is used with a non-bloc type',
        rule: AvoidBuildContextExtensions.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final value = context.watch<String>();
    return Container();
  }
}
''',
        expectedLints: [],
      );

      lintTest(
        'context.select is used with a non-bloc type',
        rule: AvoidBuildContextExtensions.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final value = context.select<String, int>((s) => s.length);
    return Container();
  }
}
''',
        expectedLints: [],
      );

      lintTest(
        'context.something is used',
        rule: AvoidBuildContextExtensions.new,
        path: 'my_widget.dart',
        content: '''
import 'package:flutter/widgets.dart';

extension BuildContextX on BuildContext {
  void something() {}
}

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    context.something();
    return Container();
  }
}
''',
        expectedLints: [],
      );
    });
  });
}