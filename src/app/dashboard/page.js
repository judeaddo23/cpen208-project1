import { cookies } from 'next/headers';
import { redirect } from 'next/navigation';
import pool from '@/lib/db';

export default async function DashboardPage() {
  // Check for the session cookie set during login
  const cookieStore = cookies();
  const userId = cookieStore.get('session_user_id')?.value;

  if (!userId) {
    redirect('/login');
  }

  // Look up the logged-in user
  const userResult = await pool.query(
    `SELECT full_name, email FROM academic.users WHERE user_id = $1`,
    [userId]
  );
  const currentUser = userResult.rows[0];

  // Call the outstanding-fees function you built in Project 1
  const feesResult = await pool.query(`SELECT academic.get_outstanding_fees()`);
  const students = feesResult.rows[0].get_outstanding_fees || [];

  return (
    <main className="min-h-screen bg-gray-100 p-8">
      <div className="mx-auto max-w-5xl">
        <div className="mb-6 flex items-center justify-between">
          <div>
            <h1 className="text-2xl font-bold text-gray-800">Dashboard</h1>
            <p className="text-gray-600">Welcome, {currentUser?.full_name}</p>
          </div>
          <form action="/api/logout" method="POST">
            <button
              type="submit"
              className="rounded bg-gray-700 px-4 py-2 text-sm font-semibold text-white hover:bg-gray-800"
            >
              Log out
            </button>
          </form>
        </div>

        <div className="overflow-hidden rounded-lg bg-white shadow-md">
          <table className="w-full text-left text-sm">
            <thead className="bg-gray-800 text-white">
              <tr>
                <th className="p-3">Index Number</th>
                <th className="p-3">Name</th>
                <th className="p-3">Program</th>
                <th className="p-3">Level</th>
                <th className="p-3 text-right">Amount Due</th>
                <th className="p-3 text-right">Amount Paid</th>
                <th className="p-3 text-right">Outstanding</th>
              </tr>
            </thead>
            <tbody>
              {students.map((s) => (
                <tr key={s.student_id} className="border-b border-gray-100">
                  <td className="p-3">{s.index_number}</td>
                  <td className="p-3">{s.full_name}</td>
                  <td className="p-3">{s.program}</td>
                  <td className="p-3">{s.level}</td>
                  <td className="p-3 text-right">GHS {Number(s.amount_due).toFixed(2)}</td>
                  <td className="p-3 text-right">GHS {Number(s.amount_paid).toFixed(2)}</td>
                  <td
                    className={`p-3 text-right font-semibold ${
                      Number(s.outstanding_balance) > 0 ? 'text-red-600' : 'text-green-600'
                    }`}
                  >
                    GHS {Number(s.outstanding_balance).toFixed(2)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>
    </main>
  );
}