

export interface User {
    id: string
    email: string
    passwordHash: string
    createdAt: Date
}

export interface RegisterInput {
    email: string
    password: string
}

export interface AuthResponse {
    token: string
    user: Omit<User, 'passwordHash'>
}