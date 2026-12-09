'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import dynamic from 'next/dynamic';
import { ArrowLeftIcon, ArrowPathIcon, MapIcon, XMarkIcon } from '@heroicons/react/24/outline';
import {
  fetchFlowchart,
  fetchFlowchartList,
  jumpPath,
  pathToNode,
  type FlowchartData,
  type FlowchartSummary,
} from '@/lib/flowcharts';
import { FlowchartTextProvider } from './FlowchartText';
import { FlowchartWalkthrough } from './FlowchartWalkthrough';
import { FlowchartReference } from './FlowchartReference';

// React Flow is only loaded once the flowchart modal is used.
const FlowchartMap = dynamic(() => import('./FlowchartMap'), {
  ssr: false,
  loading: () => <div className="h-full flex items-center justify-center text-sm text-gray-400">Loading map…</div>,
});

type Tab = 'walk' | 'reference' | 'map';

function useIsDesktop() {
  const [isDesktop, setIsDesktop] = useState(false);
  useEffect(() => {
    const mq = window.matchMedia('(min-width: 1024px)');
    const update = () => setIsDesktop(mq.matches);
    update();
    mq.addEventListener('change', update);
    return () => mq.removeEventListener('change', update);
  }, []);
  return isDesktop;
}

function TabBar({
  tabs,
  active,
  onSelect,
  className = '',
}: {
  tabs: { key: Tab; label: string }[];
  active: Tab;
  onSelect: (t: Tab) => void;
  className?: string;
}) {
  return (
    <div className={`flex gap-1 px-4 pt-2 shrink-0 ${className}`}>
      {tabs.map((t) => (
        <button
          key={t.key}
          type="button"
          onClick={() => onSelect(t.key)}
          className={`px-3 py-1.5 text-sm font-medium border-b-2 ${
            active === t.key
              ? 'border-green-600 text-green-800 dark:text-green-300'
              : 'border-transparent text-gray-500 hover:text-green-700'
          }`}
        >
          {t.label}
        </button>
      ))}
    </div>
  );
}

// Ask the modal to open a flowchart at a given node. `nonce` makes repeat
// requests for the same node fire again.
export interface FlowchartTarget {
  slug: string;
  nodeKey: string;
  nonce: number;
}

interface Props {
  isOpen: boolean;
  onClose: () => void;
  onHerbSelect: (herbId: number) => void;
  target?: FlowchartTarget | null;
}

export function FlowchartModal({ isOpen, onClose, onHerbSelect, target }: Props) {
  const isDesktop = useIsDesktop();
  const [hasOpened, setHasOpened] = useState(false);
  const [list, setList] = useState<FlowchartSummary[]>([]);
  const [slug, setSlug] = useState<string | null>(null);
  const [data, setData] = useState<FlowchartData | null>(null);
  const [path, setPath] = useState<string[]>([]);
  const [tab, setTab] = useState<Tab>('walk');
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  // Node to jump to (or whole path to restore) once the requested flowchart finishes loading.
  const pendingNode = useRef<string | null>(null);
  const pendingPath = useRef<string[] | null>(null);

  // Where to go back to after following a link into another flowchart.
  const [returnTo, setReturnTo] = useState<{ slug: string; title: string; path: string[] } | null>(null);

  useEffect(() => {
    if (isOpen) setHasOpened(true);
  }, [isOpen]);

  // Load the list of flowcharts the first time the modal opens.
  useEffect(() => {
    if (!hasOpened || list.length) return;
    fetchFlowchartList()
      .then((l) => {
        setList(l);
        // Keep a slug already chosen by a target request.
        if (l.length) setSlug((s) => s ?? l[0].slug);
      })
      .catch((e) => setError(e.message ?? String(e)));
  }, [hasOpened, list.length]);

  // Open at a requested node (e.g. from an herb page).
  useEffect(() => {
    if (!target) return;
    setReturnTo(null);
    if (data && data.slug === target.slug) {
      setPath(pathToNode(data, target.nodeKey));
      setTab('walk');
    } else {
      pendingNode.current = target.nodeKey;
      setSlug(target.slug);
    }
    // Only react to new requests, not to data changes.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [target]);

  // Load the selected flowchart.
  useEffect(() => {
    if (!slug) return;
    let cancelled = false;
    setLoading(true);
    setError(null);
    fetchFlowchart(slug)
      .then((d) => {
        if (cancelled) return;
        const pending = pendingNode.current;
        const restore = pendingPath.current?.filter((k) => d.nodes.has(k));
        pendingNode.current = null;
        pendingPath.current = null;
        setData(d);
        if (restore?.length) setPath(restore);
        else setPath(pending && d.nodes.has(pending) ? pathToNode(d, pending) : [d.rootKey]);
        setTab('walk');
      })
      .catch((e) => !cancelled && setError(e.message ?? String(e)))
      .finally(() => !cancelled && setLoading(false));
    return () => { cancelled = true; };
  }, [slug]);

  const jump = useCallback((key: string) => {
    if (!data) return;
    setPath((p) => jumpPath(data, p, key));
    setTab('walk');
  }, [data]);

  // Follow a [[slug#nodeKey]] link in flowchart text.
  const openChart = useCallback((toSlug: string, nodeKey: string | null) => {
    if (!data) return;
    if (toSlug === data.slug) {
      if (nodeKey && data.nodes.has(nodeKey)) jump(nodeKey);
      return;
    }
    if (list.length && !list.some((f) => f.slug === toSlug)) return;
    setReturnTo({ slug: data.slug, title: data.title, path });
    pendingNode.current = nodeKey;
    setSlug(toSlug);
  }, [data, list, path, jump]);

  const goBackToChart = useCallback(() => {
    if (!returnTo) return;
    pendingPath.current = returnTo.path;
    setSlug(returnTo.slug);
    setReturnTo(null);
  }, [returnTo]);

  if (!hasOpened) return null;

  const showLeft = isDesktop || tab !== 'map';
  const showMap = isDesktop || tab === 'map';
  const leftTab: Tab = tab === 'map' ? 'walk' : tab;
  const tabs: { key: Tab; label: string; mobileOnly?: boolean }[] = [
    { key: 'walk', label: 'Walkthrough' },
    { key: 'map', label: 'Map', mobileOnly: true },
    { key: 'reference', label: 'Reference' },
  ];

  return (
    <div
      className={`fixed inset-0 z-40 bg-gray-50 dark:bg-gray-900 flex flex-col ${isOpen ? '' : 'hidden'}`}
      role="dialog"
      aria-modal="true"
      aria-label="Herb selection flowchart"
    >
      <div className="flex items-center gap-3 px-4 sm:px-6 py-3 border-b border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800 shrink-0">
        <MapIcon className="w-5 h-5 text-green-700 dark:text-green-400 shrink-0" />
        <div className="min-w-0 flex-1">
          {list.length > 1 ? (
            <select
              value={slug ?? ''}
              onChange={(e) => { setReturnTo(null); setSlug(e.target.value); }}
              className="max-w-full text-base sm:text-lg font-bold text-green-800 dark:text-green-300 bg-transparent border-none focus:ring-0 p-0 pr-6 cursor-pointer"
            >
              {list.map((f) => <option key={f.slug} value={f.slug}>{f.title}</option>)}
            </select>
          ) : (
            <h2 className="text-base sm:text-lg font-bold text-green-800 dark:text-green-300 truncate">
              {data?.title ?? 'Herb Selection Flowcharts'}
            </h2>
          )}
          {data?.source && <div className="text-xs text-gray-500 dark:text-gray-400 truncate">{data.source}</div>}
        </div>
        {returnTo && (
          <button
            type="button"
            onClick={goBackToChart}
            className="flex items-center gap-1 text-xs font-medium text-indigo-700 dark:text-indigo-300 hover:text-indigo-900 dark:hover:text-indigo-100 min-w-0"
            title={`Back to ${returnTo.title}`}
          >
            <ArrowLeftIcon className="w-4 h-4 shrink-0" />
            <span className="hidden sm:inline truncate max-w-[16rem]">Back to {returnTo.title.replace(/: Herb Selection$/, '')}</span>
            <span className="sm:hidden">Back</span>
          </button>
        )}
        {data && path.length > 1 && (
          <button
            type="button"
            onClick={() => setPath([data.rootKey])}
            className="flex items-center gap-1 text-xs text-gray-500 hover:text-red-600 dark:hover:text-red-400"
          >
            <ArrowPathIcon className="w-4 h-4" /> <span className="hidden sm:inline">Start over</span>
          </button>
        )}
        <button type="button" onClick={onClose} className="text-gray-400 hover:text-gray-700 dark:hover:text-gray-200" aria-label="Close">
          <XMarkIcon className="w-6 h-6" />
        </button>
      </div>

      {error && (
        <div className="m-4 p-3 rounded-lg bg-red-50 text-red-800 text-sm border border-red-200">Could not load flowchart: {error}</div>
      )}
      {!error && !loading && list.length === 0 && hasOpened && data === null && (
        <div className="m-4 text-sm text-gray-500">No flowcharts yet.</div>
      )}

      {data && (
        <FlowchartTextProvider terms={data.herbTerms} onHerbClick={onHerbSelect} onChartLink={openChart}>
          {!isDesktop && <TabBar tabs={tabs} active={tab} onSelect={setTab} className="bg-white dark:bg-gray-800 border-b border-gray-200 dark:border-gray-700" />}
          <div className="flex-1 min-h-0 flex">
            {showLeft && (
              <div className="w-full lg:w-[500px] lg:shrink-0 flex flex-col min-h-0 lg:border-r border-gray-200 dark:border-gray-700">
                {isDesktop && <TabBar tabs={tabs.filter((t) => !t.mobileOnly)} active={leftTab} onSelect={setTab} />}
                <div className="flex-1 overflow-y-auto px-4 py-4">
                  {leftTab === 'walk'
                    ? <FlowchartWalkthrough data={data} path={path} onPathChange={setPath} />
                    : <FlowchartReference data={data} onJump={jump} />}
                </div>
              </div>
            )}
            {showMap && (
              <div className="flex-1 min-w-0 bg-white dark:bg-gray-800">
                <FlowchartMap data={data} path={path} visible={isOpen && showMap} onJump={jump} />
              </div>
            )}
          </div>
        </FlowchartTextProvider>
      )}
    </div>
  );
}
