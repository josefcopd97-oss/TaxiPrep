import Link from 'next/link';
import type { ReactNode } from 'react';
import styles from './auth-shell.module.css';

type AuthShellProps = {
  eyebrow: string;
  title: string;
  description: string;
  children: ReactNode;
  footer?: ReactNode;
};

export function AuthShell({ eyebrow, title, description, children, footer }: AuthShellProps) {
  return (
    <main className={styles.page}>
      <div className={styles.topbar}>
        <Link className={styles.brand} href="/" aria-label="TaxiPrep, volver al inicio">
          <span className={styles.mark}>T</span>
          <span>TAXIPREP</span>
          <span className={styles.provisional}>PROVISIONAL</span>
        </Link>
        <Link className={styles.backLink} href="/">Volver a la web ↗</Link>
      </div>

      <section className={styles.card}>
        <div className={styles.eyebrow}><span />{eyebrow}</div>
        <h1>{title}</h1>
        <p className={styles.description}>{description}</p>
        {children}
        {footer ? <div className={styles.footer}>{footer}</div> : null}
      </section>

      <p className={styles.legal}>Piloto Málaga · Tus datos de cuenta se utilizan para gestionar tu acceso y formación.</p>
    </main>
  );
}
