/// Exceção de violação de contexto multi-tenant (infraestrutura).
class TenantContextException implements Exception {
  TenantContextException(this.message);

  final String message;

  @override
  String toString() => 'TenantContextException: $message';
}
