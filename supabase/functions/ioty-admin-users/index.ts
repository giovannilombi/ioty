// IOTY admin: list and create users. Only callers listed in private.admins may use it.
import { createClient } from 'npm:@supabase/supabase-js@2.120.0';

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS'
};
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { ...CORS, 'Content-Type': 'application/json' } });

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: CORS });
  if (req.method !== 'POST') return json({ error: 'Metodo non consentito' }, 405);
  try {
    const url = Deno.env.get('SUPABASE_URL')!;
    const service = createClient(url, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
    const token = (req.headers.get('Authorization') || '').replace(/^Bearer\s+/i, '');
    const { data: who, error: whoErr } = await service.auth.getUser(token);
    if (whoErr || !who?.user?.email) return json({ error: 'Accesso richiesto' }, 401);
    const { data: isAdmin } = await service.rpc('ioty_is_admin', { p_email: who.user.email });
    if (!isAdmin) return json({ error: 'Non autorizzato' }, 403);

    const body = await req.json().catch(() => ({}));
    if (body.action === 'list') {
      const { data, error } = await service.auth.admin.listUsers({ page: 1, perPage: 200 });
      if (error) return json({ error: error.message }, 500);
      return json({ users: data.users.map((u) => ({ id: u.id, email: u.email, created_at: u.created_at, last_sign_in_at: u.last_sign_in_at, must_change_password: !!u.user_metadata?.must_change_password })) });
    }
    if (body.action === 'create') {
      const email = String(body.email || '').trim().toLowerCase();
      const password = String(body.password || '');
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return json({ error: 'Email non valida' }, 400);
      if (password.length < 8) return json({ error: 'La password provvisoria deve avere almeno 8 caratteri' }, 400);
      const { error: allowErr } = await service.rpc('ioty_admin_allow_email', { p_email: email, p_caller: who.user.email });
      if (allowErr) return json({ error: allowErr.message }, 500);
      const { data, error } = await service.auth.admin.createUser({ email, password, email_confirm: true, user_metadata: { must_change_password: true } });
      if (error) return json({ error: error.message }, 400);
      return json({ user: { id: data.user.id, email: data.user.email } });
    }
    return json({ error: 'Azione sconosciuta' }, 400);
  } catch (e) {
    return json({ error: String((e as Error)?.message || e) }, 500);
  }
});
