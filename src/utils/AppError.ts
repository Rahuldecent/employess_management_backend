
import { Request, Response, NextFunction } from 'express'

export class AppError extends Error {
    constructor(
        public message: string,
        public statusCode: number = 500
    ) {
        super(message)
        this.name = 'AppError'
    }
}

// src/middlewares/errorHandler.ts
export const errorHandler = (
    err: any, _req: Request, res: Response, _next: NextFunction
) => {
    const status = err.statusCode ?? 500
    const message = err.message ?? 'Internal server error'
    res.status(status).json({ success: false, message })
}