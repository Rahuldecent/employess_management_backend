import request from 'supertest';

jest.mock('../src/middlewares/rateLimiter', () => {
    const pass = (_req: any, _res: any, next: any) => next();
    return { rateLimiter: { api: pass, auth: pass, heavy: pass, custom: () => pass } };
});

import { app } from '../app';
import { pool } from '../src/config/database';

afterAll(async () => {
    await pool.end(); // closes the DB pool so Jest can exit
});

describe('GET /health', () => {
    it('returns 200 with status ok and a numeric uptime', async () => {
        const res = await request(app).get('/health');
        expect(res.status).toBe(200);
        expect(res.body.status).toBe('ok');
        expect(typeof res.body.uptime).toBe('number');
    });

    it('returns JSON', async () => {
        const res = await request(app).get('/health');
        expect(res.headers['content-type']).toMatch(/json/);
    });
});


describe("GET /" , () => {
    it('return 200  with success true and message "API Working"', async () => {
        const res = await request(app).get('/');
        expect(res.status).toBe(200);
        expect(res.body.success).toBe(true);
        expect(res.body.message).toBe("API Working");
    });
});