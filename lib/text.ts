// Small text helpers shared by search and text-linking components.

export function escapeRegExp(s: string) {
  return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

/**
 * How well `text` matches `query` (already lowercased and trimmed).
 * 0 exact, 1 prefix, 2 word start, 3 anywhere, -1 no match. Lower is better.
 */
export function matchRank(text: string | null | undefined, query: string): number {
  if (!text || !query) return -1;
  const t = text.toLowerCase();
  const i = t.indexOf(query);
  if (i < 0) return -1;
  if (t === query) return 0;
  if (i === 0) return 1;
  if (new RegExp(`\\b${escapeRegExp(query)}`).test(t)) return 2;
  return 3;
}

/** Best (lowest) rank across several fields; -1 if none match. */
export function bestRank(fields: (string | null | undefined)[], query: string): number {
  let best = -1;
  for (const f of fields) {
    const r = matchRank(f, query);
    if (r >= 0 && (best < 0 || r < best)) best = r;
  }
  return best;
}

/** Plain text from stored note markup: HTML tags, **bold**, and [[target|label]] links. */
export function stripMarkup(text: string): string {
  return text
    .replace(/<[^>]+>/g, ' ')
    .replace(/\[\[([^\]|]+)\|([^\]]+)\]\]/g, '$2')
    .replace(/\[\[([^\]]+)\]\]/g, '$1')
    .replace(/\*\*|__/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

/** A window of `text` around the first match of `query`, with ellipses where cut. */
export function snippetAround(text: string, query: string, radius = 90): string {
  const plain = stripMarkup(text);
  const i = plain.toLowerCase().indexOf(query.toLowerCase());
  if (i < 0) return plain.length > radius * 2 ? `${plain.slice(0, radius * 2)}...` : plain;
  const start = Math.max(0, i - radius);
  const end = Math.min(plain.length, i + query.length + radius);
  return `${start > 0 ? '...' : ''}${plain.slice(start, end)}${end < plain.length ? '...' : ''}`;
}
