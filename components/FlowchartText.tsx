'use client';

import { createContext, useContext, useMemo, type ReactNode } from 'react';
import { ArrowRightCircleIcon } from '@heroicons/react/20/solid';
import type { FlowchartHerbTerm } from '@/lib/flowcharts';

// Shared by every flowchart component: turns herb names in text into links,
// and [[slug#nodeKey|Label]] into links to another flowchart.
interface FlowchartTextContextValue {
  linkify: (text: string, keyPrefix: string) => ReactNode[];
  onHerbClick: (herbId: number) => void;
  onChartLink?: (slug: string, nodeKey: string | null) => void;
}

const FlowchartTextContext = createContext<FlowchartTextContextValue>({
  linkify: (text) => [text],
  onHerbClick: () => {},
});

// [[slug]], [[slug|Label]], [[slug#nodeKey]], or [[slug#nodeKey|Label]]
const CHART_LINK_RE = /(\[\[[a-z0-9-]+(?:#[a-z0-9_]+)?(?:\|[^\]]+)?\]\])/g;

function parseChartLink(token: string) {
  const m = token.match(/^\[\[([a-z0-9-]+)(?:#([a-z0-9_]+))?(?:\|([^\]]+))?\]\]$/);
  if (!m) return null;
  return { slug: m[1], nodeKey: m[2] ?? null, label: m[3] ?? m[1] };
}

export function useFlowchartText() {
  return useContext(FlowchartTextContext);
}

function escapeRegExp(s: string) {
  return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

export function FlowchartTextProvider({
  terms,
  onHerbClick,
  onChartLink,
  children,
}: {
  terms: FlowchartHerbTerm[];
  onHerbClick: (herbId: number) => void;
  onChartLink?: (slug: string, nodeKey: string | null) => void;
  children: ReactNode;
}) {
  const value = useMemo<FlowchartTextContextValue>(() => {
    const byTerm = new Map(terms.map((t) => [t.term.toLowerCase(), t.herbId]));
    // Longest first, so "Baikal skullcap" wins over "skullcap".
    const sorted = [...byTerm.keys()].sort((a, b) => b.length - a.length);
    const re = sorted.length
      ? new RegExp(`(?<![\\w-])(${sorted.map(escapeRegExp).join('|')})(?![\\w-])`, 'gi')
      : null;

    const linkify = (text: string, keyPrefix: string): ReactNode[] => {
      if (!re) return [text];
      const out: ReactNode[] = [];
      let last = 0;
      for (const m of text.matchAll(re)) {
        const start = m.index ?? 0;
        if (start > last) out.push(text.slice(last, start));
        const herbId = byTerm.get(m[0].toLowerCase());
        out.push(
          herbId === undefined ? m[0] : (
            <button
              key={`${keyPrefix}-${start}`}
              type="button"
              onClick={(e) => { e.stopPropagation(); onHerbClick(herbId); }}
              className="text-green-700 dark:text-green-400 underline decoration-dotted underline-offset-2 hover:decoration-solid hover:text-green-900 dark:hover:text-green-300"
            >
              {m[0]}
            </button>
          )
        );
        last = start + m[0].length;
      }
      if (last < text.length) out.push(text.slice(last));
      return out;
    };
    return { linkify, onHerbClick, onChartLink };
  }, [terms, onHerbClick, onChartLink]);

  return <FlowchartTextContext.Provider value={value}>{children}</FlowchartTextContext.Provider>;
}

function ChartLink({ slug, nodeKey, label }: { slug: string; nodeKey: string | null; label: string }) {
  const { onChartLink } = useFlowchartText();
  if (!onChartLink) return <>{label}</>;
  return (
    <button
      type="button"
      onClick={(e) => { e.stopPropagation(); onChartLink(slug, nodeKey); }}
      className="inline-flex items-center gap-0.5 align-baseline rounded px-1 -mx-0.5 font-medium text-indigo-700 dark:text-indigo-300 bg-indigo-50 dark:bg-indigo-900/30 hover:bg-indigo-100 dark:hover:bg-indigo-900/60"
    >
      {label}
      <ArrowRightCircleIcon className="w-3.5 h-3.5 shrink-0" aria-hidden="true" />
    </button>
  );
}

// **bold** and *italic*, with herb names linked inside either.
function StyledText({ text, keyPrefix }: { text: string; keyPrefix: string }) {
  const { linkify } = useFlowchartText();
  const parts = text.split(/(\*\*[^*]+\*\*|\*[^*]+\*)/g);
  return (
    <>
      {parts.map((part, i) => {
        const k = `${keyPrefix}-${i}`;
        if (part.startsWith('**') && part.endsWith('**') && part.length > 4) {
          return <strong key={k} className="font-semibold">{linkify(part.slice(2, -2), k)}</strong>;
        }
        if (part.startsWith('*') && part.endsWith('*') && part.length > 2) {
          return <em key={k}>{linkify(part.slice(1, -1), k)}</em>;
        }
        return <span key={k}>{linkify(part, k)}</span>;
      })}
    </>
  );
}

// Inline: flowchart links, then **bold** / *italic* / herb names in the rest.
export function InlineText({ text, keyPrefix = 'i' }: { text: string; keyPrefix?: string }) {
  const parts = text.split(CHART_LINK_RE);
  return (
    <>
      {parts.map((part, i) => {
        const k = `${keyPrefix}-l${i}`;
        const link = i % 2 === 1 ? parseChartLink(part) : null;
        if (link) return <ChartLink key={k} {...link} />;
        return part ? <StyledText key={k} text={part} keyPrefix={k} /> : null;
      })}
    </>
  );
}

// Block: lines starting with "- " become a bullet list; other lines become paragraphs.
export function FlowchartText({ text, className = '' }: { text: string | null; className?: string }) {
  if (!text) return null;
  const blocks: { type: 'p' | 'ul'; lines: string[] }[] = [];
  for (const raw of text.split('\n')) {
    const line = raw.trim();
    if (!line) continue;
    const isItem = line.startsWith('- ');
    const content = isItem ? line.slice(2) : line;
    const last = blocks[blocks.length - 1];
    if (isItem && last?.type === 'ul') last.lines.push(content);
    else blocks.push({ type: isItem ? 'ul' : 'p', lines: [content] });
  }
  return (
    <div className={`space-y-2 text-sm leading-relaxed ${className}`}>
      {blocks.map((b, i) =>
        b.type === 'ul' ? (
          <ul key={i} className="list-disc pl-5 space-y-1">
            {b.lines.map((l, j) => <li key={j}><InlineText text={l} keyPrefix={`${i}-${j}`} /></li>)}
          </ul>
        ) : (
          <p key={i}><InlineText text={b.lines[0]} keyPrefix={`${i}`} /></p>
        )
      )}
    </div>
  );
}
