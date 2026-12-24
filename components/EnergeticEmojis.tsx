'use client';

interface Props {
  temperature?: string | null;
  moisture?: string | null;
  tone?: string | null;
  taste?: string | null;
  temperatureInferred?: boolean;
  moistureInferred?: boolean;
  toneInferred?: boolean;
  tasteInferred?: boolean;
  className?: string;
  inStock?: boolean;
  inventoryNotes?: string;
}

export function PPBadge({ className }: { className?: string }) {
  return (
    <span className={`relative inline-block group/pp cursor-help${className ? ` ${className}` : ''}`}>
      <span className="px-1.5 py-0.5 rounded text-[10px] font-semibold bg-amber-100 text-amber-700 border border-amber-200">P&amp;P</span>
      <span className="pointer-events-none absolute right-full top-1/2 -translate-y-1/2 mr-1.5 px-2 py-1 rounded bg-gray-800 text-white text-xs whitespace-nowrap opacity-0 group-hover/pp:opacity-100 transition-opacity z-[200]">
        Priest &amp; Priest - Herbal Medication (1982)
        <span className="absolute left-full top-1/2 -translate-y-1/2 border-4 border-transparent border-l-gray-800" />
      </span>
    </span>
  );
}

const SOURCE_BADGE_STYLE: Record<string, { short: string; cls: string }> = {
  hoffmann:        { short: 'Hoffmann',   cls: 'bg-sky-100 text-sky-700 border-sky-200' },
  bellebuono:      { short: 'Bellebuono', cls: 'bg-rose-100 text-rose-700 border-rose-200' },
  pizzorno_murray: { short: 'P&M',        cls: 'bg-indigo-100 text-indigo-700 border-indigo-200' },
};

// Small book badge for content from a herbal.sources row; tooltip names the book.
export function SourceBadge({ source, className }: {
  source: { short_name: string; display_name: string; full_title: string | null; year: number | null } | undefined;
  className?: string;
}) {
  if (!source) return null;
  const style = SOURCE_BADGE_STYLE[source.short_name] ?? { short: source.display_name, cls: 'bg-gray-100 text-gray-700 border-gray-200' };
  const tip = `${source.display_name}${source.full_title ? ` - ${source.full_title}` : ''}${source.year ? ` (${source.year})` : ''}`;
  return (
    <span className={`relative inline-block group/src cursor-help${className ? ` ${className}` : ''}`}>
      <span className={`px-1.5 py-0.5 rounded text-[10px] font-semibold border ${style.cls}`}>{style.short}</span>
      <span className="pointer-events-none absolute right-full top-1/2 -translate-y-1/2 mr-1.5 px-2 py-1 rounded bg-gray-800 text-white text-xs whitespace-nowrap opacity-0 group-hover/src:opacity-100 transition-opacity z-[200]">
        {tip}
        <span className="absolute left-full top-1/2 -translate-y-1/2 border-4 border-transparent border-l-gray-800" />
      </span>
    </span>
  );
}

function EmojiTip({ emoji, label, inferred }: { emoji: string; label: string; inferred?: boolean }) {
  return (
    <span className={`relative inline-block group/etip${inferred ? ' opacity-40' : ''}`}>
      {emoji}
      <span className="pointer-events-none absolute right-full top-1/2 -translate-y-1/2 mr-1.5 px-2 py-1 rounded bg-gray-800 text-white text-xs whitespace-nowrap opacity-0 group-hover/etip:opacity-100 transition-opacity z-[200]">
        {label}{inferred ? ' (inferred)' : ''}
        <span className="absolute left-full top-1/2 -translate-y-1/2 border-4 border-transparent border-l-gray-800" />
      </span>
    </span>
  );
}

function InventoryTip({ notes }: { notes: string }) {
  return (
    <span className="relative inline-block group/invtip">
      <span className="select-none cursor-default">📦</span>
      <span className="pointer-events-none absolute right-full top-1/2 -translate-y-1/2 mr-1.5 px-2 py-1.5 rounded bg-gray-800 text-white text-xs opacity-0 group-hover/invtip:opacity-100 transition-opacity z-[200] max-w-[220px]">
        {notes
          ? <span className="whitespace-pre-wrap">{notes}</span>
          : <span className="italic text-gray-400">In my inventory</span>
        }
        <span className="absolute left-full top-1/2 -translate-y-1/2 border-4 border-transparent border-l-gray-800" />
      </span>
    </span>
  );
}

export function EnergeticEmojis({ temperature, moisture, tone, taste, temperatureInferred, moistureInferred, toneInferred, tasteInferred, className, inStock, inventoryNotes }: Props) {
  const emojis: { emoji: string; label: string; inferred?: boolean }[] = [];

  if (temperature === 'warming') emojis.push({ emoji: '🔥', label: 'Warming', inferred: temperatureInferred });
  if (temperature === 'cooling') emojis.push({ emoji: '❄️', label: 'Cooling', inferred: temperatureInferred });
  if (moisture === 'moistening') emojis.push({ emoji: '💧', label: 'Moistening', inferred: moistureInferred });
  if (moisture === 'drying')     emojis.push({ emoji: '🌵', label: 'Drying', inferred: moistureInferred });
  if (tone === 'toning')         emojis.push({ emoji: '⚡', label: 'Toning', inferred: toneInferred });
  if (tone === 'relaxing')       emojis.push({ emoji: '🌊', label: 'Relaxing', inferred: toneInferred });
  if (taste === 'sweet')         emojis.push({ emoji: '🍯', label: 'Sweet taste', inferred: tasteInferred });
  if (taste === 'bitter')        emojis.push({ emoji: '☕', label: 'Bitter taste', inferred: tasteInferred });
  if (taste === 'pungent')       emojis.push({ emoji: '🌶️', label: 'Pungent taste', inferred: tasteInferred });
  if (taste === 'salty')         emojis.push({ emoji: '🧂', label: 'Salty taste', inferred: tasteInferred });
  if (taste === 'sour')          emojis.push({ emoji: '🍋', label: 'Sour taste', inferred: tasteInferred });

  if (emojis.length === 0 && !inStock) return null;

  return (
    <span className={`inline-flex gap-1 items-center ${className ?? ''}`}>
      {emojis.map(({ emoji, label, inferred }) => (
        <EmojiTip key={emoji} emoji={emoji} label={label} inferred={inferred} />
      ))}
      {inStock && <InventoryTip notes={inventoryNotes ?? ''} />}
    </span>
  );
}
