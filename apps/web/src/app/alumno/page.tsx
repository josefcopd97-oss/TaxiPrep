import Link from 'next/link';
import { redirect } from 'next/navigation';
import { SignOutButton } from '@/components/auth/auth-forms';
import { createClient } from '@/lib/supabase/server';
import styles from './student.module.css';

export const dynamic = 'force-dynamic';

export default async function StudentDashboardPage() {
  const supabase = await createClient();
  const { data: { user }, error: userError } = await supabase.auth.getUser();

  if (userError || !user) {
    redirect('/iniciar-sesion?next=/alumno');
  }

  const { data: profile, error: profileError } = await supabase
    .from('profiles')
    .select('display_name, created_at')
    .eq('id', user.id)
    .maybeSingle();

  const displayName = profile?.display_name?.trim() || user.email?.split('@')[0] || 'Alumno';
  const memberSince = profile?.created_at
    ? new Intl.DateTimeFormat('es-ES', { dateStyle: 'long' }).format(new Date(profile.created_at))
    : null;

  return (
    <main className={styles.page}>
      <header className={styles.header}>
        <Link className={styles.brand} href="/">
          <span className={styles.mark}>T</span>
          TAXIPREP
          <span className={styles.provisional}>PILOTO</span>
        </Link>
        <div className={styles.headerActions}>
          <Link href="/simulador" className={styles.textLink}>Probar simulador</Link>
          <SignOutButton />
        </div>
      </header>

      <section className={styles.welcome}>
        <div className={styles.eyebrow}><span /> ESPACIO PERSONAL · MÁLAGA</div>
        <h1>Hola, {displayName}.</h1>
        <p>Este es tu espacio de alumno. Aquí reuniremos tu plan de formación, los simulacros y tu evolución por materias.</p>
      </section>

      {profileError ? (
        <p className={styles.notice} role="status">La sesión está activa, pero todavía no hemos podido recuperar todos los datos del perfil. Puedes seguir usando tu cuenta.</p>
      ) : null}

      <section className={styles.grid} aria-label="Resumen de la cuenta">
        <article className={styles.card}>
          <span className={styles.cardLabel}>CUENTA</span>
          <h2>Activa</h2>
          <p>{user.email}</p>
          {memberSince ? <small>Alta: {memberSince}</small> : <small>Perfil creado automáticamente al registrarte.</small>}
        </article>
        <article className={styles.card}>
          <span className={styles.cardLabel}>FORMACIÓN</span>
          <h2>Próximamente</h2>
          <p>El plan de siete días y las lecciones aparecerán cuando publiquemos el contenido revisado de Málaga.</p>
        </article>
        <article className={styles.card}>
          <span className={styles.cardLabel}>SIMULACROS</span>
          <h2>Historial pendiente</h2>
          <p>El simulador funciona, pero todavía no guardamos los intentos en el expediente personal.</p>
          <Link href="/simulador" className={styles.cardLink}>Practicar con el banco demo →</Link>
        </article>
      </section>

      <footer className={styles.footer}>
        <span>TaxiPrep · Piloto de desarrollo</span>
        <Link href="/">Volver a la web</Link>
      </footer>
    </main>
  );
}
