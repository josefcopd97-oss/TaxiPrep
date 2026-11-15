import { NextResponse } from 'next/server';
import { createClient } from '@/lib/supabase/server';

export const dynamic = 'force-dynamic';
export const runtime = 'nodejs';

/**
 * Read-only connectivity check. It verifies that the Data API can see the
 * municipalities table under the current public/RLS permissions.
 */
export async function GET() {
  try {
    const supabase = await createClient();
    const { count, error } = await supabase
      .from('municipalities')
      .select('id', { count: 'exact', head: true });

    if (error) {
      return NextResponse.json(
        {
          status: 'error',
          service: 'supabase',
          code: error.code,
          message: error.message,
          hint:
            error.code === 'PGRST205'
              ? 'No se encuentra la tabla municipalities. Ejecuta la migración 0001_initial_schema.sql en el SQL Editor de Supabase.'
              : 'Comprueba que la migración está aplicada y que las políticas RLS permiten la consulta prevista.',
        },
        { status: 502 },
      );
    }

    return NextResponse.json({
      status: 'connected',
      service: 'supabase',
      checkedTable: 'public.municipalities',
      visibleRows: count ?? 0,
      note: 'La conexión y la consulta de solo lectura funcionan. Cero filas visibles no es un error.',
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : 'Error desconocido';
    return NextResponse.json(
      { status: 'not_configured', service: 'supabase', message },
      { status: 503 },
    );
  }
}
