'use client';

import { Fragment, useEffect, useMemo, useRef, useState } from 'react';
import {
  ArrowLeftIcon,
  ArrowRightIcon,
  ClipboardDocumentCheckIcon,
  DocumentPlusIcon,
  MapIcon,
  ShieldExclamationIcon,
  TrashIcon,
  XMarkIcon,
} from '@heroicons/react/24/outline';
import {
  computeResults,
  deleteSavedIntake,
  fetchIntakeBank,
  isAnswered,
  listSavedIntakes,
  loadSavedIntake,
  saveIntake,
  shortChartTitle,
  todayIso,
  visibleQuestionIds,
  type Answer,
  type Answers,
  type IntakeBank,
  type IntakeHerbFlag,
  type IntakeMeta,
  type IntakeOption,
  type IntakeQuestion,
  type SavedIntakeSummary,
} from '@/lib/intake';
import { IntakeResults } from './IntakeResults';

const RESULTS = 'results';

interface Props {
  isOpen: boolean;
  onClose: () => void;
  isLoggedIn: boolean;
  onHerbSelect: (herbId: number) => void;
  onOpenFlowchart: (slug: string, nodeKey: string) => void;
}

const blankMeta = (): IntakeMeta => ({ id: null, clientLabel: '', visitDate: todayIso(), notes: '' });

// **bold** only; section intros use nothing else.
function Inline({ text }: { text: string }) {
  const parts = text.split(/\*\*(.+?)\*\*/g);
  return <>{parts.map((p, i) => (i % 2 ? <strong key={i}>{p}</strong> : <Fragment key={i}>{p}</Fragment>))}</>;
}

function pillClass(selected: boolean, danger = false) {
  if (selected) {
    return danger
      ? 'bg-red-600 text-white border-red-600'
      : 'bg-green-600 text-white border-green-600';
  }
  return 'bg-white dark:bg-gray-800 text-gray-700 dark:text-gray-200 border-gray-300 dark:border-gray-600 hover:border-green-500';
}

function HintLine({ option }: { option: IntakeOption }) {
  const h = option.hint;
  const bits = [
    h?.signs,
    h?.tongue ? `Tongue: ${h.tongue}` : null,
    h?.pulse ? `Pulse: ${h.pulse}` : null,
    option.guidance,
  ].filter(Boolean);
  if (!bits.length) return null;
  return <span className="block text-xs opacity-80 mt-0.5">{bits.join(' · ')}</span>;
}

function QuestionCard({
  q,
  answer,
  herbFlags,
  onToggle,
  onText,
  onNumber,
}: {
  q: IntakeQuestion;
  answer: Answer | undefined;
  herbFlags: Map<number, IntakeHerbFlag[]>;
  onToggle: (q: IntakeQuestion, optionId: number) => void;
  onText: (q: IntakeQuestion, text: string) => void;
  onNumber: (q: IntakeQuestion, value: number | null) => void;
}) {
  const chosen = new Set(answer?.optionIds ?? []);
  const chosenOptions = q.options.filter((o) => chosen.has(o.id));
  const refer = chosenOptions.filter((o) => o.flag === 'refer');
  const caution = chosenOptions.filter((o) => o.flag === 'caution' && o.flagNote);
  const flagged = chosenOptions.flatMap((o) => herbFlags.get(o.id) ?? []);
  const listStyle = q.generated || q.options.some((o) => o.hint || o.guidance);

  let control: React.ReactNode = null;
  if (q.answerType === 'text') {
    control = (
      <textarea
        value={answer?.text ?? ''}
        onChange={(e) => onText(q, e.target.value)}
        rows={2}
        className="w-full rounded-md border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-800 px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-green-500"
      />
    );
  } else if (q.answerType === 'number') {
    control = (
      <input
        type="number"
        inputMode="decimal"
        value={answer?.number ?? ''}
        onChange={(e) => onNumber(q, e.target.value === '' ? null : Number(e.target.value))}
        className="w-32 rounded-md border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-800 px-3 py-1.5 text-sm focus:outline-none focus:ring-2 focus:ring-green-500"
      />
    );
  } else if (q.answerType === 'scale') {
    control = (
      <div className="grid grid-cols-5 gap-1">
        {q.options.map((o) => (
          <button
            key={o.id}
            type="button"
            onClick={() => onToggle(q, o.id)}
            className={`px-1 py-2 rounded-md border text-xs leading-tight ${pillClass(chosen.has(o.id))}`}
          >
            {o.label}
          </button>
        ))}
      </div>
    );
  } else if (listStyle) {
    control = (
      <div className="flex flex-col gap-1.5">
        {q.options.map((o) => (
          <button
            key={o.id}
            type="button"
            onClick={() => onToggle(q, o.id)}
            className={`text-left px-3 py-2 rounded-md border text-sm ${pillClass(chosen.has(o.id), o.flag === 'refer')}`}
          >
            <span className="font-medium">{o.label}</span>
            {o.flag && !chosen.has(o.id) && (
              <span className={`ml-2 text-xs ${o.flag === 'refer' ? 'text-red-600' : 'text-amber-600'}`}>
                {o.flag === 'refer' ? 'refer out' : 'safety'}
              </span>
            )}
            <HintLine option={o} />
          </button>
        ))}
      </div>
    );
  } else {
    control = (
      <div className="flex flex-wrap gap-1.5">
        {q.options.map((o) => (
          <button
            key={o.id}
            type="button"
            onClick={() => onToggle(q, o.id)}
            className={`px-3 py-1.5 rounded-full border text-sm ${pillClass(chosen.has(o.id), o.flag === 'refer')}`}
          >
            {o.label}
          </button>
        ))}
      </div>
    );
  }

  return (
    <div className={`rounded-lg border p-4 bg-white dark:bg-gray-800 ${refer.length ? 'border-red-300 dark:border-red-800' : 'border-gray-200 dark:border-gray-700'}`}>
      <div className="font-medium text-gray-900 dark:text-gray-100">
        {q.prompt}
        {q.answerType === 'multi' && <span className="ml-2 text-xs font-normal text-gray-400">choose any</span>}
      </div>
      {q.guidance && <p className="text-xs text-gray-500 dark:text-gray-400 mt-0.5">{q.guidance}</p>}
      <div className="mt-3">{control}</div>
      {refer.map((o) => (
        <div key={o.id} className="mt-3 flex gap-2 rounded-md bg-red-50 dark:bg-red-950/40 px-3 py-2 text-sm text-red-800 dark:text-red-200">
          <ShieldExclamationIcon className="w-5 h-5 shrink-0" />
          <span><strong>Refer out first.</strong> {o.flagNote}</span>
        </div>
      ))}
      {caution.map((o) => (
        <div key={o.id} className="mt-3 rounded-md bg-amber-50 dark:bg-amber-950/30 px-3 py-2 text-sm text-amber-800 dark:text-amber-200">
          {o.flagNote}
        </div>
      ))}
      {flagged.length > 0 && (
        <div className="mt-3 text-xs text-gray-600 dark:text-gray-300">
          <span className="font-medium">Flags: </span>
          {flagged.map((f, i) => (
            <span key={`${f.herbId}-${i}`} className={f.severity === 'avoid' ? 'text-red-700 dark:text-red-300' : 'text-amber-700 dark:text-amber-300'}>
              {i > 0 && ', '}{f.name} ({f.severity})
            </span>
          ))}
        </div>
      )}
    </div>
  );
}

export function IntakeModal({ isOpen, onClose, isLoggedIn, onHerbSelect, onOpenFlowchart }: Props) {
  const [hasOpened, setHasOpened] = useState(false);
  const [bank, setBank] = useState<IntakeBank | null>(null);
  const [loadError, setLoadError] = useState<string | null>(null);
  const [step, setStep] = useState<string>('safety');
  const [answers, setAnswers] = useState<Answers>({});
  const [meta, setMeta] = useState<IntakeMeta>(blankMeta);
  const [dirty, setDirty] = useState(false);
  const [saved, setSaved] = useState<SavedIntakeSummary[]>([]);
  const [busy, setBusy] = useState(false);
  const [status, setStatus] = useState<{ kind: 'ok' | 'error'; text: string } | null>(null);

  useEffect(() => {
    if (isOpen) setHasOpened(true);
  }, [isOpen]);

  useEffect(() => {
    if (!hasOpened || bank) return;
    fetchIntakeBank()
      .then((b) => {
        setBank(b);
        if (b.sections.length) setStep((s) => (b.sections.some((x) => x.key === s) ? s : b.sections[0].key));
      })
      .catch((e) => setLoadError(e.message ?? String(e)));
  }, [hasOpened, bank]);

  const refreshSaved = () => {
    listSavedIntakes().then(setSaved).catch((e) => setStatus({ kind: 'error', text: e.message }));
  };
  useEffect(() => {
    if (hasOpened && isLoggedIn) refreshSaved();
    if (!isLoggedIn) setSaved([]);
  }, [hasOpened, isLoggedIn]);

  // Clear the status line after a few seconds.
  useEffect(() => {
    if (!status || status.kind === 'error') return;
    const t = setTimeout(() => setStatus(null), 3000);
    return () => clearTimeout(t);
  }, [status]);

  // Each part starts at the top.
  const mainRef = useRef<HTMLElement>(null);
  useEffect(() => {
    mainRef.current?.scrollTo({ top: 0 });
  }, [step]);

  const visible = useMemo(() => (bank ? visibleQuestionIds(bank, answers) : new Set<number>()), [bank, answers]);
  const results = useMemo(() => (bank ? computeResults(bank, answers) : null), [bank, answers]);

  const update = (qid: number, fn: (a: Answer) => Answer) => {
    setAnswers((prev) => ({ ...prev, [qid]: fn(prev[qid] ?? { optionIds: [] }) }));
    setDirty(true);
  };
  const toggle = (q: IntakeQuestion, optionId: number) =>
    update(q.id, (a) => {
      const has = a.optionIds.includes(optionId);
      if (q.answerType === 'multi') {
        return { ...a, optionIds: has ? a.optionIds.filter((x) => x !== optionId) : [...a.optionIds, optionId] };
      }
      return { ...a, optionIds: has ? [] : [optionId] };
    });
  const setText = (q: IntakeQuestion, text: string) => update(q.id, (a) => ({ ...a, text }));
  const setNumber = (q: IntakeQuestion, value: number | null) => update(q.id, (a) => ({ ...a, number: value }));
  const setMetaField = <K extends keyof IntakeMeta>(key: K, value: IntakeMeta[K]) => {
    setMeta((m) => ({ ...m, [key]: value }));
    setDirty(true);
  };

  const confirmDiscard = () => !dirty || window.confirm('Discard unsaved changes to this intake?');

  const startNew = (skipConfirm = false) => {
    if (!skipConfirm && !confirmDiscard()) return;
    setAnswers({});
    setMeta(blankMeta());
    setDirty(false);
    setStep(bank?.sections[0]?.key ?? 'safety');
  };

  const openSaved = async (id: number) => {
    if (!confirmDiscard()) return;
    setBusy(true);
    try {
      const loaded = await loadSavedIntake(id);
      setAnswers(loaded.answers);
      setMeta(loaded.meta);
      setDirty(false);
      setStep(RESULTS);
    } catch (e) {
      setStatus({ kind: 'error', text: (e as Error).message });
    } finally {
      setBusy(false);
    }
  };

  const save = async () => {
    setBusy(true);
    try {
      const id = await saveIntake(meta, answers);
      setMeta((m) => ({ ...m, id }));
      setDirty(false);
      setStatus({ kind: 'ok', text: 'Saved' });
      refreshSaved();
    } catch (e) {
      setStatus({ kind: 'error', text: (e as Error).message });
    } finally {
      setBusy(false);
    }
  };

  const remove = async () => {
    if (meta.id === null) return;
    if (!window.confirm(`Delete the intake for ${meta.clientLabel || 'this client'}? This cannot be undone.`)) return;
    setBusy(true);
    try {
      await deleteSavedIntake(meta.id);
      startNew(true);
      setStatus({ kind: 'ok', text: 'Deleted' });
      refreshSaved();
    } catch (e) {
      setStatus({ kind: 'error', text: (e as Error).message });
    } finally {
      setBusy(false);
    }
  };

  if (!hasOpened) return null;

  const steps = bank ? [...bank.sections.map((s) => s.key), RESULTS] : [];
  const stepIndex = steps.indexOf(step);
  const section = bank?.sections.find((s) => s.key === step) ?? null;

  const sectionCounts = (sectionId: number) => {
    const qs = (bank?.questionsBySection.get(sectionId) ?? []).filter((q) => visible.has(q.id));
    return { total: qs.length, done: qs.filter((q) => isAnswered(q, answers[q.id])).length };
  };

  const sectionQuestions = section ? (bank!.questionsBySection.get(section.id) ?? []).filter((q) => visible.has(q.id)) : [];
  const referCount = results?.referrals.length ?? 0;

  const renderQuestions = () => {
    if (!section) return null;
    if (section.key === 'followups') {
      if (!sectionQuestions.length) {
        return (
          <div className="text-sm text-gray-500">
            No systems marked yes yet.{' '}
            <button type="button" onClick={() => setStep('systems')} className="text-green-700 underline">Go to the body systems review</button>.
          </div>
        );
      }
      const groups: { slug: string; qs: IntakeQuestion[] }[] = [];
      for (const q of sectionQuestions) {
        const slug = q.flowchartSlug ?? '';
        if (groups.at(-1)?.slug !== slug) groups.push({ slug, qs: [] });
        groups.at(-1)!.qs.push(q);
      }
      return groups.map((g) => (
        <div key={g.slug} className="space-y-3">
          <div className="flex items-center justify-between gap-3 pt-2">
            <h4 className="font-semibold text-green-800 dark:text-green-300">
              {shortChartTitle(bank!.flowchartTitles.get(g.slug) ?? g.slug)}
            </h4>
            <button
              type="button"
              onClick={() => onOpenFlowchart(g.slug, '')}
              className="flex items-center gap-1 text-xs text-indigo-700 dark:text-indigo-300 hover:text-indigo-900"
            >
              <MapIcon className="w-4 h-4" /> Open flowchart
            </button>
          </div>
          {g.qs.map((q) => (
            <QuestionCard key={q.id} q={q} answer={answers[q.id]} herbFlags={bank!.herbFlags} onToggle={toggle} onText={setText} onNumber={setNumber} />
          ))}
        </div>
      ));
    }
    return sectionQuestions.map((q) => (
      <QuestionCard key={q.id} q={q} answer={answers[q.id]} herbFlags={bank!.herbFlags} onToggle={toggle} onText={setText} onNumber={setNumber} />
    ));
  };

  return (
    <div
      className={`fixed inset-0 z-40 bg-gray-50 dark:bg-gray-900 flex flex-col ${isOpen ? '' : 'hidden'}`}
      role="dialog"
      aria-modal="true"
      aria-label="Intake assessment"
    >
      {/* Header */}
      <div className="flex flex-wrap items-center gap-x-3 gap-y-2 px-4 sm:px-6 py-3 border-b border-gray-200 dark:border-gray-700 bg-white dark:bg-gray-800 shrink-0">
        <ClipboardDocumentCheckIcon className="w-5 h-5 text-green-700 dark:text-green-400 shrink-0" />
        <h2 className="text-base sm:text-lg font-bold text-green-800 dark:text-green-300 mr-2">Intake Assessment</h2>
        <input
          value={meta.clientLabel}
          onChange={(e) => setMetaField('clientLabel', e.target.value)}
          placeholder="Client name or initials"
          className="w-44 rounded-md border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-800 px-2 py-1 text-sm focus:outline-none focus:ring-2 focus:ring-green-500"
        />
        <input
          type="date"
          value={meta.visitDate}
          onChange={(e) => setMetaField('visitDate', e.target.value)}
          className="rounded-md border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-800 px-2 py-1 text-sm focus:outline-none focus:ring-2 focus:ring-green-500"
        />
        <div className="flex-1" />
        {isLoggedIn ? (
          <>
            {saved.length > 0 && (
              <select
                value={meta.id ?? ''}
                onChange={(e) => e.target.value && openSaved(Number(e.target.value))}
                disabled={busy}
                className="max-w-[14rem] rounded-md border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-800 px-2 py-1 text-sm"
                aria-label="Open a saved intake"
              >
                <option value="">Saved intakes...</option>
                {saved.map((s) => <option key={s.id} value={s.id}>{s.visitDate} · {s.clientLabel}</option>)}
              </select>
            )}
            <button type="button" onClick={() => startNew()} disabled={busy} className="flex items-center gap-1 text-sm text-gray-600 dark:text-gray-300 hover:text-green-700" title="Start a new intake">
              <DocumentPlusIcon className="w-5 h-5" /> <span className="hidden sm:inline">New</span>
            </button>
            {meta.id !== null && (
              <button type="button" onClick={remove} disabled={busy} className="text-gray-400 hover:text-red-600" title="Delete this intake" aria-label="Delete this intake">
                <TrashIcon className="w-5 h-5" />
              </button>
            )}
            <button
              type="button"
              onClick={save}
              disabled={busy || !dirty}
              className="px-3 py-1.5 rounded-md bg-green-600 hover:bg-green-700 disabled:bg-gray-300 dark:disabled:bg-gray-700 text-white text-sm font-medium"
            >
              {busy ? 'Saving...' : dirty ? 'Save' : 'Saved'}
            </button>
          </>
        ) : (
          <>
            <span className="text-xs text-gray-500">Log in to save intakes</span>
            <button type="button" onClick={() => startNew()} className="flex items-center gap-1 text-sm text-gray-600 hover:text-green-700" title="Start over">
              <DocumentPlusIcon className="w-5 h-5" /> <span className="hidden sm:inline">New</span>
            </button>
          </>
        )}
        <button type="button" onClick={onClose} className="text-gray-400 hover:text-gray-700 dark:hover:text-gray-200" aria-label="Close">
          <XMarkIcon className="w-6 h-6" />
        </button>
      </div>

      {status && (
        <div className={`px-4 sm:px-6 py-1.5 text-sm ${status.kind === 'ok' ? 'bg-green-50 text-green-800' : 'bg-red-50 text-red-800'}`}>
          {status.text}
        </div>
      )}
      {loadError && <div className="m-4 p-3 rounded-lg bg-red-50 text-red-800 text-sm border border-red-200">Could not load the intake: {loadError}</div>}
      {!bank && !loadError && <div className="m-4 text-sm text-gray-400">Loading intake...</div>}

      {bank && (
        <div className="flex-1 min-h-0 flex flex-col lg:flex-row">
          {/* Section nav: sidebar on desktop, select on mobile */}
          <nav className="hidden lg:block w-64 shrink-0 border-r border-gray-200 dark:border-gray-700 overflow-y-auto py-3">
            {bank.sections.map((s) => {
              const c = sectionCounts(s.id);
              return (
                <button
                  key={s.key}
                  type="button"
                  onClick={() => setStep(s.key)}
                  className={`w-full text-left px-4 py-2 text-sm flex items-center justify-between gap-2 ${
                    step === s.key ? 'bg-green-100 dark:bg-green-900/40 text-green-900 dark:text-green-200 font-medium' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-800'
                  }`}
                >
                  <span>{s.title}</span>
                  {c.total > 0 && <span className="text-xs text-gray-400 shrink-0">{c.done}/{c.total}</span>}
                </button>
              );
            })}
            <button
              type="button"
              onClick={() => setStep(RESULTS)}
              className={`w-full text-left px-4 py-2 text-sm flex items-center justify-between gap-2 border-t border-gray-200 dark:border-gray-700 mt-2 ${
                step === RESULTS ? 'bg-green-100 dark:bg-green-900/40 text-green-900 dark:text-green-200 font-medium' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-800'
              }`}
            >
              <span>Summary</span>
              {referCount > 0 && <span className="text-xs font-semibold text-white bg-red-600 rounded-full px-1.5">{referCount}</span>}
            </button>
          </nav>
          <div className="lg:hidden px-4 pt-3">
            <select
              value={step}
              onChange={(e) => setStep(e.target.value)}
              className="w-full rounded-md border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-800 px-2 py-1.5 text-sm"
            >
              {bank.sections.map((s) => {
                const c = sectionCounts(s.id);
                return <option key={s.key} value={s.key}>{s.title}{c.total ? ` (${c.done}/${c.total})` : ''}</option>;
              })}
              <option value={RESULTS}>Summary{referCount ? ` (${referCount} to refer)` : ''}</option>
            </select>
          </div>

          <main ref={mainRef} className="flex-1 min-w-0 overflow-y-auto px-4 sm:px-6 py-4">
            <div className="max-w-3xl mx-auto space-y-3">
              {referCount > 0 && step !== RESULTS && (
                <button
                  type="button"
                  onClick={() => setStep(RESULTS)}
                  className="w-full flex items-center gap-2 rounded-md border border-red-300 bg-red-50 dark:bg-red-950/40 dark:border-red-800 px-3 py-2 text-sm text-red-800 dark:text-red-200 text-left"
                >
                  <ShieldExclamationIcon className="w-5 h-5 shrink-0" />
                  {referCount} red flag{referCount > 1 ? 's' : ''}: refer out first. See the summary.
                </button>
              )}

              {section && (
                <>
                  <h3 className="text-lg font-bold text-gray-900 dark:text-gray-100">{section.title}</h3>
                  {section.intro && <p className="text-sm text-gray-600 dark:text-gray-300"><Inline text={section.intro} /></p>}
                  {renderQuestions()}
                </>
              )}
              {step === RESULTS && results && (
                <>
                  <h3 className="text-lg font-bold text-gray-900 dark:text-gray-100">Summary</h3>
                  <IntakeResults
                    results={results}
                    notes={meta.notes}
                    onNotesChange={(n) => setMetaField('notes', n)}
                    onHerbSelect={onHerbSelect}
                    onOpenFlowchart={onOpenFlowchart}
                  />
                </>
              )}

              <div className="flex justify-between pt-4 pb-8">
                <button
                  type="button"
                  disabled={stepIndex <= 0}
                  onClick={() => setStep(steps[stepIndex - 1])}
                  className="flex items-center gap-1 text-sm text-gray-600 dark:text-gray-300 hover:text-green-700 disabled:opacity-30"
                >
                  <ArrowLeftIcon className="w-4 h-4" /> Back
                </button>
                {stepIndex < steps.length - 1 && (
                  <button
                    type="button"
                    onClick={() => setStep(steps[stepIndex + 1])}
                    className="flex items-center gap-1 px-4 py-2 rounded-md bg-green-600 hover:bg-green-700 text-white text-sm font-medium"
                  >
                    {steps[stepIndex + 1] === RESULTS ? 'Summary' : 'Next'} <ArrowRightIcon className="w-4 h-4" />
                  </button>
                )}
              </div>
            </div>
          </main>
        </div>
      )}
    </div>
  );
}
