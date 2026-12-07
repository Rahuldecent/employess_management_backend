import winston from 'winston'

const { combine, timestamp, printf, colorize, errors, json } = winston.format

// ── Dev format: human-readable coloured lines ─────────────
const devFormat = combine(
  colorize({ all: true }),
  timestamp({ format: 'HH:mm:ss' }),
  errors({ stack: true }),
  printf(({ level, message, timestamp, stack, ...meta }) => {
    const metaStr = Object.keys(meta).length
      ? ' ' + JSON.stringify(meta)
      : ''
    return `${timestamp} [${level}] ${stack ?? message}${metaStr}`
  })
)

// ── Prod format: structured JSON (consumed by log aggregators) ─
const prodFormat = combine(
  timestamp(),
  errors({ stack: true }),
  json()
)

export const logger = winston.createLogger({
  level: process.env.LOG_LEVEL ?? (process.env.NODE_ENV === 'production' ? 'warn' : 'debug'),
  format: process.env.NODE_ENV === 'production' ? prodFormat : devFormat,
  transports: [
    new winston.transports.Console(),

    // Write errors to a dedicated file in production
    ...(process.env.NODE_ENV === 'production'
      ? [
          new winston.transports.File({ filename: 'logs/error.log',   level: 'error' }),
          new winston.transports.File({ filename: 'logs/combined.log' }),
        ]
      : []
    ),
  ],
  // Don't crash the process on logger errors
  exitOnError: false,
})