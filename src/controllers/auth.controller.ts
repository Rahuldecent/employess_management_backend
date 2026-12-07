
import { Request, Response, NextFunction } from "express";
import type { RegisterInput } from "../types/user.types";
import { AuthService } from "../services/auth.service";
import { AppResponse } from "../utils/AppResponse";


export const register = async (req: Request<{}, {}, RegisterInput>, res: Response, next: NextFunction) => {

    try {
        const result = await AuthService.register(req.body);
        return AppResponse.created(res, result, 'Registration successful')
    } catch (error) {
        console.log(error,"error")
        next(error)
    }
}