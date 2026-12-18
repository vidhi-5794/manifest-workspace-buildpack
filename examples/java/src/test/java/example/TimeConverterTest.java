package example;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;

class TimeConverterTest {
    @Test
    void convertsOneHourToSeconds() {
        assertEquals(3600L, TimeConverter.minutesToSeconds(60));
    }

    @Test
    void convertsZeroMinutesToZeroSeconds() {
        assertEquals(0L, TimeConverter.minutesToSeconds(0));
    }
}
