package example;

import org.junit.jupiter.api.Test;

import java.time.Duration;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class RetryPolicyTest {
    @Test
    void backsOffOnTransientResponses() {
        assertEquals(Duration.ofMillis(250), RetryPolicy.nextDelay("GET", 503, 0).orElseThrow());
        assertEquals(Duration.ofMillis(500), RetryPolicy.nextDelay("GET", 429, 1).orElseThrow());
        assertEquals(Duration.ofSeconds(1), RetryPolicy.nextDelay("GET", 502, 2).orElseThrow());
    }

    @Test
    void neverRetriesChargeCreation() {
        assertTrue(RetryPolicy.nextDelay("POST", 503, 0).isEmpty());
    }

    @Test
    void stopsAtRetryLimit() {
        assertTrue(RetryPolicy.nextDelay("GET", 504, 3).isEmpty());
    }

    @Test
    void skipsPermanentErrors() {
        assertTrue(RetryPolicy.nextDelay("GET", 404, 0).isEmpty());
    }
}
