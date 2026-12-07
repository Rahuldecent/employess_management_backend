import { createClient, RedisClientType } from "redis";

let client: RedisClientType | null = null;

const MAX_RECONNECT_ATTEMPTS = 10;

export async function getRedisClient(): Promise<RedisClientType> {
  if (client) return client;

  const newClient = createClient({
    socket: {
      host: process.env.REDIS_HOST || "127.0.0.1",
      port: parseInt(process.env.REDIS_PORT || "6379"),
      reconnectStrategy(retries: number) {
        if (retries > MAX_RECONNECT_ATTEMPTS) {
          console.error(`[Redis] Giving up after ${retries} attempts`);
          return new Error("Redis max reconnect attempts exceeded");
        }
        const delay = Math.min(retries * 100, 3000);
        console.warn(`[Redis] Reconnecting in ${delay}ms... (attempt ${retries})`);
        return delay;
      },
    },
    password: process.env.REDIS_PASSWORD || undefined,
  }) as RedisClientType;

  newClient.on("connect",     () => console.log("[Redis] ✅ Connected"));
  newClient.on("error",  (err: Error) => console.error("[Redis] ❌ Error:", err.message));
  newClient.on("reconnecting", () => console.warn("[Redis] 🔄 Reconnecting..."));

  try {
    await newClient.connect();
  } catch (err) {
    client = null;
    throw err;
  }

  client = newClient;
  return client;
}

