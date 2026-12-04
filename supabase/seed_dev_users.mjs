// Creates one test user per role on a LOCAL Supabase stack.
// Needs SUPABASE_SERVICE_ROLE_KEY (from `npx supabase status`) and DEV_PASSWORD.
import { createClient } from '@supabase/supabase-js';

const url = process.env.SUPABASE_URL ?? 'http://127.0.0.1:54321';
const { SUPABASE_SERVICE_ROLE_KEY: key, DEV_PASSWORD: password } = process.env;
if (!['127.0.0.1', 'localhost'].includes(new URL(url).hostname)) throw new Error('Local stacks only.');
if (!key || !password) throw new Error('Set SUPABASE_SERVICE_ROLE_KEY and DEV_PASSWORD.');

const db = createClient(url, key, { auth: { persistSession: false } });
const check = ({ data, error }) => { if (error) throw error; return data; };
const gym = check(await db.from('gyms').select('id').limit(1).single());

for (const role of ['member', 'gym_staff', 'gym_manager', 'company_admin', 'platform_admin']) {
  const email = `${role.replace('_', '.')}@example.test`;
  const { user } = check(await db.auth.admin.createUser({ email, password, email_confirm: true }));
  if (role === 'gym_staff' || role === 'gym_manager') {
    // The database sets the profile role from the assignment.
    check(await db.from('gym_staff').insert({ gym_id: gym.id, user_id: user.id, role: role.slice(4) }));
  } else if (role !== 'member') {
    check(await db.from('profiles').update({ role }).eq('user_id', user.id));
  }
  console.log(`created ${email}`);
}
