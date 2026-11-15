import { createBrowserClient } from '@supabase/ssr';
import { getSupabasePublicEnv } from './env';

/** Supabase client for Client Components. Uses only the publishable key. */
export function createClient() {
  const { url, publishableKey } = getSupabasePublicEnv();
  return createBrowserClient(url, publishableKey);
}
