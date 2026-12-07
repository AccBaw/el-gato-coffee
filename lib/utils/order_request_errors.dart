// PostgreSQL data and integrity errors, and explicit validation exceptions,
// roll back the RPC transaction. Unknown/network errors remain retryable
// with the original request ID to prevent duplicate orders.
bool isRejectedOrderCode(String? code) =>
    code == 'P0001' ||
    (code?.startsWith('22') ?? false) ||
    (code?.startsWith('23') ?? false);
