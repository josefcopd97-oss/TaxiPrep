/**
 * Public Supabase configuration shared by browser and server clients.
 * A publishable key is intentionally public; database permissions are enforced by RLS.
 */
export function getSupabasePublicEnv() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const publishableKey = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;

  if (!url || !publishableKey) {
    throw new Error(
      'Falta la configuración de Supabase. Define NEXT_PUBLIC_SUPABASE_URL y NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY en apps/web/.env.local y reinicia Next.js.',
    );
  }

  return { url, publishableKey };
}
