'use client';

import { useEffect, useState, type FormEvent } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { createClient } from '@/lib/supabase/client';
import styles from './auth-forms.module.css';

function safeNextPath(value: string | null): string {
  if (!value || !value.startsWith('/') || value.startsWith('//') || value.includes('\\')) {
    return '/alumno';
  }
  return value;
}

function getFriendlyAuthError(message: string): string {
  const normalized = message.toLowerCase();
  if (normalized.includes('invalid login credentials')) return 'El correo o la contraseña no son correctos.';
  if (normalized.includes('email not confirmed')) return 'Primero debes confirmar tu correo electrónico.';
  if (normalized.includes('password should be at least')) return 'La contraseña no cumple los requisitos mínimos.';
  if (normalized.includes('user already registered')) return 'No se ha podido crear la cuenta. Prueba a iniciar sesión o recuperar tu contraseña.';
  return 'No se ha podido completar la operación. Comprueba los datos e inténtalo de nuevo.';
}

export function RegisterForm() {
  const router = useRouter();
  const [displayName, setDisplayName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [confirmation, setConfirmation] = useState('');
  const [accepted, setAccepted] = useState(false);
  const [pending, setPending] = useState(false);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError('');
    setNotice('');
    if (password.length < 10) {
      setError('Utiliza una contraseña de al menos 10 caracteres.');
      return;
    }
    if (password !== confirmation) {
      setError('Las contraseñas no coinciden.');
      return;
    }
    if (!accepted) {
      setError('Debes confirmar que has leído la información provisional de privacidad.');
      return;
    }

    setPending(true);
    try {
      const supabase = createClient();
      const redirectTo = `${window.location.origin}/auth/callback?next=/alumno`;
      const { data, error: authError } = await supabase.auth.signUp({
        email: email.trim().toLowerCase(),
        password,
        options: {
          data: { display_name: displayName.trim() || null },
          emailRedirectTo: redirectTo,
        },
      });

      if (authError) {
        setError(getFriendlyAuthError(authError.message));
        return;
      }

      if (data.session) {
        router.replace('/alumno');
        router.refresh();
        return;
      }

      setNotice('Hemos iniciado el registro. Revisa tu correo y confirma la dirección para activar la cuenta. Después podrás iniciar sesión.');
      setPassword('');
      setConfirmation('');
    } catch {
      setError('No se ha podido conectar con el servicio de cuentas. Inténtalo de nuevo.');
    } finally {
      setPending(false);
    }
  }

  return (
    <form className={styles.form} onSubmit={handleSubmit}>
      <label className={styles.field}>
        <span className={styles.label}>Nombre para mostrar <span className={styles.hint}>(opcional)</span></span>
        <input className={styles.input} autoComplete="name" maxLength={80} value={displayName} onChange={(event) => setDisplayName(event.target.value)} placeholder="Tu nombre" />
      </label>
      <label className={styles.field}>
        <span className={styles.label}>Correo electrónico</span>
        <input className={styles.input} type="email" autoComplete="email" required maxLength={254} value={email} onChange={(event) => setEmail(event.target.value)} placeholder="tu@correo.com" />
      </label>
      <label className={styles.field}>
        <span className={styles.label}>Contraseña</span>
        <input className={styles.input} type="password" autoComplete="new-password" required minLength={10} value={password} onChange={(event) => setPassword(event.target.value)} placeholder="Mínimo 10 caracteres" />
      </label>
      <label className={styles.field}>
        <span className={styles.label}>Repite la contraseña</span>
        <input className={styles.input} type="password" autoComplete="new-password" required minLength={10} value={confirmation} onChange={(event) => setConfirmation(event.target.value)} placeholder="Vuelve a escribirla" />
      </label>
      <label className={styles.checkboxRow}>
        <input type="checkbox" checked={accepted} onChange={(event) => setAccepted(event.target.checked)} />
        <span>He leído la <Link href="/privacidad">información provisional de privacidad</Link>. Esta versión es solo para pruebas técnicas y no debe abrirse al público.</span>
      </label>
      {error ? <p className={`${styles.message} ${styles.error}`} role="alert">{error}</p> : null}
      {notice ? <p className={`${styles.message} ${styles.success}`} role="status">{notice}</p> : null}
      <button className={styles.button} type="submit" disabled={pending}>{pending ? 'Creando cuenta…' : 'Crear cuenta'} <span>→</span></button>
      <div className={styles.links}><span>¿Ya tienes cuenta?</span><Link href="/iniciar-sesion">Iniciar sesión</Link></div>
    </form>
  );
}

export function LoginForm() {
  const router = useRouter();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [pending, setPending] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    const authError = new URLSearchParams(window.location.search).get('auth');
    if (authError === 'callback-error') {
      setError('El enlace de verificación o recuperación no es válido o ha caducado. Solicita uno nuevo.');
    }
  }, []);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setPending(true);
    setError('');
    try {
      const supabase = createClient();
      const { error: authError } = await supabase.auth.signInWithPassword({
        email: email.trim().toLowerCase(),
        password,
      });
      if (authError) {
        setError(getFriendlyAuthError(authError.message));
        return;
      }
      const next = safeNextPath(new URLSearchParams(window.location.search).get('next'));
      router.replace(next);
      router.refresh();
    } catch {
      setError('No se ha podido conectar con el servicio de acceso. Inténtalo de nuevo.');
    } finally {
      setPending(false);
    }
  }

  return (
    <form className={styles.form} onSubmit={handleSubmit}>
      <label className={styles.field}>
        <span className={styles.label}>Correo electrónico</span>
        <input className={styles.input} type="email" autoComplete="email" required maxLength={254} value={email} onChange={(event) => setEmail(event.target.value)} placeholder="tu@correo.com" />
      </label>
      <label className={styles.field}>
        <span className={styles.label}>Contraseña</span>
        <input className={styles.input} type="password" autoComplete="current-password" required value={password} onChange={(event) => setPassword(event.target.value)} placeholder="Tu contraseña" />
      </label>
      {error ? <p className={`${styles.message} ${styles.error}`} role="alert">{error}</p> : null}
      <button className={styles.button} type="submit" disabled={pending}>{pending ? 'Comprobando…' : 'Iniciar sesión'} <span>→</span></button>
      <div className={styles.links}><Link href="/recuperar-contrasena">¿Has olvidado tu contraseña?</Link><Link href="/registro">Crear cuenta</Link></div>
    </form>
  );
}

export function RecoveryForm() {
  const [email, setEmail] = useState('');
  const [pending, setPending] = useState(false);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setPending(true);
    setError('');
    setNotice('');
    try {
      const supabase = createClient();
      const redirectTo = `${window.location.origin}/auth/callback?next=/cuenta/actualizar-contrasena`;
      const { error: authError } = await supabase.auth.resetPasswordForEmail(email.trim().toLowerCase(), { redirectTo });
      if (authError) {
        setError('No se ha podido solicitar el enlace. Inténtalo de nuevo más tarde.');
        return;
      }
      setNotice('Si existe una cuenta asociada a ese correo, recibirás un enlace para cambiar la contraseña. Revisa también la carpeta de spam.');
    } catch {
      setError('No se ha podido conectar con el servicio de recuperación.');
    } finally {
      setPending(false);
    }
  }

  return (
    <form className={styles.form} onSubmit={handleSubmit}>
      <label className={styles.field}>
        <span className={styles.label}>Correo electrónico</span>
        <input className={styles.input} type="email" autoComplete="email" required maxLength={254} value={email} onChange={(event) => setEmail(event.target.value)} placeholder="tu@correo.com" />
      </label>
      {error ? <p className={`${styles.message} ${styles.error}`} role="alert">{error}</p> : null}
      {notice ? <p className={`${styles.message} ${styles.success}`} role="status">{notice}</p> : null}
      <button className={styles.button} type="submit" disabled={pending}>{pending ? 'Enviando…' : 'Enviar enlace'} <span>→</span></button>
      <div className={styles.links}><Link href="/iniciar-sesion">Volver al inicio de sesión</Link></div>
    </form>
  );
}

export function UpdatePasswordForm() {
  const router = useRouter();
  const [password, setPassword] = useState('');
  const [confirmation, setConfirmation] = useState('');
  const [pending, setPending] = useState(false);
  const [error, setError] = useState('');

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError('');
    if (password.length < 10) {
      setError('Utiliza una contraseña de al menos 10 caracteres.');
      return;
    }
    if (password !== confirmation) {
      setError('Las contraseñas no coinciden.');
      return;
    }
    setPending(true);
    try {
      const supabase = createClient();
      const { error: authError } = await supabase.auth.updateUser({ password });
      if (authError) {
        setError('El enlace puede haber caducado. Solicita uno nuevo e inténtalo otra vez.');
        return;
      }
      router.replace('/alumno');
      router.refresh();
    } catch {
      setError('No se ha podido actualizar la contraseña. Solicita un nuevo enlace.');
    } finally {
      setPending(false);
    }
  }

  return (
    <form className={styles.form} onSubmit={handleSubmit}>
      <label className={styles.field}>
        <span className={styles.label}>Nueva contraseña</span>
        <input className={styles.input} type="password" autoComplete="new-password" required minLength={10} value={password} onChange={(event) => setPassword(event.target.value)} placeholder="Mínimo 10 caracteres" />
      </label>
      <label className={styles.field}>
        <span className={styles.label}>Repite la contraseña</span>
        <input className={styles.input} type="password" autoComplete="new-password" required minLength={10} value={confirmation} onChange={(event) => setConfirmation(event.target.value)} placeholder="Vuelve a escribirla" />
      </label>
      {error ? <p className={`${styles.message} ${styles.error}`} role="alert">{error}</p> : null}
      <button className={styles.button} type="submit" disabled={pending}>{pending ? 'Actualizando…' : 'Guardar contraseña'} <span>→</span></button>
    </form>
  );
}

export function SignOutButton() {
  const router = useRouter();
  const [pending, setPending] = useState(false);

  async function handleSignOut() {
    setPending(true);
    try {
      const supabase = createClient();
      await supabase.auth.signOut();
      router.replace('/iniciar-sesion');
      router.refresh();
    } finally {
      setPending(false);
    }
  }

  return <button className={styles.signOutButton} type="button" onClick={handleSignOut} disabled={pending}>{pending ? 'Cerrando…' : 'Cerrar sesión'}</button>;
}
