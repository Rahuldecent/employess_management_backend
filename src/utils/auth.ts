import bcrypt from 'bcrypt'
import jwt    from 'jsonwebtoken'
import { env } from '../config/env'

const SALT_ROUNDS = 12  // ~300ms on modern hardware — good balance

export const hashPassword = (password: string): Promise<string> =>
  bcrypt.hash(password, SALT_ROUNDS)

export const comparePassword = (password: string, hash: string): Promise<boolean> =>
  bcrypt.compare(password, hash)

export const signJwt = (payload: object): string =>
  jwt.sign(payload, env.JWT_SECRET, { expiresIn: '7d' })

export const verifyJwt = (token: string) =>
  jwt.verify(token, env.JWT_SECRET)