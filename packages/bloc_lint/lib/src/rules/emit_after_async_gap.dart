import 'package:bloc_lint/bloc_lint.dart';

/// {@template emit_after_async_gap}
/// The emit_after_async_gap lint rule.
/// 
/// This rule warns when emit is used across async gaps without checking
/// whether the instance is closed.
/// {@endtemplate}
class EmitAfterAsyncGap extends LintRule {
  /// {@macro emit_after_async_gap}
  EmitAfterAsyncGap([Severity? severity])
    : super(name: rule, severity: severity ?? Severity.warning);

  /// The name of the lint rule.
  static const rule = 'emit_after_async_gap';

  @override
  Listener? create(LintContext context) => _Listener(context);
}

class _Listener extends Listener {
  _Listener(this.context);

  final LintContext context;
  
  bool _isAsyncMethod = false;
  bool _hasAwait = false;
  bool _hasIsClosedCheck = false;
  bool _emitAfterAwait = false;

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
    _isAsyncMethod = false;
    _hasAwait = false;
    _hasIsClosedCheck = false;
    _emitAfterAwait = false;
  }

  @override
  void handleAsyncModifier(Token? asyncToken, Token? starToken) {
    if (asyncToken != null) {
      _isAsyncMethod = true;
    }
  }

  @override
  void handleAwaitExpression(Token awaitToken, Token beginToken) {
    if (_isAsyncMethod) {
      _hasAwait = true;
    }
  }

  @override
  void handleMethodInvocation(
    Token methodName,
    Token leftParenthesis,
    Token? rightParenthesis,
  ) {
    if (!_isAsyncMethod || !_hasAwait) return;

    // Check for emit method calls after await
    if (methodName.lexeme == 'emit') {
      _emitAfterAwait = true;
    }
  }

  @override
  void handleBinaryExpression(Token token) {
    if (!_isAsyncMethod || !_hasAwait) return;

    // Check for isClosed checks
    if (token.lexeme == '!' && token.next?.lexeme == 'isClosed') {
      _hasIsClosedCheck = true;
    }
    if (token.lexeme == 'isClosed' && token.previous?.lexeme == '!') {
      _hasIsClosedCheck = true;
    }
  }

  @override
  void endMethod(
    Token? getOrSet,
    Token beginToken,
    Token? beginParam,
    Token? endParam,
    Token endToken,
  ) {
    if (_isAsyncMethod && _hasAwait && _emitAfterAwait && !_hasIsClosedCheck) {
      context.reportToken(
        token: endToken,
        message: 'Avoid using emit across async gaps without checking if the instance is closed.',
        hint: 'Check if the instance is closed before calling emit after an async gap. For example: if (!isClosed) emit(...)',
      );
    }
    
    _isAsyncMethod = false;
    _hasAwait = false;
    _hasIsClosedCheck = false;
    _emitAfterAwait = false;
  }
}