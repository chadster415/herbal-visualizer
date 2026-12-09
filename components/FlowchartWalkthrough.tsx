'use client';

import { useEffect, useRef, useState, type ReactNode } from 'react';
import {
  ChevronDownIcon,
  ChevronRightIcon,
  ExclamationTriangleIcon,
  EyeIcon,
  EyeSlashIcon,
  InformationCircleIcon,
  LightBulbIcon,
  ShieldExclamationIcon,
} from '@heroicons/react/24/outline';
import {
  FAMILY_STYLES,
  sectionLabel,
  type CalloutKind,
  type FlowchartCallout,
  type FlowchartData,
  type FlowchartEdge,
  type FlowchartNode,
} from '@/lib/flowcharts';
import { FlowchartText, InlineText, useFlowchartText } from './FlowchartText';

// ---------------------------------------------------------------------------
// Small building blocks
// ---------------------------------------------------------------------------

const CALLOUT_STYLES: Record<CalloutKind, { box: string; icon: typeof LightBulbIcon }> = {
  tip: { box: 'bg-teal-50 border-teal-400 text-teal-950 dark:bg-teal-950/40 dark:border-teal-600 dark:text-teal-50', icon: LightBulbIcon },
  note: { box: 'bg-slate-50 border-slate-300 text-slate-900 dark:bg-slate-800/60 dark:border-slate-600 dark:text-slate-100', icon: InformationCircleIcon },
  warning: { box: 'bg-amber-50 border-amber-400 text-amber-950 dark:bg-amber-950/40 dark:border-amber-600 dark:text-amber-50', icon: ExclamationTriangleIcon },
  danger: { box: 'bg-red-50 border-red-400 text-red-950 dark:bg-red-950/40 dark:border-red-600 dark:text-red-50', icon: ShieldExclamationIcon },
};

export function Callout({ callout, defaultOpen }: { callout: FlowchartCallout; defaultOpen: boolean }) {
  const [open, setOpen] = useState(defaultOpen);
  const { box, icon: Icon } = CALLOUT_STYLES[callout.kind];
  return (
    <div className={`rounded-lg border-l-4 border ${box}`}>
      <button
        type="button"
        onClick={() => setOpen((o) => !o)}
        className="w-full flex items-center gap-2 px-3 py-2 text-left text-sm font-semibold"
      >
        <Icon className="w-4 h-4 shrink-0" />
        <span className="flex-1"><InlineText text={callout.title} /></span>
        {open ? <ChevronDownIcon className="w-4 h-4 opacity-60" /> : <ChevronRightIcon className="w-4 h-4 opacity-60" />}
      </button>
      {open && <FlowchartText text={callout.body} className="px-3 pb-3" />}
    </div>
  );
}

function HerbChips({ node, compact = false }: { node: FlowchartNode; compact?: boolean }) {
  const { onHerbClick } = useFlowchartText();
  if (node.herbs.length === 0) return null;
  const chip = FAMILY_STYLES[node.family].chip;
  if (compact) {
    return (
      <div className="flex flex-wrap gap-1">
        {node.herbs.map((h) => (
          <button
            key={h.herbId}
            type="button"
            onClick={(e) => { e.stopPropagation(); onHerbClick(h.herbId); }}
            className={`px-2 py-0.5 rounded-full text-xs font-medium hover:ring-2 hover:ring-green-500 ${chip}`}
          >
            {h.name}
          </button>
        ))}
      </div>
    );
  }
  return (
    <ul className="space-y-1.5">
      {node.herbs.map((h) => (
        <li key={h.herbId} className="flex flex-wrap items-baseline gap-x-2">
          <button
            type="button"
            onClick={() => onHerbClick(h.herbId)}
            className={`px-2 py-0.5 rounded-full text-sm font-medium hover:ring-2 hover:ring-green-500 ${chip}`}
          >
            {h.name}
          </button>
          {h.note && <span className="text-xs text-gray-600 dark:text-gray-300">{h.note}</span>}
        </li>
      ))}
    </ul>
  );
}

function Signs({ edge, compact = false }: { edge: FlowchartEdge; compact?: boolean }) {
  if (!edge.signs && !edge.tongue && !edge.pulse) return null;
  const row = (label: string, value: string | null) =>
    value && (
      <div className="flex gap-2">
        <span className="w-12 shrink-0 text-[11px] uppercase tracking-wide text-gray-500 dark:text-gray-400 pt-px">{label}</span>
        <span>{value}</span>
      </div>
    );
  if (compact) {
    const bits = [edge.tongue && `Tongue: ${edge.tongue}`, edge.pulse && `Pulse: ${edge.pulse}`].filter(Boolean);
    return bits.length ? <div className="text-xs text-gray-500 dark:text-gray-400">{bits.join(' · ')}</div> : null;
  }
  return (
    <div className="mt-1 space-y-0.5 text-xs text-gray-700 dark:text-gray-300">
      {row('Signs', edge.signs)}
      {row('Tongue', edge.tongue)}
      {row('Pulse', edge.pulse)}
    </div>
  );
}

function KindBadge({ node }: { node: FlowchartNode }) {
  const text =
    node.kind === 'question' ? 'Question' :
    node.kind === 'referral' ? 'Refer' :
    node.kind === 'info' ? 'Check first' :
    node.kind === 'pattern' ? 'Pattern' : 'Start';
  return (
    <span className="text-[10px] uppercase tracking-wider font-semibold opacity-70">{text}</span>
  );
}

// What lies behind an answer, without committing to it.
function NodePreview({ data, node }: { data: FlowchartData; node: FlowchartNode }) {
  const next = data.outgoing.get(node.key) ?? [];
  return (
    <div className={`mt-2 rounded-md border p-3 space-y-2 ${FAMILY_STYLES[node.family].card}`}>
      <div className="flex items-center gap-2">
        <KindBadge node={node} />
        {node.sources && <span className="text-[11px] opacity-60">{node.sources}</span>}
      </div>
      <div className="font-semibold text-sm">{node.title}</div>
      <FlowchartText text={node.body} />
      <HerbChips node={node} compact />
      {next.length > 0 && (
        <div className="text-xs opacity-80">
          Then: {next.map((e) => e.label ?? data.nodes.get(e.to)?.title).join(' / ')}
        </div>
      )}
    </div>
  );
}

function OptionRow({
  data,
  edge,
  state,
  compact,
  onChoose,
}: {
  data: FlowchartData;
  edge: FlowchartEdge;
  state: 'chosen' | 'other' | 'open';
  compact: boolean;
  onChoose: () => void;
}) {
  const [peeking, setPeeking] = useState(false);
  const target = data.nodes.get(edge.to);
  if (!target) return null;
  const fam = FAMILY_STYLES[target.family];
  const stateClass =
    state === 'chosen' ? 'border-green-600 ring-2 ring-green-500/40 bg-green-50 dark:bg-green-950/30' :
    state === 'other' ? 'border-gray-200 dark:border-gray-700 opacity-60 hover:opacity-100' :
    'border-gray-300 dark:border-gray-600 hover:border-green-500 hover:bg-green-50/50 dark:hover:bg-green-950/20';
  return (
    <div className={`rounded-lg border bg-white dark:bg-gray-800 transition-all ${stateClass} ${edge.style === 'dashed' ? 'border-dashed' : ''}`}>
      <div className="flex items-start gap-2 p-2.5">
        <button type="button" onClick={onChoose} className="flex-1 text-left min-w-0">
          <div className="flex items-center gap-2">
            <span className={`w-2.5 h-2.5 rounded-full shrink-0 ${fam.dot}`} />
            <span className="text-sm font-medium text-gray-900 dark:text-gray-100">{edge.label ?? target.title}</span>
            {state === 'chosen' && <span className="text-[10px] uppercase tracking-wide text-green-700 dark:text-green-400 font-semibold">chosen</span>}
          </div>
          {!compact && edge.label && target.kind !== 'question' && (
            <div className="text-xs text-gray-500 dark:text-gray-400 mt-0.5 ml-[18px]">→ {target.title}</div>
          )}
          <div className="ml-[18px]">
            {compact ? <Signs edge={edge} compact /> : <Signs edge={edge} />}
          </div>
        </button>
        {state !== 'chosen' && (
          <button
            type="button"
            onClick={() => setPeeking((p) => !p)}
            className="shrink-0 p-1 rounded text-gray-400 hover:text-green-700 hover:bg-green-100 dark:hover:bg-gray-700"
            title={peeking ? 'Hide preview' : 'Peek at where this leads'}
            aria-label={peeking ? 'Hide preview' : 'Peek at where this leads'}
          >
            {peeking ? <EyeSlashIcon className="w-4 h-4" /> : <EyeIcon className="w-4 h-4" />}
          </button>
        )}
      </div>
      {peeking && state !== 'chosen' && (
        <div className="px-2.5 pb-2.5">
          <NodePreview data={data} node={target} />
          <button
            type="button"
            onClick={onChoose}
            className="mt-2 text-xs font-medium text-green-700 dark:text-green-400 hover:underline"
          >
            Go this way →
          </button>
        </div>
      )}
    </div>
  );
}

// Side-by-side comparison of the patterns that share this node's parent question.
function LookAlikes({
  data,
  parentKey,
  selfKey,
  onSwitch,
}: {
  data: FlowchartData;
  parentKey: string;
  selfKey: string;
  onSwitch: (key: string) => void;
}) {
  const edges = (data.outgoing.get(parentKey) ?? []).filter((e) => e.style === 'solid');
  if (edges.length < 2) return null;
  const parent = data.nodes.get(parentKey);
  const hasRow = (f: 'signs' | 'tongue' | 'pulse') => edges.some((e) => e[f]);
  const rows: { label: string; render: (e: FlowchartEdge) => ReactNode }[] = [
    ...(hasRow('signs') ? [{ label: 'Signs', render: (e: FlowchartEdge) => e.signs }] : []),
    ...(hasRow('tongue') ? [{ label: 'Tongue', render: (e: FlowchartEdge) => e.tongue }] : []),
    ...(hasRow('pulse') ? [{ label: 'Pulse', render: (e: FlowchartEdge) => e.pulse }] : []),
    {
      label: 'Herbs',
      render: (e: FlowchartEdge) => {
        const n = data.nodes.get(e.to);
        return n && n.herbs.length ? n.herbs.slice(0, 5).map((h) => h.name).join(', ') + (n.herbs.length > 5 ? '…' : '') : null;
      },
    },
  ];
  return (
    <div className="mt-4">
      <div className="text-xs font-semibold uppercase tracking-wide text-gray-500 dark:text-gray-400 mb-1.5">
        Could it be… <span className="normal-case font-normal">(other answers to “{parent?.title}”)</span>
      </div>
      <div className="overflow-x-auto rounded-lg border border-gray-200 dark:border-gray-700">
        <table className="text-xs border-collapse min-w-full">
          <thead>
            <tr>
              <th className="sticky left-0 bg-gray-50 dark:bg-gray-900 p-2" />
              {edges.map((e) => {
                const n = data.nodes.get(e.to)!;
                const isSelf = e.to === selfKey;
                return (
                  <th key={e.id} className={`p-2 text-left align-top min-w-[140px] ${isSelf ? 'bg-green-100 dark:bg-green-950/50' : 'bg-gray-50 dark:bg-gray-900'}`}>
                    <button
                      type="button"
                      disabled={isSelf}
                      onClick={() => onSwitch(e.to)}
                      className={`flex items-center gap-1.5 text-left font-semibold ${isSelf ? 'text-green-900 dark:text-green-200' : 'text-gray-800 dark:text-gray-100 hover:text-green-700 hover:underline'}`}
                    >
                      <span className={`w-2 h-2 rounded-full shrink-0 ${FAMILY_STYLES[n.family].dot}`} />
                      {n.title}
                    </button>
                    {isSelf && <div className="text-[10px] font-normal text-green-700 dark:text-green-400">current</div>}
                  </th>
                );
              })}
            </tr>
          </thead>
          <tbody>
            {rows.map((r) => (
              <tr key={r.label} className="border-t border-gray-200 dark:border-gray-700">
                <th className="sticky left-0 bg-gray-50 dark:bg-gray-900 p-2 text-left font-medium text-gray-500 dark:text-gray-400 align-top">{r.label}</th>
                {edges.map((e) => (
                  <td key={e.id} className={`p-2 align-top text-gray-700 dark:text-gray-200 ${e.to === selfKey ? 'bg-green-50 dark:bg-green-950/30' : ''}`}>
                    {r.render(e) ?? <span className="text-gray-300 dark:text-gray-600">-</span>}
                  </td>
                ))}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

// ---------------------------------------------------------------------------
// One step of the walk
// ---------------------------------------------------------------------------

function Step({
  data,
  node,
  index,
  path,
  isCurrent,
  showSectionHeader,
  onChoose,
  onSwitchSibling,
}: {
  data: FlowchartData;
  node: FlowchartNode;
  index: number;
  path: string[];
  isCurrent: boolean;
  showSectionHeader: boolean;
  onChoose: (fromIndex: number, to: string) => void;
  onSwitchSibling: (index: number, to: string) => void;
}) {
  const [expanded, setExpanded] = useState(false);
  const chosenNext = path[index + 1];
  const options = data.outgoing.get(node.key) ?? [];
  const fam = FAMILY_STYLES[node.family];
  const parentKey = index > 0 ? path[index - 1] : null;
  const parent = parentKey ? data.nodes.get(parentKey) : null;
  const callouts = showSectionHeader ? data.callouts.filter((c) => c.section === node.section) : [];
  const isOutcome = node.kind !== 'question';
  const showDetail = isCurrent || expanded || node.kind === 'question';

  return (
    <div>
      {showSectionHeader && node.section && (
        <div className="flex items-center gap-2 mt-2 mb-2">
          <span className={`w-2.5 h-2.5 rounded-full ${fam.dot}`} />
          <span className="text-xs font-bold uppercase tracking-wider text-gray-600 dark:text-gray-300">{sectionLabel(data, node.section)}</span>
          <span className="flex-1 border-t border-gray-200 dark:border-gray-700" />
        </div>
      )}

      <div className={`rounded-xl border-2 p-4 ${fam.card} ${isCurrent ? 'shadow-md ring-2 ring-green-500/30' : 'shadow-sm'} ${node.kind === 'referral' ? 'border-dashed' : ''}`}>
        <div className="flex items-start justify-between gap-2">
          <div className="min-w-0">
            <div className="flex items-center gap-2">
              <span className="text-[10px] uppercase tracking-wider font-bold opacity-80">Step {index + 1}</span>
              <span className="opacity-40">·</span>
              <KindBadge node={node} />
              {node.sources && <span className="text-[11px] opacity-60">{node.sources}</span>}
            </div>
            <h3 className={`font-bold ${isCurrent ? 'text-lg' : 'text-base'}`}>{node.title}</h3>
          </div>
          {isOutcome && !isCurrent && (
            <button
              type="button"
              onClick={() => setExpanded((x) => !x)}
              className="shrink-0 text-xs opacity-70 hover:opacity-100 underline"
            >
              {expanded ? 'Less' : 'More'}
            </button>
          )}
        </div>

        {showDetail && node.body && <FlowchartText text={node.body} className="mt-2" />}
        {showDetail && node.herbs.length > 0 && (
          <div className="mt-3">
            <div className="text-[11px] uppercase tracking-wide font-semibold opacity-70 mb-1.5">Herbs</div>
            <HerbChips node={node} />
          </div>
        )}
        {!showDetail && node.herbs.length > 0 && (
          <div className="mt-2"><HerbChips node={node} compact /></div>
        )}

        {isCurrent && isOutcome && parent?.kind === 'question' && (
          <LookAlikes data={data} parentKey={parent.key} selfKey={node.key} onSwitch={(k) => onSwitchSibling(index, k)} />
        )}
      </div>

      {/* Section notes: collapsed one-liners so they don't push the answers away */}
      {callouts.length > 0 && (
        <div className="mt-2 space-y-1.5">
          {callouts.map((c) => (
            <Callout key={c.title} callout={c} defaultOpen={false} />
          ))}
        </div>
      )}

      {options.length > 0 && (
        <div className="mt-2 ml-3 pl-3 border-l-2 border-gray-200 dark:border-gray-700 space-y-1.5">
          {isOutcome ? (
            <div className="text-[11px] uppercase tracking-wide text-gray-500 dark:text-gray-400 font-semibold pt-1">
              {options.every((o) => o.style === 'dashed') ? 'See also' : 'Continue'}
            </div>
          ) : isCurrent && !chosenNext && (
            <div className="text-xs font-semibold text-green-700 dark:text-green-400 pt-1">
              Choose the answer that fits →
            </div>
          )}
          {options.map((e) => (
            <OptionRow
              key={e.id}
              data={data}
              edge={e}
              state={chosenNext === e.to ? 'chosen' : chosenNext ? 'other' : 'open'}
              compact={!isCurrent}
              onChoose={() => onChoose(index, e.to)}
            />
          ))}
        </div>
      )}
    </div>
  );
}

// ---------------------------------------------------------------------------
// Walkthrough
// ---------------------------------------------------------------------------

export function FlowchartWalkthrough({
  data,
  path,
  onPathChange,
}: {
  data: FlowchartData;
  path: string[];
  onPathChange: (path: string[]) => void;
}) {
  const currentRef = useRef<HTMLDivElement>(null);
  const firstRender = useRef(true);
  const [aboutOpen, setAboutOpen] = useState(false);
  const introCallouts = data.callouts.filter((c) => c.section === 'intro');

  useEffect(() => {
    // Bring the current step to the top of the column whenever the walk changes.
    if (firstRender.current) { firstRender.current = false; return; }
    currentRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' });
  }, [path]);

  // The answer chosen at each step, for the trail at the top.
  const trail = path.slice(1).map((key, i) => {
    const edge = (data.outgoing.get(path[i]) ?? []).find((e) => e.to === key);
    return { index: i, label: edge?.label ?? data.nodes.get(key)?.title ?? key };
  });

  const choose = (fromIndex: number, to: string) => {
    onPathChange([...path.slice(0, fromIndex + 1), to]);
  };
  const switchSibling = (index: number, to: string) => {
    onPathChange([...path.slice(0, index), to]);
  };

  return (
    <div className="space-y-4">
      {/* Trail of answers so far; click one to return to that step */}
      {trail.length > 0 && (
        <div className="sticky top-0 z-10 -mx-4 -mt-4 px-4 py-2 bg-gray-50/95 dark:bg-gray-900/95 backdrop-blur border-b border-gray-200 dark:border-gray-700">
          <div className="flex flex-wrap items-center gap-1 text-xs">
            <span className="text-gray-400 mr-1">Your answers:</span>
            {trail.map((t, i) => (
              <span key={t.index} className="flex items-center gap-1">
                {i > 0 && <span className="text-gray-300">›</span>}
                <button
                  type="button"
                  onClick={() => onPathChange(path.slice(0, t.index + 1))}
                  className="px-1.5 py-0.5 rounded bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 text-gray-700 dark:text-gray-200 hover:border-green-500 hover:text-green-700"
                  title="Go back to this question"
                >
                  {t.label}
                </button>
              </span>
            ))}
          </div>
        </div>
      )}

      {/* About: intro, how to use, and general tips, all tucked into one row */}
      <div className="rounded-lg border border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800">
        <button
          type="button"
          onClick={() => setAboutOpen((o) => !o)}
          className="w-full flex items-center gap-2 px-3 py-2 text-left text-sm text-gray-600 dark:text-gray-300"
        >
          <InformationCircleIcon className="w-4 h-4 shrink-0" />
          <span className="flex-1">About this flowchart</span>
          {aboutOpen ? <ChevronDownIcon className="w-4 h-4 opacity-60" /> : <ChevronRightIcon className="w-4 h-4 opacity-60" />}
        </button>
        {aboutOpen && (
          <div className="px-3 pb-3 space-y-2">
            {data.intro && <p className="text-sm text-gray-600 dark:text-gray-300"><InlineText text={data.intro} keyPrefix="intro" /></p>}
            {data.howToUse && <FlowchartText text={data.howToUse} className="text-gray-700 dark:text-gray-200" />}
            {introCallouts.map((c) => <Callout key={c.title} callout={c} defaultOpen />)}
          </div>
        )}
      </div>

      {path.map((key, i) => {
        const node = data.nodes.get(key);
        if (!node) return null;
        const prevSection = i > 0 ? data.nodes.get(path[i - 1])?.section : undefined;
        const isCurrent = i === path.length - 1;
        return (
          <div key={`${i}-${key}`} ref={isCurrent ? currentRef : undefined} className="scroll-mt-16">
            <Step
              data={data}
              node={node}
              index={i}
              path={path}
              isCurrent={isCurrent}
              showSectionHeader={node.section !== prevSection}
              onChoose={choose}
              onSwitchSibling={switchSibling}
            />
          </div>
        );
      })}

      {path.length > 1 && (
        <div className="pt-2 text-center">
          <button
            type="button"
            onClick={() => onPathChange([data.rootKey])}
            className="text-xs text-gray-500 hover:text-red-600 underline"
          >
            Start over
          </button>
        </div>
      )}

      {/* Room below the last step so the current step can always scroll to the top */}
      <div aria-hidden="true" className="h-[60vh]" />
    </div>
  );
}
