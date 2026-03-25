package ratelimiter;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.time.Instant;
import redis.clients.jedis.Jedis;
import redis.clients.jedis.JedisPool;

public class RateLimiter {

  private final Jedis redis;
  private final String label;
  private final long maxRequestCount;
  private final long timeWindowSeconds;

  public RateLimiter(Jedis redis, String label, long maxRequestCount, long timeWindowSeconds) {
    this.redis = redis;
    this.label = label;
    this.maxRequestCount = maxRequestCount;
    this.timeWindowSeconds = timeWindowSeconds;
  }

  public boolean pass() {
    double currentTime = System.currentTimeMillis() / 1000.0;

    long currentWindow = (long)(currentTime / this.timeWindowSeconds);
    long previousWindow = currentWindow - 1;

    String currentValue = redis.hget(label, String.valueOf(currentWindow));
    String previousValue = redis.hget(label, String.valueOf(previousWindow));
    int currentCount = currentValue != null ? Integer.valueOf(currentValue) : 0;
    int previousCount = previousValue != null ? Integer.valueOf(previousValue) : 0;

    double total = previousCount * (1.0 - ((currentTime - (currentWindow * this.timeWindowSeconds)) / this.timeWindowSeconds)) + currentCount;

    if (total < this.maxRequestCount) {
      redis.hincrBy(label, String.valueOf(currentWindow), 1);
      redis.expire(label, 2 * this.timeWindowSeconds);
      return true;
    }
    else {
      return false;
    }
  }

  public static void main(String[] args) {
    JedisPool pool = new JedisPool("localhost", 6379);

    try (Jedis redis = pool.getResource()) {
      RateLimiter rateLimiter = new RateLimiter(redis, "pr_rate", 1, 1);

      BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
      long prev = Instant.now().toEpochMilli();
      long now;

      while (true) {
        try {
          String s = br.readLine();
          if (s == null || s.equals("q")) {
            return;
          }
          boolean passed = rateLimiter.pass();

          now = Instant.now().toEpochMilli();
          if (passed) {
            System.out.printf("%d ms: %s", now - prev, "passed");
            prev = now;
          } else {
            System.out.printf("%d ms: %s", now - prev, "limited");
          }
        } catch (IOException e) {
          e.printStackTrace();
        }
      }

    }
  }
}
