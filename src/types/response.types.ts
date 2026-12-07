export interface ApiResponse<T = null> {
  success:   boolean
  message:   string
  data?:     T
  errors?:   ValidationErrors
  meta?:     ApiMeta
  timestamp: string
}

// Pagination metadata block
export interface ApiMeta {
  page:       number
  limit:      number
  total:      number
  totalPages: number
  hasNext:    boolean
  hasPrev:    boolean
}

// Wrapper for paginated list responses
export interface PaginatedData<T> {
  data: T[]
  meta: ApiMeta
}

// Zod field errors shape
export type ValidationErrors = Record<string, string[]>

// Convenience — typed success / error discriminated union
export type SuccessResponse<T> = ApiResponse<T> & { success: true;  data: T    }
export type ErrorResponse      = ApiResponse      & { success: false; data?: never }