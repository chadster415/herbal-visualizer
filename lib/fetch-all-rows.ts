import { supabase } from '@/lib/supabase';

/** Fetch every row of a table (ordered by id), paging past Supabase's 1000-row cap. */
export async function fetchAllRows<T>(table: string, columns: string): Promise<T[]> {
  const pageSize = 1000;
  const out: T[] = [];
  for (let from = 0; ; from += pageSize) {
    const { data, error } = await supabase.from(table).select(columns).order('id').range(from, from + pageSize - 1);
    if (error) throw new Error(error.message);
    out.push(...((data ?? []) as T[]));
    if (!data || data.length < pageSize) break;
  }
  return out;
}
