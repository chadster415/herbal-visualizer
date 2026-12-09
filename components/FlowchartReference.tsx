'use client';

import { useState } from 'react';
import { ChevronDownIcon, ChevronRightIcon } from '@heroicons/react/24/outline';
import { FAMILY_STYLES, type FlowchartData, type FlowchartSection } from '@/lib/flowcharts';
import { FlowchartText, InlineText } from './FlowchartText';

function SectionBlock({
  data,
  section,
  defaultOpen,
  onJump,
}: {
  data: FlowchartData;
  section: FlowchartSection;
  defaultOpen: boolean;
  onJump: (key: string) => void;
}) {
  const [open, setOpen] = useState(defaultOpen);
  const linkCol = section.table?.rows.some((r) => r.node_keys?.length) ?? false;
  return (
    <div className="rounded-lg border border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800">
      <button
        type="button"
        onClick={() => setOpen((o) => !o)}
        className="w-full flex items-center gap-2 px-3 py-2.5 text-left"
      >
        {open ? <ChevronDownIcon className="w-4 h-4 text-gray-400" /> : <ChevronRightIcon className="w-4 h-4 text-gray-400" />}
        <span className="font-semibold text-sm text-gray-900 dark:text-gray-100">{section.title}</span>
      </button>
      {open && (
        <div className="px-3 pb-3 space-y-2 text-gray-800 dark:text-gray-200">
          {section.intro && <FlowchartText text={section.intro} className="text-gray-600 dark:text-gray-300" />}
          {section.body && <FlowchartText text={section.body} />}
          {section.table && (
            <div className="overflow-x-auto rounded-md border border-gray-200 dark:border-gray-700">
              <table className="w-full text-xs border-collapse">
                <thead className="bg-gray-50 dark:bg-gray-900">
                  <tr>
                    {section.table.columns.map((c) => (
                      <th key={c} className="p-2 text-left font-semibold text-gray-600 dark:text-gray-300">{c}</th>
                    ))}
                    {linkCol && <th className="p-2 text-left font-semibold text-gray-600 dark:text-gray-300">Go to</th>}
                  </tr>
                </thead>
                <tbody>
                  {section.table.rows.map((r, i) => (
                    <tr key={i} className="border-t border-gray-200 dark:border-gray-700 align-top">
                      {r.cells.map((cell, j) => (
                        <td key={j} className="p-2"><InlineText text={cell} keyPrefix={`${i}-${j}`} /></td>
                      ))}
                      {linkCol && (
                        <td className="p-2">
                          <div className="flex flex-wrap gap-1">
                            {(r.node_keys ?? []).map((k) => {
                              const n = data.nodes.get(k);
                              if (!n) return null;
                              return (
                                <button
                                  key={k}
                                  type="button"
                                  onClick={() => onJump(k)}
                                  className={`px-1.5 py-0.5 rounded text-[11px] font-medium whitespace-nowrap hover:ring-2 hover:ring-green-500 ${FAMILY_STYLES[n.family].chip}`}
                                >
                                  {n.title}
                                </button>
                              );
                            })}
                          </div>
                        </td>
                      )}
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
          {section.footer && <FlowchartText text={section.footer} className="text-gray-600 dark:text-gray-300" />}
        </div>
      )}
    </div>
  );
}

export function FlowchartReference({ data, onJump }: { data: FlowchartData; onJump: (key: string) => void }) {
  const groups: { name: string; sections: FlowchartSection[] }[] = [];
  for (const s of data.sections) {
    const g = groups.find((x) => x.name === s.groupName);
    if (g) g.sections.push(s);
    else groups.push({ name: s.groupName, sections: [s] });
  }
  if (groups.length === 0) {
    return <p className="text-sm text-gray-500">No reference material for this flowchart.</p>;
  }
  return (
    <div className="space-y-5">
      {groups.map((g, gi) => (
        <div key={g.name} className="space-y-2">
          <div className="text-xs font-bold uppercase tracking-wider text-gray-500 dark:text-gray-400">{g.name}</div>
          {g.sections.map((s, si) => (
            <SectionBlock key={s.slug} data={data} section={s} defaultOpen={gi === 0 && si === 0} onJump={onJump} />
          ))}
        </div>
      ))}
    </div>
  );
}
