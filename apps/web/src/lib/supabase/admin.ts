import { createClient as createSupabaseClient } from "@supabase/supabase-js";

/**
 * Privileged Supabase client for server-only Route Handlers.
 * Never import this module into a Client Component and never expose its key
 * through a NEXT_PUBLIC_ environment variable.
 */
export function createAdminClient() {
  const url = process.env.SUPABASE_URL ?? process.env.NEXT_PUBLIC_SUPABASE_URL;
  const secretKey = process.env.SUPABASE_SECRET_KEY;

  if (!url) {
    throw new Error("Falta SUPABASE_URL (o NEXT_PUBLIC_SUPABASE_URL) en el entorno del servidor.");
  }

  if (!secretKey) {
    throw new Error(
      "Falta SUPABASE_SECRET_KEY. Configura una secret key de Supabase solo en el servidor y reinicia Next.js.",
    );
  }

  return createSupabaseClient(url, secretKey, {
    auth: {
      autoRefreshToken: false,
      persistSession: false,
      detectSessionInUrl: false,
    },
  });
}
