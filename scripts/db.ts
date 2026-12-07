import { execSync } from 'child_process'
import { readdirSync } from 'fs'
import { join } from 'path'
import dotenv from 'dotenv'

dotenv.config()

const DB_USER = process.env.DB_USER!
const DB_NAME = process.env.DB_NAME!
const DB_HOST = process.env.DB_HOST ?? 'localhost'
const DB_PORT = process.env.DB_PORT ?? '5432'

const command = process.argv[2]  // 'migrate' | 'seed' | 'reset'

function runSqlFile(filePath: string) {
  console.log(`  → ${filePath}`)
  execSync(
    `psql -h ${DB_HOST} -p ${DB_PORT} -U ${DB_USER} -d ${DB_NAME} -f "${filePath}"`,
    {
      stdio: 'inherit',
      env: {
        ...process.env,
        PGPASSWORD: process.env.DB_PASSWORD,
      },
    }
  )
}

function runFolder(folder: string) {
  const dir = join(process.cwd(), folder)
  const files = readdirSync(dir)
    .filter(f => f.endsWith('.sql'))
    .sort()  // ensures 001_ runs before 002_

  if (files.length === 0) {
    console.log(`No SQL files found in ${folder}`)
    return
  }

  files.forEach(file => runSqlFile(join(dir, file)))
}

switch (command) {
  case 'migrate':
    console.log('Running migrations...')
    runFolder('db/migrations')
    console.log('Migrations complete.')
    break

  case 'seed':
    console.log('Running seeds...')
    runFolder('db/seeds')
    console.log('Seeds complete.')
    break

  case 'reset':
    console.log('Resetting database...')
    runFolder('db/migrations')
    runFolder('db/seeds')
    console.log('Reset complete.')
    break

  default:
    console.error('Usage: npm run db:migrate | db:seed | db:reset')
    process.exit(1)
}