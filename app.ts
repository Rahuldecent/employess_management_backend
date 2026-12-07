import express, { NextFunction, Request, Response } from 'express'
import cors from 'cors'
import helmet from 'helmet'
// import rateLimit from 'express-rate-limit'
import authRouter from './src/routes/auth.routes'
import { errorHandler } from './src/middlewares/errorHandler'
import { requestLogger } from './src/middlewares/requestLogger'
import { env } from './src/config/env'
import {rateLimiter}  from  "./src/middlewares/rateLimiter"

export const app = express()

// ── Security headers ──────────────────────────────────────
app.use(helmet())

// ── CORS ──────────────────────────────────────────────────
app.use(cors({
    origin: env.CORS_ORIGIN,
    credentials: true,
}))

// ── Body parsing ──────────────────────────────────────────
app.use(express.json({ limit: '10kb' }))        // cap payload size
app.use(express.urlencoded({ extended: true }))

// ── Rate limiting ─────────────────────────────────────────
// app.use('/api/auth', rateLimit({
//     windowMs: 15 * 60 * 1000,  // 15 min window
//     max: 20,              // 20 requests per window
//     standardHeaders: true,
//     legacyHeaders: false,
//     message: { success: false, message: 'Too many requests, slow down' },
// }))

// ── Request logging ───────────────────────────────────────
app.use(requestLogger)
app.use(rateLimiter.api)


app.get("/", (
    req: Request,
    res: Response
) => {

    res.json({
        success: true,
        message: "API Working"
    });
});
// ── Health check (no auth needed) ────────────────────────
app.get('/health', (_req, res) => {
    res.json({ status: 'ok', uptime: process.uptime() })
})


app.get("/version", (req, res) => {
  res.json({
    version: "1.0.1"
  });
});
// ── API routes ────────────────────────────────────────────
app.use('/auth', authRouter);

// ── 404 handler ───────────────────────────────────────────
app.use((_req, res) => {
    res.status(404).json({ success: false, message: 'Route not found' })
})

// ── Global error handler (must be last) ──────────────────
app.use(errorHandler)



// custom rate limit



