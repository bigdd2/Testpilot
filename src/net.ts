/** Timeout + automatic retry for slow mobile networks. */
export async function withTimeoutRetry<T>(
  fn: () => Promise<T>,
  { timeoutMs = 8000, retries = 2 }: { timeoutMs?: number; retries?: number } = {},
): Promise<T> {
  let lastError: unknown;
  for (let attempt = 0; attempt <= retries; attempt++) {
    try {
      return await Promise.race([
        fn(),
        new Promise<never>((_, reject) =>
          setTimeout(() => reject(new Error('Connection timed out')), timeoutMs),
        ),
      ]);
    } catch (e) {
      lastError = e;
      if (attempt < retries) {
        // Brief backoff so a flaky 3G link can recover.
        await new Promise((r) => setTimeout(r, 800 * (attempt + 1)));
      }
    }
  }
  throw lastError;
}
