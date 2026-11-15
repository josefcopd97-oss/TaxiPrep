import Link from 'next/link';
import { AuthShell } from '@/components/auth/auth-shell';
import { RecoveryForm } from '@/components/auth/auth-forms';

export default function RecoverPasswordPage() {
  return (
    <AuthShell
      eyebrow="RECUPERAR ACCESO"
      title="Restablece tu contraseña."
      description="Indica el correo con el que te registraste. Si existe una cuenta asociada, enviaremos un enlace de recuperación."
      footer={<Link href="/iniciar-sesion">Volver al inicio de sesión</Link>}
    >
      <RecoveryForm />
    </AuthShell>
  );
}
