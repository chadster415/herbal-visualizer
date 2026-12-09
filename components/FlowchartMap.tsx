'use client';

import { memo, useEffect, useMemo, useRef, useState, type RefObject } from 'react';
import {
  Background,
  Controls,
  Handle,
  MarkerType,
  MiniMap,
  Panel,
  Position,
  ReactFlow,
  ReactFlowProvider,
  useReactFlow,
  type Edge,
  type Node,
  type NodeProps,
} from '@xyflow/react';
import dagre from '@dagrejs/dagre';
// React Flow's stylesheet is imported in app/layout.tsx: CSS imported inside this
// lazily loaded (next/dynamic) module isn't reliably injected.
import { FAMILY_STYLES, familyLabel, type FlowchartData, type FlowchartFamily, type FlowchartNode } from '@/lib/flowcharts';

const NODE_W = 180;
const NODE_H = 60;
const LABEL_MAX = 30;

// LR = tree grows to the right, siblings stack vertically (tall and narrow).
// TB = classic top-down tree (wide).
type Direction = 'LR' | 'TB';

type MapNodeData = {
  node: FlowchartNode;
  state: 'current' | 'path' | 'off';
  dir: Direction;
};
type MapNode = Node<MapNodeData, 'flow'>;

const FlowNode = memo(function FlowNode({ data }: NodeProps<MapNode>) {
  const { node, state, dir } = data;
  const fam = FAMILY_STYLES[node.family];
  const stateClass =
    state === 'current' ? 'ring-4 ring-green-600 ring-offset-2 opacity-100 shadow-lg' :
    state === 'path' ? 'ring-2 ring-green-500 opacity-100' :
    'opacity-45 hover:opacity-100';
  const shape =
    node.kind === 'question' ? 'rounded-full px-4' :
    node.kind === 'referral' ? 'rounded-md border-dashed' :
    'rounded-md';
  return (
    <div
      style={{ width: NODE_W, height: NODE_H }}
      className={`flex flex-col justify-center border-2 px-2.5 cursor-pointer transition-all ${fam.card} ${shape} ${stateClass}`}
      title={node.title}
    >
      <Handle type="target" position={dir === 'LR' ? Position.Left : Position.Top} className="!opacity-0 !pointer-events-none" />
      <div className="text-[9px] uppercase tracking-wider opacity-60 text-center leading-none mb-0.5">
        {node.kind === 'question' ? 'question' : node.kind === 'pattern' ? `pattern${node.herbs.length ? ` · ${node.herbs.length} herbs` : ''}` : node.kind}
      </div>
      <div className="text-[11px] font-semibold leading-tight text-center line-clamp-2">{node.title}</div>
      <Handle type="source" position={dir === 'LR' ? Position.Right : Position.Bottom} className="!opacity-0 !pointer-events-none" />
    </div>
  );
});

const nodeTypes = { flow: FlowNode };

// Layout is computed from solid edges only, so cross-links don't distort the tree.
function layout(data: FlowchartData, dir: Direction): Map<string, { x: number; y: number }> {
  const g = new dagre.graphlib.Graph();
  g.setGraph(
    dir === 'LR'
      // Wide rank gap leaves room for the answer labels on the horizontal edges.
      ? { rankdir: 'LR', nodesep: 14, ranksep: 150, marginx: 20, marginy: 20 }
      : { rankdir: 'TB', nodesep: 24, ranksep: 70, marginx: 20, marginy: 20 }
  );
  g.setDefaultEdgeLabel(() => ({}));
  for (const key of data.nodes.keys()) g.setNode(key, { width: NODE_W, height: NODE_H });
  for (const e of data.edges) if (e.style === 'solid') g.setEdge(e.from, e.to);
  dagre.layout(g);
  const pos = new Map<string, { x: number; y: number }>();
  for (const key of data.nodes.keys()) {
    const n = g.node(key) as { x: number; y: number } | undefined;
    if (n) pos.set(key, { x: n.x - NODE_W / 2, y: n.y - NODE_H / 2 });
  }
  return pos;
}

function MapInner({
  data,
  path,
  visible,
  onJump,
  containerRef,
}: {
  data: FlowchartData;
  path: string[];
  visible: boolean;
  onJump: (key: string) => void;
  containerRef: RefObject<HTMLDivElement | null>;
}) {
  const { setCenter, setViewport, getZoom } = useReactFlow();
  const [dir, setDir] = useState<Direction>('LR');
  const [keyOpen, setKeyOpen] = useState(false);
  const positions = useMemo(() => layout(data, dir), [data, dir]);
  const current = path[path.length - 1];

  const nodes = useMemo<MapNode[]>(() => {
    const onPath = new Set(path);
    return [...data.nodes.values()].map((n) => ({
      id: n.key,
      type: 'flow',
      position: positions.get(n.key) ?? { x: 0, y: 0 },
      data: { node: n, state: n.key === current ? 'current' : onPath.has(n.key) ? 'path' : 'off', dir },
      draggable: false,
      connectable: false,
    }));
  }, [data, positions, path, current, dir]);

  const edges = useMemo<Edge[]>(() => {
    const pathEdges = new Set(path.slice(1).map((k, i) => `${path[i]}->${k}`));
    return data.edges.map((e) => {
      const active = pathEdges.has(`${e.from}->${e.to}`);
      return {
        id: String(e.id),
        source: e.from,
        target: e.to,
        type: 'smoothstep',
        label: e.label ? (e.label.length > LABEL_MAX ? `${e.label.slice(0, LABEL_MAX - 1)}…` : e.label) : undefined,
        animated: active,
        style: {
          stroke: active ? '#15803d' : '#a8a29e',
          strokeWidth: active ? 2.5 : 1.25,
          strokeDasharray: e.style === 'dashed' ? '5 4' : undefined,
          opacity: active ? 1 : 0.7,
        },
        labelStyle: { fontSize: 10, fill: active ? '#14532d' : '#57534e', fontWeight: active ? 600 : 400 },
        labelBgStyle: { fill: '#ffffff', fillOpacity: 0.9 },
        labelBgPadding: [4, 2] as [number, number],
        labelBgBorderRadius: 4,
        markerEnd: { type: MarkerType.ArrowClosed, color: active ? '#15803d' : '#a8a29e', width: 14, height: 14 },
        zIndex: active ? 1 : 0,
      };
    });
  }, [data, path]);

  // Start on the current step at a readable zoom, with room to see where it
  // leads: near the left edge in the vertical layout, near the top in the wide one.
  // Runs when the map first becomes visible and when the layout changes.
  const fitted = useRef(false);
  const fittedDir = useRef<Direction | null>(null);
  useEffect(() => {
    if (!visible) return;
    if (fitted.current && fittedDir.current === dir) return;
    fitted.current = true;
    fittedDir.current = dir;
    requestAnimationFrame(() => {
      const paneW = containerRef.current?.clientWidth ?? 1000;
      const paneH = containerRef.current?.clientHeight ?? 800;
      const p = positions.get(current) ?? { x: 0, y: 0 };
      const zoom = 0.8;
      const cx = p.x + NODE_W / 2;
      const cy = p.y + NODE_H / 2;
      const anchorX = dir === 'LR' ? Math.min(paneW * 0.25, 260) : paneW / 2;
      const anchorY = dir === 'LR' ? paneH / 2 : Math.min(paneH * 0.2, 160);
      setViewport({ x: anchorX - cx * zoom, y: anchorY - cy * zoom, zoom }, { duration: 300 });
    });
    // `current` is read once here; following the walk is handled below.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [visible, dir, positions, setViewport, containerRef]);

  // Follow the walkthrough: center on the current node when it changes.
  const lastCentered = useRef<string | null>(null);
  useEffect(() => {
    if (!visible || !fitted.current) return;
    if (lastCentered.current === null) { lastCentered.current = current; return; }
    if (lastCentered.current === current) return;
    lastCentered.current = current;
    const p = positions.get(current);
    if (p) setCenter(p.x + NODE_W / 2, p.y + NODE_H / 2, { zoom: Math.max(getZoom(), 0.85), duration: 400 });
  }, [current, visible, positions, setCenter, getZoom]);

  const families = useMemo(() => {
    const seen = new Set<FlowchartFamily>();
    for (const n of data.nodes.values()) seen.add(n.family);
    return [...seen];
  }, [data]);

  return (
    <ReactFlow
      nodes={nodes}
      edges={edges}
      nodeTypes={nodeTypes}
      onNodeClick={(_, n) => onJump(n.id)}
      nodesDraggable={false}
      nodesConnectable={false}
      elementsSelectable={false}
      minZoom={0.1}
      maxZoom={2}
      panOnScroll
      zoomOnScroll={false}
      proOptions={{ hideAttribution: true }}
    >
      <Background gap={20} size={1} />
      <Controls showInteractive={false} />
      <MiniMap
        pannable
        zoomable
        nodeColor={(n) => FAMILY_STYLES[(n.data as MapNodeData).node.family].hex}
        nodeStrokeColor={(n) => ((n.data as MapNodeData).state === 'off' ? 'transparent' : '#15803d')}
        nodeStrokeWidth={6}
      />
      <Panel position="top-left">
        <div className="bg-white/90 dark:bg-gray-800/90 rounded-lg border border-gray-200 dark:border-gray-700 px-2 py-1.5 text-[11px] text-gray-700 dark:text-gray-200 shadow-sm w-[170px]">
          <button
            type="button"
            onClick={() => setKeyOpen((o) => !o)}
            className="w-full flex items-center justify-between gap-2 font-medium text-gray-600 dark:text-gray-300 hover:text-green-700"
          >
            <span className="flex items-center gap-1">
              {families.slice(0, 5).map((f) => (
                <span key={f} className={`w-2 h-2 rounded-full ${FAMILY_STYLES[f].dot}`} />
              ))}
              <span className="ml-1">Key</span>
            </span>
            <span className="opacity-60">{keyOpen ? '▾' : '▸'}</span>
          </button>
          {keyOpen && (
            <div className="mt-1.5 space-y-1">
              {families.map((f) => (
                <div key={f} className="flex items-center gap-1.5">
                  <span className={`w-2.5 h-2.5 rounded-full ${FAMILY_STYLES[f].dot}`} />
                  {familyLabel(data, f)}
                </div>
              ))}
              <div className="pt-1 mt-1 border-t border-gray-200 dark:border-gray-700 text-gray-500 dark:text-gray-400 space-y-0.5">
                <div>Click any box to go there</div>
                <div>Scroll to move; pinch or +/- to zoom</div>
              </div>
            </div>
          )}
          <div className="pt-1.5 mt-1.5 border-t border-gray-200 dark:border-gray-700 flex gap-1">
            {(['LR', 'TB'] as const).map((d) => (
              <button
                key={d}
                type="button"
                onClick={() => setDir(d)}
                className={`flex-1 px-1.5 py-0.5 rounded text-[11px] font-medium ${
                  dir === d
                    ? 'bg-green-600 text-white'
                    : 'bg-gray-100 text-gray-600 hover:bg-green-100 dark:bg-gray-700 dark:text-gray-200'
                }`}
              >
                {d === 'LR' ? 'Vertical' : 'Wide'}
              </button>
            ))}
          </div>
        </div>
      </Panel>
    </ReactFlow>
  );
}

export default function FlowchartMap(props: {
  data: FlowchartData;
  path: string[];
  visible: boolean;
  onJump: (key: string) => void;
}) {
  const containerRef = useRef<HTMLDivElement>(null);
  return (
    <div ref={containerRef} className="w-full h-full">
      <ReactFlowProvider>
        <MapInner {...props} containerRef={containerRef} />
      </ReactFlowProvider>
    </div>
  );
}
