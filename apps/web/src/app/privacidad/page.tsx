import Link from 'next/link';
import styles from './privacy.module.css';

export default function PrivacyNoticePage() {
  return (
    <main className={styles.page}>
      <header className={styles.header}>
        <Link className={styles.brand} href="/"><span className={styles.mark}>T</span>TAXIPREP</Link>
        <Link className={styles.back} href="/registro">Volver al registro</Link>
      </header>
      <article className={styles.content}>
        <p className={styles.eyebrow}>DOCUMENTACIÓN PROVISIONAL · PILOTO INTERNO</p>
        <h1>Información provisional de privacidad</h1>
        <p className={styles.warning}>Este texto es informativo y no constituye una política de privacidad definitiva. TAXIPREP no debe abrir el registro al público hasta identificar al responsable del tratamiento, completar la información legal, revisar las bases jurídicas y los plazos de conservación y aprobar la documentación correspondiente.</p>

        <h2>Datos utilizados en esta fase de pruebas</h2>
        <p>El registro de prueba utiliza una dirección de correo electrónico y, opcionalmente, un nombre para mostrar. Supabase Auth gestiona las credenciales de acceso; TaxiPrep no almacena contraseñas en la tabla de perfiles.</p>

        <h2>Para qué se utilizan</h2>
        <ul>
          <li>Crear y mantener una cuenta de prueba.</li>
          <li>Verificar el correo electrónico y permitir el inicio de sesión.</li>
          <li>Mostrar el perfil básico del alumno.</li>
        </ul>

        <h2>Proveedores y almacenamiento</h2>
        <p>La infraestructura de autenticación y base de datos de esta versión piloto utiliza Supabase. La ubicación, configuración contractual, transferencias internacionales, subencargados y periodos de conservación deberán documentarse y revisarse antes de un lanzamiento real.</p>

        <h2>Información legal pendiente</h2>
        <p>La identidad y datos de contacto del responsable del tratamiento, los derechos y canales para ejercerlos, las bases jurídicas concretas, los plazos de conservación y la información completa exigida por la normativa aplicable están pendientes de revisión. No introduzcas datos personales de terceros ni información sensible en esta versión.</p>

        <p className={styles.footer}>Versión provisional para pruebas técnicas. No utilizar como documentación legal de producción.</p>
      </article>
    </main>
  );
}
