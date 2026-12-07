  import { Response } from 'express'
  import type { ApiMeta, PaginatedData } from '../types/response.types'

  export class AppResponse {

    // ── 2xx Success ───────────────────────────────────────────

    static ok<T>(res: Response, data: T, message = 'Success') {
      return res.status(200).json({
        success: true,
        message,
        data,
        timestamp: new Date().toISOString(),
      })
    }

    static created<T>(res: Response, data: T, message = 'Created successfully') {
      return res.status(201).json({
        success: true,
        message,
        data,
        timestamp: new Date().toISOString(),
      })
    }

    static noContent(res: Response) {
      return res.status(204).send()
    }

    static paginated<T>(res: Response, payload: PaginatedData<T>, message = 'Success') {
      return res.status(200).json({
        success: true,
        message,
        data:  payload.data,
        meta:  payload.meta,
        timestamp: new Date().toISOString(),
      })
    }

    // ── 4xx / 5xx Errors ──────────────────────────────────────

    static badRequest(res: Response, message = 'Bad request', errors?: unknown) {
      return res.status(400).json({
        success: false,
        message,
        ...(typeof errors === 'object' && errors !== null ? { errors } : {}),
        timestamp: new Date().toISOString(),
      })
    }

    static unauthorized(res: Response, message = 'Unauthorized') {
      return res.status(401).json({
        success: false, message,
        timestamp: new Date().toISOString(),
      })
    }

    static forbidden(res: Response, message = 'Forbidden') {
      return res.status(403).json({
        success: false, message,
        timestamp: new Date().toISOString(),
      })
    }

    static notFound(res: Response, message = 'Resource not found') {
      return res.status(404).json({
        success: false, message,
        timestamp: new Date().toISOString(),
      })
    }

    static conflict(res: Response, message = 'Conflict') {
      return res.status(409).json({
        success: false, message,
        timestamp: new Date().toISOString(),
      })
    }

    static serverError(res: Response, message = 'Internal server error') {
      return res.status(500).json({
        success: false, message,
        timestamp: new Date().toISOString(),
      })
    }
  }