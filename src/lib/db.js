import { Pool } from 'pg';

// A "pool" reuses database connections instead of opening a
// new one for every request — this is the standard way to
// connect a Node.js app to Postgres.
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
});

export default pool;