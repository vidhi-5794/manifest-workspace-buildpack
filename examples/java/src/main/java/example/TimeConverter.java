package example;

public final class TimeConverter {
    private TimeConverter() {
    }

    public static long minutesToSeconds(int minutes) {
        return minutes * 60L;
    }
}
