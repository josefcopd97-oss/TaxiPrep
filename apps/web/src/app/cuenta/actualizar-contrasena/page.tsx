import { redirect } from 'next/navigation';
import { AuthShell } from '@/components/auth/auth-shell';
import { UpdatePasswordForm } from '@/components/auth/auth-forms';
import { createClient } from '@/lib/supabase/server';

export const dynamic = 'force-dynamic';

export default async function UpdatePasswordPage() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();

  if (!user) {
    redirect('/recuperar-contrasena');
  }

  return (
    <AuthShell
      eyebrow="SEGURIDAD DE LA CUENTA"
      title="Elige una contraseña nueva."
      description="Usa al menos 10 caracteres. Después de actualizarla volverás a tu espacio de alumno."
    >
      <UpdatePasswordForm />
    </AuthShell>
  );
}
