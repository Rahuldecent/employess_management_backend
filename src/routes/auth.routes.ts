import { Router } from 'express'
import { register} from '../controllers/auth.controller'
import { validate, registerSchema } from '../middlewares/validate'

const router = Router()

router.post('/register', validate(registerSchema), register)
// router.post('/login',    login)

export default router