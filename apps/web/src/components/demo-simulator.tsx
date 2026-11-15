"use client";

import { useCallback, useEffect, useMemo, useRef, useState, type ChangeEvent } from "react";
import Link from "next/link";
import styles from "./demo-simulator.module.css";

type CategoryId = "callejero-itinerarios" | "normativa" | "tarifas" | "accesibilidad";
type Mode = "practice" | "exam";
type Status = "intro" | "running" | "finished";

type Option = { id: string; text: string };
type Question = {
  id: string;
  categoryId: CategoryId;
  categoryLabel: string;
  difficulty: "básica" | "intermedia" | "avanzada";
  demo: boolean;
  prompt: string;
  options: Option[];
  sourceLabel: string;
  notice: string;
};
type Category = { id: CategoryId; label: string };
type Feedback = {
  isCorrect: boolean;
  correctOption: Option;
  explanation: string;
  sourceLabel: string;
};
type ResultDetail = {
  questionId: string;
  categoryId: CategoryId;
  categoryLabel: string;
  prompt: string;
  selectedOption: Option | null;
  correctOption: Option | null;
  isAnswered: boolean;
  isCorrect: boolean | null;
  explanation: string | null;
  sourceLabel: string;
  notice: string;
  demo: boolean;
};
type Result = {
  demo: boolean;
  dataSource: "demo" | "database";
  questionCount: number;
  answeredCount: number;
  correctCount: number;
  incorrectCount: number;
  unansweredCount: number;
  accuracyPercent: number;
  completionPercent: number;
  scoringNotice: string;
  details: ResultDetail[];
};
type QuestionsResponse = {
  demo: boolean;
  dataSource: "demo" | "database";
  notice: string;
  examConfig: { durationSeconds: number; questionCount: number; isOfficial: false };
  categories: Category[];
  questions: Question[];
};

const DEMO_DURATION_SECONDS = 12 * 60;

function shuffle<T,>(items: T[]): T[] {
  const result = [...items];
  for (let index = result.length - 1; index > 0; index -= 1) {
    const swapIndex = Math.floor(Math.random() * (index + 1));
    [result[index], result[swapIndex]] = [result[swapIndex], result[index]];
  }
  return result;
}

function formatTime(totalSeconds: number): string {
  const minutes = Math.floor(totalSeconds / 60).toString().padStart(2, "0");
  const seconds = (totalSeconds % 60).toString().padStart(2, "0");
  return `${minutes}:${seconds}`;
}

export default function DemoSimulator() {
  const [catalogue, setCatalogue] = useState<QuestionsResponse | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [mode, setMode] = useState<Mode>("practice");
  const [categoryFilter, setCategoryFilter] = useState<"all" | CategoryId>("all");
  const [sessionQuestions, setSessionQuestions] = useState<Question[]>([]);
  const [status, setStatus] = useState<Status>("intro");
  const [currentIndex, setCurrentIndex] = useState(0);
  const [answers, setAnswers] = useState<Record<string, string>>({});
  const [selectedOptionId, setSelectedOptionId] = useState<string | null>(null);
  const [feedback, setFeedback] = useState<Feedback | null>(null);
  const [result, setResult] = useState<Result | null>(null);
  const [timeLeft, setTimeLeft] = useState(DEMO_DURATION_SECONDS);
  const [isAnswering, setIsAnswering] = useState(false);
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);
  const finishedRef = useRef(false);

  useEffect(() => {
    let cancelled = false;

    async function loadQuestions() {
      try {
        const response = await fetch("/api/demo/questions", { cache: "no-store" });
        if (!response.ok) throw new Error("No se ha podido cargar el banco de demostración.");
        const payload = (await response.json()) as QuestionsResponse;
        if (!cancelled) setCatalogue(payload);
      } catch (error) {
        if (!cancelled) {
          setLoadError(error instanceof Error ? error.message : "Error inesperado al cargar la demo.");
        }
      }
    }

    void loadQuestions();
    return () => {
      cancelled = true;
    };
  }, []);

  const filteredQuestions = useMemo(() => {
    if (!catalogue) return [];
    return categoryFilter === "all"
      ? catalogue.questions
      : catalogue.questions.filter((question) => question.categoryId === categoryFilter);
  }, [catalogue, categoryFilter]);

  const currentQuestion = sessionQuestions[currentIndex] ?? null;
  const sessionQuestionIds = useMemo(() => sessionQuestions.map((question) => question.id), [sessionQuestions]);
  const answeredInSession = sessionQuestions.filter((question) => Boolean(answers[question.id])).length;

  const finishSession = useCallback(async (finalAnswers: Record<string, string>) => {
    if (finishedRef.current || sessionQuestions.length === 0) return;
    finishedRef.current = true;
    setIsSubmitting(true);
    setActionError(null);

    try {
      const response = await fetch("/api/demo/submit", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ answers: finalAnswers, questionIds: sessionQuestionIds }),
      });
      const payload = (await response.json()) as Result | { error?: string };
      if (!response.ok || !("details" in payload)) {
        throw new Error("error" in payload && payload.error ? payload.error : "No se ha podido corregir el simulacro.");
      }
      setResult(payload);
      setStatus("finished");
      setFeedback(null);
    } catch (error) {
      finishedRef.current = false;
      setActionError(error instanceof Error ? error.message : "Error al corregir las respuestas.");
    } finally {
      setIsSubmitting(false);
    }
  }, [sessionQuestionIds, sessionQuestions.length]);

  useEffect(() => {
    if (status !== "running" || mode !== "exam") return;
    if (timeLeft <= 0) {
      void finishSession(answers);
      return;
    }

    const intervalId = window.setInterval(() => {
      setTimeLeft((current) => Math.max(0, current - 1));
    }, 1000);

    return () => window.clearInterval(intervalId);
  }, [answers, finishSession, mode, status, timeLeft]);

  function startSession() {
    if (filteredQuestions.length === 0) return;
    const questions = shuffle(filteredQuestions).map((question) => ({
      ...question,
      options: shuffle(question.options),
    }));

    finishedRef.current = false;
    setSessionQuestions(questions);
    setAnswers({});
    setCurrentIndex(0);
    setSelectedOptionId(null);
    setFeedback(null);
    setResult(null);
    setActionError(null);
    setIsAnswering(false);
    setTimeLeft(Math.min(catalogue?.examConfig.durationSeconds ?? DEMO_DURATION_SECONDS, questions.length * 60));
    setStatus("running");
  }

  async function selectOption(optionId: string) {
    if (!currentQuestion || (mode === "practice" && selectedOptionId) || isAnswering || isSubmitting) return;
    setSelectedOptionId(optionId);
    setAnswers((previous) => ({ ...previous, [currentQuestion.id]: optionId }));

    if (mode === "exam") return;

    setIsAnswering(true);
    setActionError(null);
    try {
      const response = await fetch("/api/demo/answer", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ questionId: currentQuestion.id, selectedOptionId: optionId }),
      });
      const payload = (await response.json()) as Feedback & { error?: string };
      if (!response.ok) throw new Error(payload.error ?? "No se ha podido corregir la respuesta.");
      setFeedback(payload);
    } catch (error) {
      setActionError(error instanceof Error ? error.message : "Error al comprobar la respuesta.");
      setSelectedOptionId(null);
      setAnswers((previous) => {
        const next = { ...previous };
        delete next[currentQuestion.id];
        return next;
      });
    } finally {
      setIsAnswering(false);
    }
  }

  function moveToQuestion(nextIndex: number) {
    if (nextIndex < 0 || nextIndex >= sessionQuestions.length) return;
    const nextQuestion = sessionQuestions[nextIndex];
    setCurrentIndex(nextIndex);
    setSelectedOptionId(answers[nextQuestion.id] ?? null);
    setFeedback(null);
    setActionError(null);
  }

  function continuePractice() {
    if (currentIndex === sessionQuestions.length - 1) {
      void finishSession(answers);
      return;
    }
    moveToQuestion(currentIndex + 1);
  }

  function restart() {
    setStatus("intro");
    setSessionQuestions([]);
    setAnswers({});
    setCurrentIndex(0);
    setSelectedOptionId(null);
    setFeedback(null);
    setResult(null);
    setActionError(null);
    finishedRef.current = false;
  }

  if (loadError) {
    return (
      <main className={styles.page}>
        <div className={styles.shell}>
          <Header />
          <div className={styles.errorPanel} role="alert">
            <strong>No se ha podido abrir el simulador.</strong>
            <p>{loadError}</p>
            <button className={styles.buttonPrimary} onClick={() => window.location.reload()}>Volver a intentar</button>
          </div>
        </div>
      </main>
    );
  }

  return (
    <main className={styles.page}>
      <div className={styles.shell}>
        <Header />

        <div className={styles.pageIntro}>
          <div className={styles.eyebrow}>MOTOR DE PREGUNTAS · VERSIÓN DE PRUEBA</div>
          <h1>Entrena con intención.<br /><em>Comprueba lo que sabes.</em></h1>
          <p>Prueba los dos modos del motor: aprende con corrección inmediata o realiza un simulacro sin pistas hasta terminar.</p>
        </div>

        <div className={styles.demoBanner}>
          <span className={styles.demoDot} />
          <div>
            <strong>{catalogue?.dataSource === "database" ? (catalogue.demo ? "Banco de demostración · PostgreSQL" : "Banco publicado · PostgreSQL") : "Banco de demostración local"}</strong>
            <span>{catalogue?.notice ?? "Cargando el catálogo de preguntas…"}</span>
          </div>
        </div>

        {status === "intro" && (
          <section className={styles.setupCard} aria-labelledby="setup-title">
            <div className={styles.sectionEyebrow}>CONFIGURA TU SESIÓN</div>
            <h2 id="setup-title">¿Cómo quieres practicar?</h2>
            <div className={styles.modeGrid}>
              <button
                type="button"
                className={`${styles.modeCard} ${mode === "practice" ? styles.modeCardActive : ""}`}
                onClick={() => setMode("practice")}
                aria-pressed={mode === "practice"}
              >
                <span className={styles.modeIcon}>A</span>
                <strong>Modo aprendizaje</strong>
                <span>Responde y recibe la corrección y explicación inmediatamente.</span>
              </button>
              <button
                type="button"
                className={`${styles.modeCard} ${mode === "exam" ? styles.modeCardActive : ""}`}
                onClick={() => setMode("exam")}
                aria-pressed={mode === "exam"}
              >
                <span className={styles.modeIcon}>B</span>
                <strong>Modo simulacro</strong>
                <span>Contesta sin pistas. Verás el resultado y las explicaciones al finalizar.</span>
              </button>
            </div>

            <label className={styles.filterLabel} htmlFor="category-filter">Materia</label>
            <select
              id="category-filter"
              className={styles.select}
              value={categoryFilter}
              onChange={(event: ChangeEvent<HTMLSelectElement>) => setCategoryFilter(event.target.value as "all" | CategoryId)}
            >
              <option value="all">Todas las materias · {filteredQuestions.length} preguntas</option>
              {catalogue?.categories.map((category) => (
                <option key={category.id} value={category.id}>{category.label}</option>
              ))}
            </select>

            <div className={styles.sessionSummary}>
              <div><span>Preguntas</span><strong>{filteredQuestions.length || "—"}</strong></div>
              <div><span>Duración configurada</span><strong>{mode === "exam" ? `${Math.max(1, Math.ceil((catalogue?.examConfig.durationSeconds ?? DEMO_DURATION_SECONDS) / 60))} min` : "Sin límite"}</strong></div>
              <div><span>Corrección</span><strong>{mode === "exam" ? "Al final" : "Inmediata"}</strong></div>
            </div>
            <p className={styles.officialWarning}>La duración y la puntuación son parámetros de práctica; no representan el baremo oficial de una convocatoria.</p>
            <button className={styles.buttonPrimary} onClick={startSession} disabled={!catalogue || filteredQuestions.length === 0}>
              {catalogue ? "Comenzar sesión" : "Cargando preguntas…"}<span aria-hidden="true">→</span>
            </button>
          </section>
        )}

        {status === "running" && currentQuestion && (
          <section className={styles.session} aria-labelledby="question-title">
            <div className={styles.sessionTop}>
              <div>
                <div className={styles.sectionEyebrow}>{mode === "exam" ? "SIMULACRO" : "APRENDIZAJE"} · MÁLAGA · {catalogue?.demo ? "DEMO" : "BANCO PUBLICADO"}</div>
                <strong>{currentIndex + 1}<span> / {sessionQuestions.length}</span></strong>
              </div>
              {mode === "exam" && (
                <div className={`${styles.timer} ${timeLeft <= 60 ? styles.timerUrgent : ""}`} aria-live="off">
                  <span>TIEMPO RESTANTE</span><strong>{formatTime(timeLeft)}</strong>
                </div>
              )}
            </div>

            <div className={styles.progressTrack}>
              <span style={{ width: `${((currentIndex + 1) / sessionQuestions.length) * 100}%` }} />
            </div>

            <div className={styles.questionMeta}>
              <span>{currentQuestion.categoryLabel}</span>
              <span>{currentQuestion.difficulty}</span>
            </div>
            <h2 id="question-title" className={styles.questionTitle}>{currentQuestion.prompt}</h2>

            <div className={styles.options}>
              {currentQuestion.options.map((option, index) => {
                const isSelected = selectedOptionId === option.id;
                const isCorrectOption = feedback?.correctOption.id === option.id;
                const isWrongSelection = Boolean(feedback && isSelected && !feedback.isCorrect);
                const stateClass = isCorrectOption ? styles.optionCorrect : isWrongSelection ? styles.optionIncorrect : isSelected ? styles.optionSelected : "";
                return (
                  <button
                    key={option.id}
                    type="button"
                    className={`${styles.option} ${stateClass}`}
                    onClick={() => void selectOption(option.id)}
                    disabled={(mode === "practice" && Boolean(selectedOptionId)) || isAnswering || isSubmitting}
                    aria-pressed={isSelected}
                  >
                    <span className={styles.optionLetter}>{String.fromCharCode(65 + index)}</span>
                    <span>{option.text}</span>
                    {isCorrectOption && <span className={styles.optionMark}>Correcta</span>}
                    {isWrongSelection && <span className={styles.optionMark}>Tu respuesta</span>}
                  </button>
                );
              })}
            </div>

            {mode === "practice" && feedback && (
              <div className={`${styles.feedback} ${feedback.isCorrect ? styles.feedbackGood : styles.feedbackBad}`} role="status">
                <strong>{feedback.isCorrect ? "Respuesta correcta" : "Respuesta incorrecta"}</strong>
                <p>{feedback.explanation}</p>
                <small>Referencia: {feedback.sourceLabel}</small>
              </div>
            )}

            {mode === "exam" && (
              <div className={styles.examNavigation}>
                <span>{answeredInSession} de {sessionQuestions.length} contestadas</span>
                <div>
                  <button className={styles.buttonSecondary} onClick={() => moveToQuestion(currentIndex - 1)} disabled={currentIndex === 0}>Anterior</button>
                  {currentIndex < sessionQuestions.length - 1 ? (
                    <button className={styles.buttonPrimary} onClick={() => moveToQuestion(currentIndex + 1)}>Siguiente <span>→</span></button>
                  ) : (
                    <button className={styles.buttonPrimary} onClick={() => void finishSession(answers)} disabled={isSubmitting}>
                      {isSubmitting ? "Corrigiendo…" : "Finalizar simulacro"}
                    </button>
                  )}
                </div>
              </div>
            )}

            {mode === "practice" && (
              <div className={styles.examNavigation}>
                <span>{answeredInSession} de {sessionQuestions.length} contestadas</span>
                <button className={styles.buttonPrimary} onClick={continuePractice} disabled={!feedback || isSubmitting}>
                  {currentIndex === sessionQuestions.length - 1 ? (isSubmitting ? "Generando informe…" : "Ver resultados") : "Siguiente pregunta"}
                  <span>→</span>
                </button>
              </div>
            )}

            {actionError && <p className={styles.inlineError} role="alert">{actionError}</p>}
            <p className={styles.questionFooter}>{currentQuestion.demo ? "Pregunta sintética de demostración · no pertenece al examen oficial." : "Contenido publicado en el banco TAXIPREP · revisa siempre su fuente y vigencia."}</p>
          </section>
        )}

        {status === "finished" && result && (
          <section className={styles.results} aria-labelledby="results-title">
            <div className={styles.sectionEyebrow}>SESIÓN FINALIZADA · {result.demo ? "DATOS DEMO" : "BANCO PUBLICADO"}</div>
            <h2 id="results-title">Tu informe de práctica</h2>
            <p className={styles.resultsLead}>{result.demo ? "Este resultado mide únicamente tu rendimiento en preguntas sintéticas de demostración. No predice el resultado del examen municipal." : "Este resultado mide tu rendimiento en las preguntas publicadas que has contestado. Todavía no aplica un baremo oficial de convocatoria."}</p>

            <div className={styles.resultStats}>
              <div className={styles.resultMain}><span>Acierto entre respondidas</span><strong>{result.accuracyPercent}%</strong></div>
              <div><span>Correctas</span><strong>{result.correctCount}</strong></div>
              <div><span>Incorrectas</span><strong>{result.incorrectCount}</strong></div>
              <div><span>Sin responder</span><strong>{result.unansweredCount}</strong></div>
            </div>
            <div className={styles.completionLine}><span>Completado</span><strong>{result.completionPercent}%</strong></div>
            <div className={styles.progressTrack}><span style={{ width: `${result.completionPercent}%` }} /></div>
            <p className={styles.scoringNotice}>{result.scoringNotice}</p>

            <div className={styles.reviewHeader}><h3>Revisión de respuestas</h3><span>{result.details.length} preguntas</span></div>
            <div className={styles.reviewList}>
              {result.details.map((detail, index) => (
                <article className={styles.reviewItem} key={detail.questionId}>
                  <div className={styles.reviewTop}>
                    <span>Pregunta {index + 1} · {detail.categoryLabel}</span>
                    <strong className={detail.isCorrect ? styles.reviewCorrect : detail.isAnswered ? styles.reviewIncorrect : styles.reviewSkipped}>
                      {detail.isCorrect ? "Correcta" : detail.isAnswered ? "Incorrecta" : "Sin responder"}
                    </strong>
                  </div>
                  <p className={styles.reviewPrompt}>{detail.prompt}</p>
                  {detail.selectedOption && <p className={styles.reviewAnswer}><b>Tu respuesta:</b> {detail.selectedOption.text}</p>}
                  {detail.correctOption && <p className={styles.reviewAnswer}><b>Respuesta correcta:</b> {detail.correctOption.text}</p>}
                  <p className={styles.reviewExplanation}>{detail.explanation ?? "No contestada. La explicación se muestra después de responder en modo aprendizaje."}</p>
                  <small>{detail.sourceLabel}</small>
                </article>
              ))}
            </div>
            <div className={styles.resultActions}>
              <button className={styles.buttonPrimary} onClick={restart}>Volver a configurar <span>↻</span></button>
              <Link className={styles.buttonSecondary} href="/">Volver a TaxiPrep</Link>
            </div>
          </section>
        )}

        <footer className={styles.footer}>
          <span> TAXIPREP · PROYECTO PILOTO</span>
          <span>Esta demo no sustituye la documentación oficial ni la preparación validada.</span>
        </footer>
      </div>
    </main>
  );
}

function Header() {
  return (
    <header className={styles.header}>
      <Link className={styles.brand} href="/" aria-label="TaxiPrep, inicio">
        <span className={styles.brandMark}>T</span><span>TAXIPREP</span><small>PROVISIONAL</small>
      </Link>
      <Link className={styles.backLink} href="/">Volver a la web <span>↗</span></Link>
    </header>
  );
}
