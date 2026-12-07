import { pool } from "../config/database";

import type { User } from "../types/user.types"


export const UserRepository = {

    findByEmail: async (email: string): Promise<User | null> => {
    const { rows } = await pool.query(
      `SELECT id, email, password_hash, created_at
         FROM users
        WHERE email = $1
        LIMIT 1`,
      [email]
    )
    if (!rows[0]) return null
    return mapRow(rows[0])
  },
    createUser: async (data: {email: string, passwordHash: string }): Promise<User> => {

        const { rows } = await pool.query(
            `INSERT INTO users(email,password_hash) VALUES ($1,$2) RETURNING id, email, password_hash, created_at`,
            [data.email, data.passwordHash]
        );
        return mapRow(rows[0]);
    }
}

// Map snake_case DB cols → camelCase TS interface
function mapRow(row: any): User {
    return {
        id: row.id,
        email: row.email,
        passwordHash: row.password_hash,
        createdAt: row.created_at,
    }
}