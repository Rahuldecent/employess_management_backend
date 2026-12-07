import { Request, Response, NextFunction } from 'express'
import { ZodError }    from 'zod'
import { AppError }    from '../utils/AppError'
import { AppResponse } from '../utils/AppResponse'
// import { logger }      from '../utils/logger'

export const errorHandler = (
  err: unknown,
  _req: Request,
  res: Response,
  _next: NextFunction
) => {
  // Zod validation error → 400 with field-level details
  if (err instanceof ZodError) {
    return AppResponse.badRequest(res, 'Validation failed', err.flatten().fieldErrors)
  }

  // Our own operational errors (409, 404, etc.)
  if (err instanceof AppError) {
    const { statusCode, message } = err
    if      (statusCode === 400) return AppResponse.badRequest(res, message)
    else if (statusCode === 401) return AppResponse.unauthorized(res, message)
    else if (statusCode === 403) return AppResponse.forbidden(res, message)
    else if (statusCode === 404) return AppResponse.notFound(res, message)
    else if (statusCode === 409) return AppResponse.conflict(res, message)
    else                         return AppResponse.serverError(res, message)
  }

  // Unexpected errors — log full details, hide internals from client
//   logger.error('Unhandled error', err)
  return AppResponse.serverError(res)
}