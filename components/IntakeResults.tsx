'use client';

import { useState } from 'react';
import { ArrowTopRightOnSquareIcon, ExclamationTriangleIcon, NoSymbolIcon, ShieldExclamationIcon } from '@heroicons/react/24/outline';
import type { ChartScore, IntakeResults as Results } from '@/lib/intake';

interface Props {
  results: Results;
  notes: string;
  onNotesChange: (notes: string) => void;
  onHerbSelect: (herbId: number) => void;
  onOpenFlowchart: (slug: string, nodeKey: string) => void;
}

const BRANCHES_SHOWN = 4;

function ChartCard({ chart, onOpenFlowchart }: { chart: ChartScore; onOpenFlowchart: Props['onOpenFlowchart'] }) {
  const [expanded, setExpanded] = useState(false);
  const top = chart.branches[0]?.score ?? 1;
  const shown = expanded ? chart.branches : chart.branches.slice(0, BRANCHES_SHOWN);
  return (
    <div className="rounded-lg border border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800 p-4">
      <div className="flex items-baseline justify-between gap-3 mb-2">
        <h4 className="font-semibold text-green-800 dark:text-green-300">{chart.title}</h4>
        <span className={`text-xs ${chart.screenedYes ? 'text-green-700 dark:text-green-400' : 'text-gray-400'}`}>
          {chart.screenedYes ? 'Marked yes in body systems' : 'Suggested by other answers'}
        </span>
      </div>
      <ul className="space-y-2">
        {shown.map((b) => (
          <li key={b.branch.edgeId} className="flex items-start gap-3">
            <div className="w-16 shrink-0 pt-1.5" title={`Evidence score ${b.score}`}>
              <div className="h-1.5 rounded-full bg-gray-100 dark:bg-gray-700 overflow-hidden">
                <div className="h-full bg-green-500" style={{ width: `${Math.max(12, (b.score / top) * 100)}%` }} />
              </div>
            </div>
            <div className="min-w-0 flex-1">
              {/* The answer, then where it leads (a pattern, or the next question) */}
              <div className="text-sm text-gray-800 dark:text-gray-100">
                {b.branch.label ?? b.branch.targetTitle}
                {b.branch.label && b.branch.label !== b.branch.targetTitle && (
                  <span className="text-gray-400"> → {b.branch.targetTitle}</span>
                )}
              </div>
              <div className="text-xs text-gray-500 dark:text-gray-400">{b.reasons.join(' · ')}</div>
            </div>
            <button
              type="button"
              onClick={() => onOpenFlowchart(chart.slug, b.branch.toKey)}
              className="shrink-0 flex items-center gap-1 text-xs font-medium text-indigo-700 dark:text-indigo-300 hover:text-indigo-900"
            >
              Open <ArrowTopRightOnSquareIcon className="w-3.5 h-3.5" />
            </button>
          </li>
        ))}
      </ul>
      {chart.branches.length > BRANCHES_SHOWN && (
        <button
          type="button"
          onClick={() => setExpanded((e) => !e)}
          className="mt-2 text-xs text-gray-500 hover:text-green-700"
        >
          {expanded ? 'Show fewer' : `Show ${chart.branches.length - BRANCHES_SHOWN} more`}
        </button>
      )}
    </div>
  );
}

export function IntakeResults({ results, notes, onNotesChange, onHerbSelect, onOpenFlowchart }: Props) {
  const { referrals, cautions, herbs, charts } = results;
  const avoid = herbs.filter((h) => h.severity === 'avoid');
  const caution = herbs.filter((h) => h.severity === 'caution');
  const empty = !referrals.length && !cautions.length && !herbs.length && !charts.length;

  return (
    <div className="space-y-6">
      {empty && (
        <p className="text-sm text-gray-500">Nothing to summarize yet. Answers from every part feed this page.</p>
      )}

      {referrals.length > 0 && (
        <section className="rounded-lg border border-red-300 bg-red-50 dark:bg-red-950/40 dark:border-red-800 p-4">
          <h3 className="flex items-center gap-2 font-semibold text-red-800 dark:text-red-300 mb-2">
            <ShieldExclamationIcon className="w-5 h-5" /> Refer out first
          </h3>
          <p className="text-sm text-red-800 dark:text-red-200 mb-2">
            Medical evaluation comes first. Offer to keep working alongside conventional care.
          </p>
          <ul className="space-y-1 text-sm text-red-900 dark:text-red-100 list-disc pl-5">
            {referrals.map(({ question, option }) => (
              <li key={option.id}>
                <span className="font-medium">{option.flagNote ?? option.label}</span>
                <span className="text-red-700 dark:text-red-300">: {question.prompt}</span>
              </li>
            ))}
          </ul>
        </section>
      )}

      {cautions.length > 0 && (
        <section className="rounded-lg border border-amber-300 bg-amber-50 dark:bg-amber-950/30 dark:border-amber-800 p-4">
          <h3 className="flex items-center gap-2 font-semibold text-amber-800 dark:text-amber-300 mb-2">
            <ExclamationTriangleIcon className="w-5 h-5" /> Cautions
          </h3>
          <ul className="space-y-1 text-sm text-amber-900 dark:text-amber-100 list-disc pl-5">
            {cautions.map(({ question, option }) => (
              <li key={option.id}>
                {question.answerType === 'yes_no' ? question.prompt : <>{question.prompt} <span className="font-medium">{option.label}</span></>}
                {option.flagNote && <span className="text-amber-700 dark:text-amber-300"> {option.flagNote}</span>}
              </li>
            ))}
          </ul>
        </section>
      )}

      {herbs.length > 0 && (
        <section>
          <h3 className="flex items-center gap-2 font-semibold text-gray-800 dark:text-gray-100 mb-2">
            <NoSymbolIcon className="w-5 h-5 text-red-600" /> Herbs flagged by these answers
          </h3>
          {[{ label: 'Avoid', items: avoid, cls: 'border-red-300 bg-red-50 text-red-800 hover:bg-red-100 dark:bg-red-950/40 dark:text-red-200 dark:border-red-800' },
            { label: 'Use with caution', items: caution, cls: 'border-amber-300 bg-amber-50 text-amber-800 hover:bg-amber-100 dark:bg-amber-950/30 dark:text-amber-200 dark:border-amber-800' }]
            .filter((g) => g.items.length)
            .map((g) => (
              <div key={g.label} className="mb-3">
                <div className="text-xs font-medium uppercase tracking-wide text-gray-500 mb-1.5">{g.label}</div>
                <div className="flex flex-wrap gap-1.5">
                  {g.items.map((h) => (
                    <button
                      key={h.herbId}
                      type="button"
                      onClick={() => onHerbSelect(h.herbId)}
                      title={h.reasons.join('\n')}
                      className={`px-2.5 py-1 rounded-full border text-sm ${g.cls}`}
                    >
                      {h.name}
                    </button>
                  ))}
                </div>
              </div>
            ))}
          <p className="text-xs text-gray-400">Hover an herb for the reason. Check the herb-drug interaction table for anything not listed here.</p>
        </section>
      )}

      {charts.length > 0 && (
        <section>
          <h3 className="font-semibold text-gray-800 dark:text-gray-100 mb-1">Where to start in the flowcharts</h3>
          <p className="text-xs text-gray-500 dark:text-gray-400 mb-3">
            Branches ranked by how many answers point to them. A follow-up answer counts 3; a clear constitution or medication answer 2; a leaning answer, tongue or pulse sign 1.
          </p>
          <div className="space-y-3">
            {charts.map((c) => <ChartCard key={c.slug} chart={c} onOpenFlowchart={onOpenFlowchart} />)}
          </div>
        </section>
      )}

      <section>
        <h3 className="font-semibold text-gray-800 dark:text-gray-100 mb-2">Practitioner notes</h3>
        <textarea
          value={notes}
          onChange={(e) => onNotesChange(e.target.value)}
          rows={5}
          placeholder="Impressions, plan, follow-up date..."
          className="w-full rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-800 px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500"
        />
      </section>
    </div>
  );
}
