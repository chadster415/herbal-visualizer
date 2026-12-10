// Shared herb search matching: common name, Latin name, pinyin name, and synonyms.
// Synonyms come from herbal.herbs.synonyms (e.g. "Goji" for Wolfberry Fruit).

export interface SearchableHerb {
  common_name: string;
  latin_name: string | null;
  pinyin_name?: string | null;
  synonyms?: string[] | null;
}

/** Columns to add to a herbs select so results can be searched by alias. */
export const HERB_ALIAS_COLUMNS = 'pinyin_name, synonyms';

/** True if the term matches the herb's common or Latin name. */
export function herbNameMatches(h: SearchableHerb, term: string): boolean {
  const t = term.trim().toLowerCase();
  if (!t) return true;
  return h.common_name.toLowerCase().includes(t) || (h.latin_name ?? '').toLowerCase().includes(t);
}

/** The pinyin name or synonym that matches the term, if any. */
export function herbAliasMatch(h: SearchableHerb, term: string): string | undefined {
  const t = term.trim().toLowerCase();
  if (!t) return undefined;
  return [h.pinyin_name, ...(h.synonyms ?? [])].find(
    (s): s is string => !!s && s.toLowerCase().includes(t),
  );
}

/** True if the term matches the herb's name, Latin name, pinyin name, or any synonym. */
export function herbMatches(h: SearchableHerb, term: string): boolean {
  return herbNameMatches(h, term) || herbAliasMatch(h, term) != null;
}

/**
 * Filter herbs by term, name matches first, then alias matches.
 * Alias hits carry `matchedAlias` so the UI can show "aka <alias>".
 */
export function searchHerbs<T extends SearchableHerb>(
  herbs: T[],
  term: string,
): (T & { matchedAlias?: string })[] {
  const t = term.trim();
  if (!t) return herbs;
  const nameHits: (T & { matchedAlias?: string })[] = [];
  const aliasHits: (T & { matchedAlias?: string })[] = [];
  for (const h of herbs) {
    if (herbNameMatches(h, t)) {
      nameHits.push(h);
      continue;
    }
    const alias = herbAliasMatch(h, t);
    if (alias) aliasHits.push({ ...h, matchedAlias: alias });
  }
  return [...nameHits, ...aliasHits];
}
