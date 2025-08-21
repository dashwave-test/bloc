import 'package:bloc_lint/bloc_lint.dart';

/// {@template prefer_build_context_extensions}
/// A lint that encourages using `context.read/watch/select` instead of
/// `BlocProvider.of(context)`.
/// {@endtemplate}
class PreferBuildContextExtensions extends LintRule {
  /// {@macro prefer_build_context_extensions}
  PreferBuildContextExtensions([Severity? severity])
      : super(
          name: rule,
          severity: severity ?? Severity.warning,
        );

  /// The name of the lint rule.
  static const rule = 'prefer_build_context_extensions';

  @override
  Listener create(LintContext context) => _Listener(context);
}

class _Listener extends Listener {
  _Listener(this.context);

  final LintContext context;

  @override
  void handleIdentifier(Token token, IdentifierContext _) {
    if (token.lexeme != 'of') return;

    final prev = token.previous;
    if (prev == null || prev.type != TokenType.PERIOD) return;

    final target = prev.previous;
    if (target == null || target.lexeme != 'BlocProvider') return;

    final arguments = token.next;
    if (arguments == null ||
        arguments.type != TokenType.OPEN_PAREN ||
        arguments.endGroup == null) return;

    final firstArg = arguments.next;
    if (firstArg == null || firstArg.lexeme != 'context') return;

    // Check for `listen: false`.
    var listenFalse = false;
    var currentToken = firstArg.next;
    while (currentToken != null && currentToken != arguments.endGroup) {
      if (currentToken.lexeme == 'listen') {
        final colon = currentToken.next;
        if (colon != null && colon.type == TokenType.COLON) {
          final value = colon.next;
          if (value != null && value.lexeme == 'false') {
            listenFalse = true;
            break;
          }
        }
      }
      currentToken = currentToken.next;
    }

    final hint = listenFalse
        ? 'Prefer using context.read<Bloc>() instead.'
        : 'Prefer using context.watch<Bloc>() instead.';

    context.reportTokenRange(
      beginToken: target,
      endToken: arguments.endGroup!,
      message: 'Avoid using BlocProvider.of(context).',
      hint: hint,
    );
  }
}
