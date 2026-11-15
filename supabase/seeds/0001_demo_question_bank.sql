-- Optional TaxiPrep demo seed: imports the existing 12 synthetic questions into Supabase.
-- Run only after 0003_question_bank_api.sql.
-- All records are clearly marked DEMO-ONLY and is_preview=true. They are not official content.
-- Safe to re-run: deterministic UUIDs and ON CONFLICT handling preserve IDs.

BEGIN;

DO $seed$
DECLARE
  v_municipality_id uuid;
  v_course_version_id uuid;
BEGIN
  INSERT INTO public.municipalities (slug, name, region, country_code, is_active)
  VALUES ('malaga', 'Málaga', 'Andalucía', 'ES', true)
  ON CONFLICT (slug) DO NOTHING;

  SELECT id INTO v_municipality_id
  FROM public.municipalities
  WHERE slug = 'malaga' AND is_active = true;

  IF v_municipality_id IS NULL THEN
    RAISE EXCEPTION 'No existe un municipio Málaga activo. Revisa municipalities antes de ejecutar el seed.';
  END IF;

  INSERT INTO public.course_versions (
    municipality_id, version_code, title, status, notes, published_at
  ) VALUES (
    v_municipality_id,
    'DEMO-ONLY-2026-01',
    'TaxiPrep Málaga · Banco sintético de demostración',
    'published',
    'Contenido sintético de desarrollo. No es oficial, no está validado contra la convocatoria y debe retirarse antes del lanzamiento comercial.',
    now()
  )
  ON CONFLICT (municipality_id, version_code) DO NOTHING;

  SELECT id INTO v_course_version_id
  FROM public.course_versions
  WHERE municipality_id = v_municipality_id
    AND version_code = 'DEMO-ONLY-2026-01';

  INSERT INTO public.modules (
    course_version_id, slug, title, description, sort_order,
    is_preview, status, category_key
  ) VALUES
    (v_course_version_id, 'demo-callejero-itinerarios', 'Callejero e itinerarios · DEMO', 'Preguntas sintéticas de demostración; no representan contenido oficial.', 1, true, 'published', 'callejero-itinerarios'),
    (v_course_version_id, 'demo-normativa', 'Normativa · DEMO', 'Preguntas sintéticas de demostración; no representan contenido oficial.', 2, true, 'published', 'normativa'),
    (v_course_version_id, 'demo-tarifas', 'Tarifas · DEMO', 'Preguntas sintéticas de demostración; no representan contenido oficial.', 3, true, 'published', 'tarifas'),
    (v_course_version_id, 'demo-accesibilidad', 'Accesibilidad · DEMO', 'Preguntas sintéticas de demostración; no representan contenido oficial.', 4, true, 'published', 'accesibilidad')
  ON CONFLICT (course_version_id, slug) DO UPDATE SET
    category_key = EXCLUDED.category_key,
    is_preview = true,
    status = 'published';
END;
$seed$;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  'b48a11ed-f09e-0d87-727e-7f3f87c390f1'::uuid,
  cv.id,
  m.id,
  'Antes de iniciar un itinerario cuando el destino indicado puede ser ambiguo, ¿qué conviene hacer?',
  2,
  true,
  'published',
  'Criterio general de orientación · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-callejero-itinerarios'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  'f3496aff-3289-2881-133a-48e7be403d21'::uuid,
  cv.id,
  m.id,
  '¿Qué dato ayuda a distinguir dos vías con nombres parecidos?',
  2,
  true,
  'published',
  'Criterio general de orientación · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-callejero-itinerarios'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  '087e5311-fff4-2d51-ac52-0020c5e4bc14'::uuid,
  cv.id,
  m.id,
  'Un navegador propone un recorrido, pero existe una restricción de circulación señalizada. ¿Qué debe prevalecer?',
  3,
  true,
  'published',
  'Criterio general de circulación · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-callejero-itinerarios'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  '1068dbbf-4065-0411-c29f-f9382e7e8bb0'::uuid,
  cv.id,
  m.id,
  'Un apunte de estudio cita una obligación municipal, pero no indica fecha ni versión. ¿Qué actuación es más fiable?',
  2,
  true,
  'published',
  'Metodología de verificación normativa · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-normativa'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  'ae119da7-663a-d53c-f060-b66acf4c6fcf'::uuid,
  cv.id,
  m.id,
  'Dos materiales de estudio describen de forma distinta una misma obligación. ¿Qué debe hacerse antes de memorizarla?',
  3,
  true,
  'published',
  'Metodología de verificación normativa · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-normativa'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  '5f8fe2e4-a5e8-dc31-ebd5-78ddac823b1f'::uuid,
  cv.id,
  m.id,
  'En un material formativo, ¿cómo debe distinguirse una obligación legal de una recomendación de buena práctica?',
  2,
  true,
  'published',
  'Criterio editorial de TaxiPrep · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-normativa'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  '376d4d0f-9004-4284-3d46-3714ebc76cd8'::uuid,
  cv.id,
  m.id,
  '¿Dónde debe comprobarse el importe de una tarifa municipal antes de incorporarlo al material de estudio?',
  2,
  true,
  'published',
  'Metodología de verificación tarifaria · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-tarifas'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  '1e809106-7ffc-9e06-1ceb-12b015bda450'::uuid,
  cv.id,
  m.id,
  'Una tabla de tarifas tiene una fecha de entrada en vigor anterior a la última actualización localizada. ¿Qué debe hacer el preparador?',
  3,
  true,
  'published',
  'Control de versiones de contenidos · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-tarifas'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  'fa3cbdb2-75ee-c932-ee41-e38b99aed269'::uuid,
  cv.id,
  m.id,
  '¿Qué información mínima debería acompañar a una cifra tarifaria en un material de estudio?',
  2,
  true,
  'published',
  'Criterio editorial de TaxiPrep · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-tarifas'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  '06336474-849d-2838-3192-2ca29a5e07dd'::uuid,
  cv.id,
  m.id,
  'Al ofrecer ayuda a una persona con movilidad reducida, ¿cuál es una actuación respetuosa?',
  2,
  true,
  'published',
  'Principio general de atención accesible · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-accesibilidad'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  '2c8a3c93-6281-a10c-fb95-e4dc4e161171'::uuid,
  cv.id,
  m.id,
  'Para facilitar la comunicación con una persona que tiene dificultades auditivas, ¿qué es adecuado?',
  2,
  true,
  'published',
  'Principio general de comunicación accesible · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-accesibilidad'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.questions (
  id, course_version_id, module_id, prompt, difficulty,
  is_preview, status, reference_label
)
SELECT
  '7375ca98-39a4-3e75-894a-fe7d384d2f69'::uuid,
  cv.id,
  m.id,
  '¿Qué enfoque debe guiar la atención a pasajeros con distintas necesidades de accesibilidad?',
  3,
  true,
  'published',
  'Principio general de atención accesible · pregunta sintética de demostración'
FROM public.course_versions cv
JOIN public.municipalities mu ON mu.id = cv.municipality_id
JOIN public.modules m ON m.course_version_id = cv.id AND m.slug = 'demo-accesibilidad'
WHERE mu.slug = 'malaga'
  AND mu.is_active = true
  AND cv.version_code = 'DEMO-ONLY-2026-01'
ON CONFLICT (id) DO UPDATE SET
  prompt = EXCLUDED.prompt,
  difficulty = EXCLUDED.difficulty,
  is_preview = true,
  status = 'published',
  reference_label = EXCLUDED.reference_label;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'c4f162e9-ccde-8863-456c-1016ce6d681c'::uuid,
  'b48a11ed-f09e-0d87-727e-7f3f87c390f1'::uuid,
  'A',
  'Confirmar la dirección o un punto de referencia con el usuario.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'f8015368-ccdf-f490-493c-54d9716e436a'::uuid,
  'b48a11ed-f09e-0d87-727e-7f3f87c390f1'::uuid,
  'B',
  'Elegir siempre el destino que aparezca primero en el navegador.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'e05a80fa-d691-d495-bd52-6ecea12f66e6'::uuid,
  'b48a11ed-f09e-0d87-727e-7f3f87c390f1'::uuid,
  'C',
  'Suponer que se refiere al lugar más conocido con ese nombre.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'ee46933e-c04f-1c4b-1686-9c06cd609a96'::uuid,
  'b48a11ed-f09e-0d87-727e-7f3f87c390f1'::uuid,
  'D',
  'Iniciar la marcha y resolver la duda al llegar.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'fd7f363d-cc18-89ea-2dbb-955d20b89cf7'::uuid,
  'f3496aff-3289-2881-133a-48e7be403d21'::uuid,
  'A',
  'El color del vehículo que suele circular por ellas.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '20f673e6-5dec-598f-3c51-744ffde3d8b2'::uuid,
  'f3496aff-3289-2881-133a-48e7be403d21'::uuid,
  'B',
  'El distrito, código postal, número o una vía cercana.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'da455557-7c87-70db-83eb-4296eae06cd3'::uuid,
  'f3496aff-3289-2881-133a-48e7be403d21'::uuid,
  'C',
  'La distancia aproximada desde el centro, sin más comprobaciones.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '0a9e940f-928a-0748-43b1-e2f0d5801621'::uuid,
  'f3496aff-3289-2881-133a-48e7be403d21'::uuid,
  'D',
  'El nombre de una persona que viva en la zona.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '37952517-ff7a-b422-5ca4-4c6cc51d52da'::uuid,
  '087e5311-fff4-2d51-ac52-0020c5e4bc14'::uuid,
  'A',
  'La ruta sugerida por el navegador, porque se actualiza automáticamente.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '4f06b5ed-4726-a1d4-e95b-6ba98cb8c236'::uuid,
  '087e5311-fff4-2d51-ac52-0020c5e4bc14'::uuid,
  'B',
  'La ruta más corta, aunque contradiga la señalización.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'b676335f-ff4e-171e-65cf-13dd4b484fdb'::uuid,
  '087e5311-fff4-2d51-ac52-0020c5e4bc14'::uuid,
  'C',
  'La señalización y las normas de circulación aplicables.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'ea73e793-0141-6fa7-5119-de86b7ec8b4b'::uuid,
  '087e5311-fff4-2d51-ac52-0020c5e4bc14'::uuid,
  'D',
  'La ruta utilizada habitualmente por otros conductores.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '5410a40e-0f98-ac7e-40c0-a7cbebd574a7'::uuid,
  '1068dbbf-4065-0411-c29f-f9382e7e8bb0'::uuid,
  'A',
  'Dar por hecho que sigue vigente si el apunte parece reciente.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'ef789e67-4a21-31dc-a120-07e35240d94e'::uuid,
  '1068dbbf-4065-0411-c29f-f9382e7e8bb0'::uuid,
  'B',
  'Contrastar la obligación con la disposición oficial vigente y su fecha de aplicación.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '64db968a-8f91-4c87-52ed-aaece3ebfed6'::uuid,
  '1068dbbf-4065-0411-c29f-f9382e7e8bb0'::uuid,
  'C',
  'Preguntar en un foro y utilizar la primera respuesta.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '09bf54e4-c952-425b-f98a-c1e0882c5f79'::uuid,
  '1068dbbf-4065-0411-c29f-f9382e7e8bb0'::uuid,
  'D',
  'Ignorar todas las disposiciones municipales.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'bd919f98-62de-4760-869e-d787bede3c5b'::uuid,
  'ae119da7-663a-d53c-f060-b66acf4c6fcf'::uuid,
  'A',
  'Memorizar el texto más breve.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'be2777c2-2ca8-4b7d-3cd1-bc6426c31574'::uuid,
  'ae119da7-663a-d53c-f060-b66acf4c6fcf'::uuid,
  'B',
  'Combinar ambos textos aunque sean contradictorios.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'ecbc676e-cd9b-795f-34e8-ab3fd6839e5c'::uuid,
  'ae119da7-663a-d53c-f060-b66acf4c6fcf'::uuid,
  'C',
  'Comprobar la disposición oficial aplicable y si alguno de los materiales está desactualizado.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '4be5855a-dcc2-458d-9e30-88757fdb44a7'::uuid,
  'ae119da7-663a-d53c-f060-b66acf4c6fcf'::uuid,
  'D',
  'Elegir el texto que aparezca en más páginas web.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '67ad4e57-6254-fd89-c5bc-cfd152fc86ce'::uuid,
  '5f8fe2e4-a5e8-dc31-ebd5-78ddac823b1f'::uuid,
  'A',
  'Presentando ambas como obligaciones para simplificar.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'c6fb0942-03ab-9706-f71e-7a55f1b79fe6'::uuid,
  '5f8fe2e4-a5e8-dc31-ebd5-78ddac823b1f'::uuid,
  'B',
  'Indicando claramente cuál tiene respaldo normativo y cuál es una recomendación.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '40d7be4f-159b-6f0f-123d-c47a3ba4117f'::uuid,
  '5f8fe2e4-a5e8-dc31-ebd5-78ddac823b1f'::uuid,
  'C',
  'Eliminando las referencias a las fuentes.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'ab93e9d1-6831-39f3-1135-f0553dc5f70b'::uuid,
  '5f8fe2e4-a5e8-dc31-ebd5-78ddac823b1f'::uuid,
  'D',
  'Utilizando expresiones ambiguas para que el alumno decida.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '4aebef26-e2c2-6878-e279-73596d9f55d5'::uuid,
  '376d4d0f-9004-4284-3d46-3714ebc76cd8'::uuid,
  'A',
  'En una publicación oficial vigente que corresponda al servicio y ámbito aplicables.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'e8558224-f1b7-04b1-acaf-7a6d1e04bfc1'::uuid,
  '376d4d0f-9004-4284-3d46-3714ebc76cd8'::uuid,
  'B',
  'En una captura antigua compartida en redes sociales.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '2a7d3d87-a987-9ec1-9e78-3b2338831578'::uuid,
  '376d4d0f-9004-4284-3d46-3714ebc76cd8'::uuid,
  'C',
  'En una tabla sin fecha ni procedencia.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'e97f364f-b6cc-293d-3413-c4a54af2bbc9'::uuid,
  '376d4d0f-9004-4284-3d46-3714ebc76cd8'::uuid,
  'D',
  'En una estimación generada automáticamente.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '8a519793-bdbd-b5e5-69fc-84223e9b13da'::uuid,
  '1e809106-7ffc-9e06-1ceb-12b015bda450'::uuid,
  'A',
  'Mantener la tabla antigua para no cambiar los apuntes.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'cb74c62c-228d-db90-4522-2ba547064b1e'::uuid,
  '1e809106-7ffc-9e06-1ceb-12b015bda450'::uuid,
  'B',
  'Actualizarla sin conservar el documento anterior ni registrar el cambio.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '9d7cb5d6-993e-cf4d-a69f-7d8e0f420dc5'::uuid,
  '1e809106-7ffc-9e06-1ceb-12b015bda450'::uuid,
  'C',
  'Verificar qué publicación está vigente, registrar la versión y revisar las preguntas afectadas.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '24066b06-a260-7129-d3ad-596da38ec87f'::uuid,
  '1e809106-7ffc-9e06-1ceb-12b015bda450'::uuid,
  'D',
  'Eliminar toda la materia de tarifas.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'b372c620-333d-3595-a44f-ad80ff76d8c3'::uuid,
  'fa3cbdb2-75ee-c932-ee41-e38b99aed269'::uuid,
  'A',
  'Solo la cifra, sin contexto.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '2a3af2fc-70fd-e666-ce4a-4ac1a6936420'::uuid,
  'fa3cbdb2-75ee-c932-ee41-e38b99aed269'::uuid,
  'B',
  'La fuente, el ámbito al que corresponde y la fecha de vigencia.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '29bfc15a-7cf2-c6e5-f408-1eb1f4d1dd12'::uuid,
  'fa3cbdb2-75ee-c932-ee41-e38b99aed269'::uuid,
  'C',
  'El nombre de quien redactó el apunte.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '832d004e-005d-150c-05be-ace73e576c55'::uuid,
  'fa3cbdb2-75ee-c932-ee41-e38b99aed269'::uuid,
  'D',
  'Una referencia genérica a internet.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'e3ec2084-51c7-2577-6a7a-8c05797d0aa8'::uuid,
  '06336474-849d-2838-3192-2ca29a5e07dd'::uuid,
  'A',
  'Mover sus ayudas técnicas sin preguntar para ahorrar tiempo.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'b4d0d8b2-9676-3e56-5def-be850c3617b3'::uuid,
  '06336474-849d-2838-3192-2ca29a5e07dd'::uuid,
  'B',
  'Preguntar si necesita ayuda y cómo prefiere recibirla.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '9b614ea8-6646-ca77-6a2f-1a7bc5f1439e'::uuid,
  '06336474-849d-2838-3192-2ca29a5e07dd'::uuid,
  'C',
  'Hablar siempre con la persona que la acompaña.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '9dfffda5-c3c1-2ea2-9baa-d3153361acc3'::uuid,
  '06336474-849d-2838-3192-2ca29a5e07dd'::uuid,
  'D',
  'Dar por hecho que todas las personas necesitan la misma asistencia.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'cfd8c4b7-6317-aa8e-2e4b-5f82b3c10944'::uuid,
  '2c8a3c93-6281-a10c-fb95-e4dc4e161171'::uuid,
  'A',
  'Gritar desde otra habitación.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'f04d0519-a785-d86d-611a-d88ba049b6e2'::uuid,
  '2c8a3c93-6281-a10c-fb95-e4dc4e161171'::uuid,
  'B',
  'Evitar cualquier comunicación directa.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '87ae1225-8bc4-278c-9d4f-eec8044927fd'::uuid,
  '2c8a3c93-6281-a10c-fb95-e4dc4e161171'::uuid,
  'C',
  'Situarse de frente, vocalizar con naturalidad y confirmar qué forma de comunicación prefiere.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '0f7e0185-3bb9-e393-3eb7-896bb6a74ff8'::uuid,
  '2c8a3c93-6281-a10c-fb95-e4dc4e161171'::uuid,
  'D',
  'Hablar exclusivamente con su acompañante.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'a231a5de-dfb0-9607-4312-909869c2c335'::uuid,
  '7375ca98-39a4-3e75-894a-fe7d384d2f69'::uuid,
  'A',
  'Aplicar exactamente la misma ayuda a todas las personas.',
  1
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '484c9bac-0f63-79ee-c815-eedb744ff877'::uuid,
  '7375ca98-39a4-3e75-894a-fe7d384d2f69'::uuid,
  'B',
  'Evitar preguntar para no incomodar.',
  2
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  '73755ea5-961a-c486-4849-4306a96ab49f'::uuid,
  '7375ca98-39a4-3e75-894a-fe7d384d2f69'::uuid,
  'C',
  'Priorizar la rapidez aunque se ignore la preferencia del pasajero.',
  3
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO public.question_options (id, question_id, option_key, option_text, sort_order)
VALUES (
  'bd8fdb83-2219-7c0c-3a53-77fac156a976'::uuid,
  '7375ca98-39a4-3e75-894a-fe7d384d2f69'::uuid,
  'D',
  'Respetar la autonomía, preguntar y adaptar la asistencia a la necesidad concreta.',
  4
)
ON CONFLICT (id) DO UPDATE SET
  option_text = EXCLUDED.option_text,
  sort_order = EXCLUDED.sort_order;

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  'b48a11ed-f09e-0d87-727e-7f3f87c390f1'::uuid,
  'c4f162e9-ccde-8863-456c-1016ce6d681c'::uuid,
  'Confirmar el destino evita confundir lugares con nombres similares y permite planificar el recorrido adecuado.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  'f3496aff-3289-2881-133a-48e7be403d21'::uuid,
  '20f673e6-5dec-598f-3c51-744ffde3d8b2'::uuid,
  'Los datos de localización complementarios ayudan a identificar la vía y el tramo correctos.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  '087e5311-fff4-2d51-ac52-0020c5e4bc14'::uuid,
  'b676335f-ff4e-171e-65cf-13dd4b484fdb'::uuid,
  'Los sistemas de navegación son ayudas. La señalización y las normas aplicables deben respetarse.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  '1068dbbf-4065-0411-c29f-f9382e7e8bb0'::uuid,
  'ef789e67-4a21-31dc-a120-07e35240d94e'::uuid,
  'La normativa debe comprobarse en una fuente oficial y atendiendo a su vigencia y ámbito de aplicación.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  'ae119da7-663a-d53c-f060-b66acf4c6fcf'::uuid,
  'ecbc676e-cd9b-795f-34e8-ab3fd6839e5c'::uuid,
  'Una discrepancia obliga a volver a la fuente normativa primaria y revisar su vigencia. No debe resolverse por popularidad o conveniencia.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  '5f8fe2e4-a5e8-dc31-ebd5-78ddac823b1f'::uuid,
  'c6fb0942-03ab-9706-f71e-7a55f1b79fe6'::uuid,
  'El alumno debe saber qué exige una norma y qué se propone como práctica recomendable. No son conceptos intercambiables.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  '376d4d0f-9004-4284-3d46-3714ebc76cd8'::uuid,
  '4aebef26-e2c2-6878-e279-73596d9f55d5'::uuid,
  'Los importes y condiciones tarifarias pueden cambiar. Debe identificarse la publicación oficial, el ámbito y su fecha de vigencia.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  '1e809106-7ffc-9e06-1ceb-12b015bda450'::uuid,
  '9d7cb5d6-993e-cf4d-a69f-7d8e0f420dc5'::uuid,
  'El contenido debe tener versionado y trazabilidad. También hay que revisar las lecciones y preguntas dependientes de la tarifa modificada.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  'fa3cbdb2-75ee-c932-ee41-e38b99aed269'::uuid,
  '2a3af2fc-70fd-e666-ce4a-4ac1a6936420'::uuid,
  'La fuente, el ámbito y la vigencia permiten verificar que la cifra se aplica al supuesto estudiado.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  '06336474-849d-2838-3192-2ca29a5e07dd'::uuid,
  'b4d0d8b2-9676-3e56-5def-be850c3617b3'::uuid,
  'La ayuda debe ofrecerse sin imponerla. Preguntar permite respetar la autonomía y las preferencias de cada persona.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  '2c8a3c93-6281-a10c-fb95-e4dc4e161171'::uuid,
  '87ae1225-8bc4-278c-9d4f-eec8044927fd'::uuid,
  'La comunicación debe adaptarse a la persona. Hablar de frente y preguntar por sus preferencias facilita la interacción sin presuponer necesidades.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

INSERT INTO private.question_keys (question_id, correct_option_id, explanation)
VALUES (
  '7375ca98-39a4-3e75-894a-fe7d384d2f69'::uuid,
  'bd8fdb83-2219-7c0c-3a53-77fac156a976'::uuid,
  'La atención accesible parte de la persona, no de suposiciones. La asistencia debe ser adecuada y respetar su autonomía.'
)
ON CONFLICT (question_id) DO UPDATE SET
  correct_option_id = EXCLUDED.correct_option_id,
  explanation = EXCLUDED.explanation,
  updated_at = now();

COMMIT;
