import { app }        from './app'
import { env }        from './src/config/env'
import { pool }       from './src/config/database'
import { logger }     from './src/utils/logger'

const server = app.listen(env.PORT, () => {
  logger.info(`Server running on port ${env.PORT} [${env.NODE_ENV}]`)
})

// Graceful shutdown — finish in-flight requests before closing
async function shutdown(signal: string) {
  logger.info(`${signal} received — shutting down gracefully`)

  server.close(async () => {
    try {
      await pool.end()
      logger.info('Database pool closed')
      process.exit(0)
    } catch (err) {
      logger.error('Error during shutdown', err)
      process.exit(1)
    }
  })

  // Force kill if graceful close takes too long
  setTimeout(() => {
    logger.error('Forced shutdown after timeout')
    process.exit(1)
  }, 10_000)
}




process.on('SIGTERM', () => shutdown('SIGTERM'))  // Docker / K8s stop
process.on('SIGINT',  () => shutdown('SIGINT'))   // Ctrl+C

// Catch unhandled promise rejections
process.on('unhandledRejection', (reason) => {
  logger.error('Unhandled rejection', reason)
  shutdown('unhandledRejection')
})

// Catch synchronous uncaught exceptions
process.on('uncaughtException', (err) => {
  logger.error('Uncaught exception', err)
  shutdown('uncaughtException')
})