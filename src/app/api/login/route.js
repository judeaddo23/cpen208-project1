import { NextResponse } from 'next/server';
import bcrypt from 'bcryptjs';
import pool from '@/lib/db';

export async function POST(request) {
  try {
    const { email, password } = await request.json();

    if (!email || !password) {
      return NextResponse.json(
        { error: 'Email and password are required.' },
        { status: 400 }
      );
    }

    const result = await pool.query(
      `SELECT user_id, full_name, email, password_hash
       FROM academic.users
       WHERE email = $1`,
      [email]
    );

    const user = result.rows[0];

    // Same error message for "no such user" and "wrong password" —
    // this is a deliberate security practice, so an attacker can't
    // tell which part was wrong.
    if (!user) {
      return NextResponse.json(
        { error: 'Invalid email or password.' },
        { status: 401 }
      );
    }

    const passwordMatches = await bcrypt.compare(password, user.password_hash);

    if (!passwordMatches) {
      return NextResponse.json(
        { error: 'Invalid email or password.' },
        { status: 401 }
      );
    }

    // Login succeeded — set a simple session cookie containing the user_id.
    // This is a simplified session approach: fine for a course project,
    // not how you'd do it in a real production app (no expiry, no signing).
    const response = NextResponse.json({
      user: { user_id: user.user_id, full_name: user.full_name, email: user.email },
    });

    response.cookies.set('session_user_id', String(user.user_id), {
      httpOnly: true,
      path: '/',
      maxAge: 60 * 60 * 24, // 1 day
    });

    return response;
  } catch (err) {
    console.error(err);
    return NextResponse.json(
      { error: 'Something went wrong. Please try again.' },
      { status: 500 }
    );
  }
}