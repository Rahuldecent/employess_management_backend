import { AuthResponse, RegisterInput } from "../types/user.types";
import { UserRepository } from "../repositories/user.repository";
import { AppError } from "../utils/AppError"
import { hashPassword, signJwt } from "../utils/auth";


export const AuthService = {
    register: async (input: RegisterInput): Promise<AuthResponse> => {
        const existing = await UserRepository.findByEmail(input.email)
        if (existing) {
            throw new AppError('Email already registered', 409)
        }

        // hashed Plain Password
        const passwordHash = await hashPassword(input.password);


        const user = await UserRepository.createUser({
            email: input.email,
            passwordHash
        })
        const token = signJwt({ userId: user.id, email: user.email })

        return {
            token,
            user: { id: user.id, email: user.email, createdAt: user.createdAt },
        };
    }
}

