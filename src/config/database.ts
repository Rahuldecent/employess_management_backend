import { Pool } from 'pg'
import { env }  from './env'
import { logger } from '../utils/logger'

export const pool = new Pool({
  host:             env.DB_HOST,
  port:             env.DB_PORT,
  user:             env.DB_USER,
  password:         env.DB_PASSWORD,
  database:         env.DB_NAME,
  max:              10,         
  idleTimeoutMillis: 30_000,       
  connectionTimeoutMillis: 5_000,  
  ssl: env.NODE_ENV === 'production'
    ? { rejectUnauthorized: true }
    : false,
})

// Log pool errors (e.g. DB went away mid-connection)
pool.on('error', (err) => {
  logger.error('Unexpected DB pool error', err)
})

// Optional: verify connection at startup
export async function connectDB() {
  const client = await pool.connect()
  logger.info('Database connected')
  client.release()
}