import 'package:bloc_lint/bloc_lint.dart';

/// {@template use_emit_synchronously}
/// The use_emit_synchronously lint rule.
/// {@endtemplate}
class UseEmitSynchronously extends LintRule {
  /// {@macro use_emit_synchronously}
  UseEmitSynchronously([Severity? severity])
      : super(name: rule, severity: severity ?? Severity.warning);

  /// The name of the lint rule.
  static const rule = 'use_emit_synchronously';

  @override
  Listener? create(LintContext context) => _Listener(context);
}

class _Listener extends Listener {
  _Listener(this.context);

  final LintContext context;

  bool _isAsync = false;
  bool _hasAwait = false;
  bool _hasIsClosedCheck = false;

  @override
  void beginMethod(
    DeclarationKind declarationKind,
    Token? augmentToken,
    Token? externalToken,
    Token? staticToken,
    Token? covariantToken,
    Token? varFinalOrConst,
    Token? getOrSet,
    Token name,
    String? enclosingDeclarationName,
  ) {
    if (declarationKind != DeclarationKind.Class) return;
    if (!(enclosingDeclarationName?.endsWith('Bloc') ?? false) &&
        !(enclosingDeclarationName?.endsWith('Cubit') ?? false)) {
      return;
    }

    _isAsync = name.next?.next?.lexeme == 'async';
    _hasAwait = false;
    _hasIsClosedCheck = false;
  }

  @override
  void endMethod(
    DeclarationKind declarationKind,
    Token? augmentToken,
    Token? externalToken,
    Token? staticToken,
    Token? covariantToken,
    Token? varFinalOrConst,
    Token? getOrSet,
    Token name,
  ) {
    _isAsync = false;
    _hasAwait = false;
    _hasIsClosedCheck = false;
  }

  @override
  void handleAwaitExpression(Token awaitToken) {
    if (_isAsync) {
      _hasAwait = true;
    }
  }

  @override
  void handleIdentifier(Token token, IdentifierContext context) {
    if (!_isAsync) return;

    if (token.lexeme == 'emit' && context.inInvocation) {
      if (_hasAwait && !_hasIsClosedCheck) {
        this.context.reportToken(
              token: token,
              message:
                  'Do not use `emit` across asynchronous gaps without checking `isClosed`.',
              hint:
                  'Ensure that `isClosed` is checked before calling `emit` after an `await`.',
            );
      }
    } else if (token.lexeme == 'isClosed') {
      _hasIsClosedCheck = true;
    }
  }
}
