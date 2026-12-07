import { z } from 'zod'
import dotenv from 'dotenv'
dotenv.config()

// Validate env vars at startup — crash fast if anything is missing
const envSchema = z.object({
  NODE_ENV:    z.enum(['development', 'production', 'test']).default('development'),
  PORT:        z.coerce.number().default(3000),

  DB_HOST:     z.string(),
  DB_PORT:     z.coerce.number().default(5432),
  DB_USER:     z.string(),
  DB_PASSWORD: z.string(),
  DB_NAME:     z.string(),

  JWT_SECRET:  z.string().min(32),   // enforce a decent secret length
  JWT_EXPIRES: z.string().default('7d'),

  CORS_ORIGIN: z.string().default('http://localhost:5173'),
})

const parsed = envSchema.safeParse(process.env)
if (!parsed.success) {
  console.error('Invalid environment variables:')
  console.error(parsed.error.flatten().fieldErrors)
  process.exit(1)   // crash immediately — do not start with bad config
}

export const env = parsed.data