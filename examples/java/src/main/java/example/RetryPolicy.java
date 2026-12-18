package example;

import java.time.Duration;
import java.util.Optional;
import java.util.Set;

public final class RetryPolicy {
    private static final Set<String> SAFE_TO_REPEAT = Set.of("GET", "HEAD", "PUT", "DELETE");
    private static final Set<Integer> TRANSIENT_STATUS = Set.of(429, 502, 503, 504);
    private static final int MAX_RETRIES = 3;

    private RetryPolicy() {
    }

    public static Optional<Duration> nextDelay(String method, int status, int retriesUsed) {
        if (retriesUsed < 0) {
            throw new IllegalArgumentException("retriesUsed must be nonnegative");
        }
        if (retriesUsed >= MAX_RETRIES || !SAFE_TO_REPEAT.contains(method) || !TRANSIENT_STATUS.contains(status)) {
            return Optional.empty();
        }
        return Optional.of(Duration.ofMillis(250L * (1L << retriesUsed)));
    }
}
