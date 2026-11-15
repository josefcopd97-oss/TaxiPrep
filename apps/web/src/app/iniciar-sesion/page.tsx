import Link from 'next/link';
import { AuthShell } from '@/components/auth/auth-shell';
import { LoginForm } from '@/components/auth/auth-forms';

export default function LoginPage() {
  return (
    <AuthShell
      eyebrow="ACCESO DE ALUMNOS"
      title="Bienvenido de nuevo."
      description="Entra en tu espacio para continuar con tu preparación y consultar tu actividad."
      footer={<>¿Todavía no tienes cuenta? <Link href="/registro">Crear cuenta</Link></>}
    >
      <LoginForm />
    </AuthShell>
  );
}
