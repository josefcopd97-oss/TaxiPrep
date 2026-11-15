const modules = [
  { number: "01", title: "Callejero e itinerarios", detail: "Ubicaciones, equipamientos y rutas de Málaga." },
  { number: "02", title: "Normativa del taxi", detail: "Ordenanza municipal y Reglamento de Andalucía." },
  { number: "03", title: "Tarifas", detail: "Tarifas urbanas e interurbanas, con fecha de vigencia." },
  { number: "04", title: "Accesibilidad", detail: "Atención y servicio a personas con discapacidad." },
];

export default function Home() {
  return (
    <main className="shell">
      <nav className="nav">
        <a className="brand" href="#inicio"><span className="brand-mark">T</span> TAXIPREP<span className="provisional">PROVISIONAL</span></a>
        <div className="nav-links"><a href="#metodo">Método</a><a href="#temario">Temario</a><a href="#demo">Simulador</a><a href="/iniciar-sesion">Acceso alumnos</a></div>
        <a className="nav-cta" href="/registro">Crear cuenta <span>↗</span></a>
      </nav>

      <section className="hero" id="inicio">
        <div className="hero-copy">
          <div className="eyebrow"><span className="pulse"/> PILOTO MÁLAGA · PREPARACIÓN MUNICIPAL</div>
          <h1>Prepárate con un método.<br/><em>No a base de improvisar.</em></h1>
          <p className="lead">Formación estructurada, práctica por materias y simulacros para preparar el certificado municipal de conductor de taxi en Málaga.</p>
          <div className="hero-actions"><a href="/simulador" className="primary">Probar simulador <span>→</span></a><a className="secondary" href="#temario">Explorar el temario</a></div>
          <p className="fine">El resultado del examen depende también del alumno y de las condiciones de la convocatoria. No ofrecemos aprobados garantizados.</p>
        </div>
        <div className="hero-card">
          <div className="card-top"><span>VISTA DEL ALUMNO</span><span className="live-dot">● EN DESARROLLO</span></div>
          <div className="student-heading"><div><small>BUENAS, FUTURO TAXISTA</small><h2>Tu preparación</h2></div><div className="avatar">TP</div></div>
          <div className="progress-box"><div className="progress-label"><span>Progreso del curso</span><strong>—</strong></div><div className="progress-track"><i/></div><small>El progreso aparecerá al completar el diagnóstico.</small></div>
          <div className="mini-grid"><div><span>Materias</span><b>04</b></div><div><span>Simulacros</span><b>—</b></div><div><span>Dominio</span><b>—</b></div></div>
          <div className="next-step"><span className="step-icon">↗</span><div><b>Siguiente paso</b><small>Realizar diagnóstico inicial</small></div><span className="arrow">→</span></div>
          <div className="card-foot">DATOS DE DEMOSTRACIÓN · SIN CUENTA REAL</div>
        </div>
      </section>

      <section className="trust-strip"><span>UN SOLO PLAN DE APRENDIZAJE</span><span>CONTENIDO CON FUENTES</span><span>PROGRESO MEDIBLE</span><span>WEB + MÓVIL</span></section>

      <section className="section" id="temario">
        <div className="section-heading"><div><div className="eyebrow">EL CONTENIDO OFICIAL</div><h2>Cuatro bloques.<br/><em>Una preparación completa.</em></h2></div><p>La convocatoria municipal de Málaga 2026 recoge estas cuatro materias. Cada bloque se convertirá en lecciones, ejercicios y evaluaciones.</p></div>
        <div className="module-grid">{modules.map((module) => <article className="module" key={module.number}><span>{module.number}</span><h3>{module.title}</h3><p>{module.detail}</p><div className="module-line"/></article>)}</div>
      </section>

      <section className="method" id="metodo"><div><div className="eyebrow">MÉTODO INTENSIVO</div><h2>Siete días para<br/><em>ordenar el estudio.</em></h2><p>El plan se adapta al punto de partida. Si necesitas más tiempo, el sistema amplía el itinerario en lugar de fingir que ya estás preparado.</p></div><div className="method-list"><div><b>01</b><span>Diagnóstico de nivel</span><small>Detectamos lagunas desde el principio.</small></div><div><b>02</b><span>Lecciones y práctica</span><small>Estudias cada materia y compruebas lo aprendido.</small></div><div><b>03</b><span>Simulacros</span><small>Practicas con condiciones configurables.</small></div><div><b>04</b><span>Informe de preparación</span><small>Ves fortalezas y materias pendientes.</small></div></div></section>

      <section className="demo" id="demo"><div><div className="eyebrow">YA DISPONIBLE · DEMOSTRACIÓN</div><h2>Un simulador que<br/><em>te enseña por qué.</em></h2><p>Prueba el modo aprendizaje con corrección inmediata o el modo simulacro sin pistas hasta finalizar. El banco actual contiene preguntas sintéticas, no oficiales.</p><a href="/simulador" className="primary">Abrir simulador <span>→</span></a></div><div className="demo-panel"><div className="demo-panel-head"><span>VISTA PREVIA DEL MOTOR</span><span>DATOS DEMO</span></div><h3>¿Qué debe tener una pregunta publicada en TaxiPrep?</h3><div className="option">A <span>Una fuente identificable y una respuesta revisada</span></div><div className="option muted">B <span>Solo una respuesta generada por IA</span></div><div className="option muted">C <span>Una explicación sin referencia</span></div><div className="demo-note">EJEMPLO DE INTERFAZ · NO FORMA PARTE DEL TEMARIO OFICIAL</div></div></section>

      <footer><a className="brand" href="#inicio"><span className="brand-mark">T</span> TAXIPREP</a><span>Proyecto piloto en Málaga · Nombre provisional</span><span>© {new Date().getFullYear()} · En desarrollo</span></footer>
    </main>
  );
}
