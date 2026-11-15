import { type NextRequest } from 'next/server';
import { updateSession } from '@/lib/supabase/proxy';

export async function proxy(request: NextRequest) {
  return updateSession(request);
}

// Keep public landing and demo routes out of the auth refresh cycle for now.
// Add future authenticated routes here as they are implemented.
export const config = {
  matcher: ['/alumno/:path*', '/cuenta/:path*', '/auth/:path*', '/api/private/:path*'],
};
