import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL || 'http://localhost:54321';
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY || 'your-anon-key';

// After the Mac sleeps, the local Docker VM clock can briefly disagree with the token's "issued at"
// time, and PostgREST rejects a freshly refreshed token with "JWT issued at future" (PGRST303).
// The token is valid, just early: wait a moment and retry, then fall back to the anon key so
// public data still loads (user-only rows come back empty until the clocks agree).
async function skewTolerantFetch(input: RequestInfo | URL, init?: RequestInit): Promise<Response> {
  const res = await fetch(input, init);
  if (res.status !== 401) return res;
  const body = await res.clone().text().catch(() => '');
  if (!/issued at future|PGRST303/i.test(body)) return res;

  for (const delay of [1000, 2000]) {
    await new Promise((r) => setTimeout(r, delay));
    const retry = await fetch(input, init);
    if (retry.status !== 401) return retry;
  }
  const headers = new Headers(init?.headers);
  headers.set('Authorization', `Bearer ${supabaseAnonKey}`);
  return fetch(input, { ...init, headers });
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey, {
  db: {
    schema: 'herbal'
  },
  global: { fetch: skewTolerantFetch },
});
