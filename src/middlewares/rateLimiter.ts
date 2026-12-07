import { Request, Response, NextFunction, RequestHandler } from "express";
import { getRedisClient } from "../config/redis";

interface RateLimiterOptions {
  windowSeconds?: number;
  maxRequests?: number;
  keyPrefix?: string;
  trustProxy?: boolean;
  onLimitReached?: (req: Request, res: Response, info: LimitInfo) => void;
}

interface LimitInfo {
  ip:          string;
  count:       number;
  maxRequests: number;
  ttl:         number;
  resetAt:     string;
}

const LUA_SCRIPT = `
  local count = redis.call("INCR", KEYS[1])
  if count == 1 then
    redis.call("EXPIRE", KEYS[1], ARGV[1])
  end
  return {count, redis.call("TTL", KEYS[1])}
`;

function createRateLimiter(options: RateLimiterOptions = {}): RequestHandler {
  const {
    windowSeconds  = parseInt(process.env.RATE_LIMIT_WINDOW || "5"),
    maxRequests    = parseInt(process.env.RATE_LIMIT_MAX_REQUESTS || "5"),
    keyPrefix      = "rl",
    trustProxy     = false,
    onLimitReached = null,
  } = options;

  return async function rateLimiterMiddleware(
    req: Request,
    res: Response,
    next: NextFunction
  ): Promise<void> {
    
    try {
      const redis = await getRedisClient();

      const ip: string = trustProxy
        ? ((req.headers["x-forwarded-for"] as string) || "")
            .split(",")[0].trim() || req.ip || "unknown"
        : req.ip || "unknown";

      const routeKey = (req.route?.path as string) || req.path || "global";
      const redisKey = `${keyPrefix}:${ip}:${routeKey}`;

      const result = await redis.sendCommand([
        "EVAL",
        LUA_SCRIPT,
        "1",
        redisKey,
        String(windowSeconds),
      ]) as [number, number];

      const count   = Number(result[0]);
      const ttl     = Number(result[1]);

      const remaining = Math.max(0, maxRequests - count);
      const resetTime = Math.floor(Date.now() / 1000) + ttl;
      const resetAt   = new Date(resetTime * 1000).toISOString();

      res.set({
        "X-RateLimit-Limit":     String(maxRequests),
        "X-RateLimit-Remaining": String(remaining),
        "X-RateLimit-Reset":     String(resetTime),
        "X-RateLimit-Window":    String(windowSeconds),
      });

      if (count > maxRequests) {
        res.set("Retry-After", String(ttl));

        const info: LimitInfo = { ip, count, maxRequests, ttl, resetAt };

        if (onLimitReached) {
          onLimitReached(req, res, info);
          return;
        }

        res.status(429).json({
          success:    false,
          error:      "Too Many Requests",
          message:    `Limit is ${maxRequests} requests per ${windowSeconds}s.`,
          retryAfter: ttl,
          resetAt,
        });
        return;
      }

      next();
    } catch (err) {
      console.error("[RateLimit] Redis error — failing open:", (err as Error).message);
      next();
    }
  };
}

export const rateLimiter = {
  // 100 req/min — general API
  api: createRateLimiter({
    windowSeconds: 60,
    maxRequests:   4,
  }),

  auth: createRateLimiter({
    windowSeconds: 900,
    maxRequests:   10,
    keyPrefix:     "rl:auth",
    onLimitReached: (_req, res, { ttl }) => {
      res.status(429).json({
        success: false,
        error:   "Too Many Attempts",
        message: "Too many login attempts. Try again in 15 minutes.",
        retryAfter: ttl,
      });
    },
  }),

  heavy: createRateLimiter({
    windowSeconds: 60,
    maxRequests:   5,
    keyPrefix:     "rl:heavy",
  }),

  custom: createRateLimiter,
};