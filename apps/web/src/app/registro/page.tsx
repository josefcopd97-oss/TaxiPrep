import Link from 'next/link';
import { AuthShell } from '@/components/auth/auth-shell';
import { RegisterForm } from '@/components/auth/auth-forms';

export default function RegisterPage() {
  return (
    <AuthShell
      eyebrow="CREA TU CUENTA"
      title="Empieza tu preparación."
      description="Crea tu espacio personal de TaxiPrep. En esta fase piloto, la cuenta sirve para probar el acceso y el expediente de alumno."
      footer={<>Al crear una cuenta, recibirás un correo para verificar tu dirección si la confirmación está activada en Supabase. <Link href="/privacidad">Información provisional de privacidad</Link>.</>}
    >
      <RegisterForm />
    </AuthShell>
  );
}
