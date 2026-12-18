// Comprehensive intake assessment: a practitioner script built from the herb
// selection flowcharts. Types, loading, which questions show, scoring, and
// saving intakes per user.
// Schema: supabase/migrations/501_intake_schema.sql (content: 502_intake_content.sql)

import { supabase } from '@/lib/supabase';
import { herbDisplayName } from '@/lib/flowcharts';

export type AnswerType = 'yes_no' | 'single' | 'multi' | 'scale' | 'text' | 'number';
export type OptionFlag = 'refer' | 'caution';
export type HerbFlagSeverity = 'avoid' | 'caution';
// 'full' = the practitioner script (Parts 1-7); 'pre_consult' = the short client form (552/553)
export type IntakeForm = 'full' | 'pre_consult';

export interface IntakeSection {
  id: number;
  key: string;
  title: string;
  intro: string | null;
  form: IntakeForm;
}

// Signs from the flowchart edge a generated option stands for.
export interface EdgeHint {
  signs: string | null;
  tongue: string | null;
  pulse: string | null;
}

export interface IntakeOption {
  id: number;
  questionId: number;
  key: string;
  label: string;
  guidance: string | null;
  flag: OptionFlag | null;
  flagNote: string | null;
  hint: EdgeHint | null;
}

export interface IntakeQuestion {
  id: number;
  sectionId: number;
  key: string;
  prompt: string;
  guidance: string | null;
  answerType: AnswerType;
  flowchartSlug: string | null;
  isSystemScreen: boolean;
  generated: boolean;
  form: IntakeForm;
  options: IntakeOption[];
  // Shown only when one of these options is chosen (empty = no condition).
  conditionOptionIds: number[];
}

export interface IntakeHerbFlag {
  herbId: number;
  name: string;
  severity: HerbFlagSeverity;
  note: string | null;
}

export interface BranchLink {
  edgeId: number;
  weight: number;
}

export interface BranchInfo {
  edgeId: number;
  slug: string;
  toKey: string;
  label: string | null;
  targetTitle: string;
}

// How a pre-consult answer fills the full assessment. Option map when both
// option ids are set; text copy ("label: answer" line) when both are null.
export interface PrefillRule {
  preQuestionId: number;
  preOptionId: number | null;
  fullQuestionId: number;
  fullOptionId: number | null;
  label: string | null;
  sortOrder: number;
}

export interface IntakeBank {
  sections: IntakeSection[];
  questions: IntakeQuestion[];
  questionsBySection: Map<number, IntakeQuestion[]>;
  questionById: Map<number, IntakeQuestion>;
  optionById: Map<number, IntakeOption>;
  herbFlags: Map<number, IntakeHerbFlag[]>;   // by option id
  links: Map<number, BranchLink[]>;           // by option id
  branches: Map<number, BranchInfo>;          // by edge id
  flowchartTitles: Map<string, string>;       // by slug
  screenBySlug: Map<string, IntakeQuestion>;  // Part 4 yes/no line per flowchart
  prefill: PrefillRule[];
}

export interface Answer {
  optionIds: number[];
  text?: string;
  number?: number | null;
}
export type Answers = Record<number, Answer>;

// ─── Loading ─────────────────────────────────────────────────────────────────

const PAGE = 1000;

async function fetchAll<T>(build: () => { range: (a: number, b: number) => PromiseLike<{ data: unknown; error: { message: string } | null }> }): Promise<T[]> {
  const out: T[] = [];
  for (let from = 0; ; from += PAGE) {
    const { data, error } = await build().range(from, from + PAGE - 1);
    if (error) throw new Error(error.message);
    const rows = (data ?? []) as T[];
    out.push(...rows);
    if (rows.length < PAGE) break;
  }
  return out;
}

function chunk<T>(arr: T[], size: number): T[][] {
  const out: T[][] = [];
  for (let i = 0; i < arr.length; i += size) out.push(arr.slice(i, i + size));
  return out;
}

interface QuestionRow {
  id: number; section_id: number; key: string; prompt: string; guidance: string | null;
  answer_type: AnswerType; flowchart_slug: string | null; is_system_screen: boolean;
  generated: boolean; sort_order: number;
}
interface OptionRow {
  id: number; question_id: number; key: string; label: string; guidance: string | null;
  flag: OptionFlag | null; flag_note: string | null; sort_order: number;
}
interface LinkRow {
  option_id: number; weight: number; link_kind: 'direct' | 'supporting'; edge_id: number | null;
  flowchart_slug: string; to_node_key: string;
}
interface EdgeRow {
  id: number; label: string | null; signs: string | null; tongue: string | null; pulse: string | null;
  to_node: { node_key: string; title: string } | null;
}

export async function fetchIntakeBank(): Promise<IntakeBank> {
  const [sectionRows, questionRows, optionRows, conditionRows, flagRows, linkRows, chartRows, prefillRows] = await Promise.all([
    fetchAll<{ id: number; key: string; title: string; intro: string | null; form: IntakeForm }>(() =>
      supabase.from('intake_sections').select('id, key, title, intro, form').order('sort_order')),
    fetchAll<QuestionRow>(() =>
      supabase.from('intake_questions')
        .select('id, section_id, key, prompt, guidance, answer_type, flowchart_slug, is_system_screen, generated, sort_order')
        .eq('active', true).order('sort_order').order('id')),
    fetchAll<OptionRow>(() =>
      supabase.from('intake_options')
        .select('id, question_id, key, label, guidance, flag, flag_note, sort_order')
        .eq('active', true).order('sort_order').order('id')),
    fetchAll<{ question_id: number; option_id: number }>(() =>
      supabase.from('intake_question_conditions').select('question_id, option_id').order('question_id')),
    fetchAll<{ option_id: number; herb_id: number; severity: HerbFlagSeverity; note: string | null; herbs: { common_name: string; plant_part: string | null } | null }>(() =>
      supabase.from('intake_option_herb_flags').select('option_id, herb_id, severity, note, herbs(common_name, plant_part)').order('id')),
    fetchAll<LinkRow>(() =>
      supabase.from('intake_edge_links').select('option_id, weight, link_kind, edge_id, flowchart_slug, to_node_key').order('option_id')),
    fetchAll<{ slug: string; title: string }>(() =>
      supabase.from('flowcharts').select('slug, title').order('sort_order')),
    fetchAll<{ pre_question_id: number; pre_option_id: number | null; full_question_id: number; full_option_id: number | null; label: string | null; sort_order: number }>(() =>
      supabase.from('intake_prefill')
        .select('pre_question_id, pre_option_id, full_question_id, full_option_id, label, sort_order')
        .order('sort_order').order('id')),
  ]);

  // Edge details (signs for option hints, labels for results)
  const edgeIds = [...new Set(linkRows.map((l) => l.edge_id).filter((id): id is number => id !== null))];
  const edgeRows: EdgeRow[] = [];
  for (const ids of chunk(edgeIds, 200)) {
    const { data, error } = await supabase
      .from('flowchart_edges')
      .select('id, label, signs, tongue, pulse, to_node:flowchart_nodes!flowchart_edges_to_node_id_fkey(node_key, title)')
      .in('id', ids);
    if (error) throw new Error(error.message);
    edgeRows.push(...((data ?? []) as unknown as EdgeRow[]));
  }
  const edgeById = new Map(edgeRows.map((e) => [e.id, e]));

  const flowchartTitles = new Map(chartRows.map((c) => [c.slug, c.title]));

  const branches = new Map<number, BranchInfo>();
  const links = new Map<number, BranchLink[]>();
  const directEdgeByOption = new Map<number, number>();
  for (const l of linkRows) {
    if (l.edge_id === null) continue;
    const e = edgeById.get(l.edge_id);
    if (!branches.has(l.edge_id)) {
      branches.set(l.edge_id, {
        edgeId: l.edge_id,
        slug: l.flowchart_slug,
        toKey: l.to_node_key,
        label: e?.label ?? null,
        targetTitle: e?.to_node?.title ?? l.to_node_key,
      });
    }
    if (!links.has(l.option_id)) links.set(l.option_id, []);
    links.get(l.option_id)!.push({ edgeId: l.edge_id, weight: l.weight });
    if (l.link_kind === 'direct') directEdgeByOption.set(l.option_id, l.edge_id);
  }

  const optionById = new Map<number, IntakeOption>();
  const optionsByQuestion = new Map<number, IntakeOption[]>();
  for (const o of optionRows) {
    const edge = directEdgeByOption.has(o.id) ? edgeById.get(directEdgeByOption.get(o.id)!) : undefined;
    const hint = edge && (edge.signs || edge.tongue || edge.pulse)
      ? { signs: edge.signs, tongue: edge.tongue, pulse: edge.pulse }
      : null;
    const opt: IntakeOption = {
      id: o.id, questionId: o.question_id, key: o.key, label: o.label, guidance: o.guidance,
      flag: o.flag, flagNote: o.flag_note, hint,
    };
    optionById.set(o.id, opt);
    if (!optionsByQuestion.has(o.question_id)) optionsByQuestion.set(o.question_id, []);
    optionsByQuestion.get(o.question_id)!.push(opt);
  }

  const conditions = new Map<number, number[]>();
  for (const c of conditionRows) {
    if (!optionById.has(c.option_id)) continue;
    if (!conditions.has(c.question_id)) conditions.set(c.question_id, []);
    conditions.get(c.question_id)!.push(c.option_id);
  }

  const formBySection = new Map(sectionRows.map((s) => [s.id, s.form]));
  const questions: IntakeQuestion[] = questionRows.map((q) => ({
    id: q.id, sectionId: q.section_id, key: q.key, prompt: q.prompt, guidance: q.guidance,
    answerType: q.answer_type, flowchartSlug: q.flowchart_slug, isSystemScreen: q.is_system_screen,
    generated: q.generated,
    form: formBySection.get(q.section_id) ?? 'full',
    options: optionsByQuestion.get(q.id) ?? [],
    conditionOptionIds: conditions.get(q.id) ?? [],
  }));

  const sections: IntakeSection[] = sectionRows.map((s) => ({ id: s.id, key: s.key, title: s.title, intro: s.intro, form: s.form }));
  const questionsBySection = new Map<number, IntakeQuestion[]>(sections.map((s) => [s.id, []]));
  for (const q of questions) questionsBySection.get(q.sectionId)?.push(q);

  // Follow-ups sort by flowchart order, then by node order within the chart.
  const chartOrder = new Map(chartRows.map((c, i) => [c.slug, i]));
  const followups = sections.find((s) => s.key === 'followups');
  if (followups) {
    questionsBySection.get(followups.id)!.sort((a, b) =>
      (chartOrder.get(a.flowchartSlug ?? '') ?? 999) - (chartOrder.get(b.flowchartSlug ?? '') ?? 999));
  }

  const herbFlags = new Map<number, IntakeHerbFlag[]>();
  for (const f of flagRows) {
    if (!herbFlags.has(f.option_id)) herbFlags.set(f.option_id, []);
    herbFlags.get(f.option_id)!.push({
      herbId: f.herb_id,
      name: f.herbs ? herbDisplayName(f.herbs.common_name, f.herbs.plant_part) : `Herb ${f.herb_id}`,
      severity: f.severity,
      note: f.note,
    });
  }

  const screenBySlug = new Map<string, IntakeQuestion>();
  for (const q of questions) if (q.isSystemScreen && q.flowchartSlug) screenBySlug.set(q.flowchartSlug, q);

  return {
    sections, questions, questionsBySection,
    questionById: new Map(questions.map((q) => [q.id, q])),
    optionById, herbFlags, links, branches, flowchartTitles, screenBySlug,
    prefill: prefillRows.map((p) => ({
      preQuestionId: p.pre_question_id, preOptionId: p.pre_option_id,
      fullQuestionId: p.full_question_id, fullOptionId: p.full_option_id,
      label: p.label, sortOrder: p.sort_order,
    })),
  };
}

export function shortChartTitle(title: string): string {
  return title.replace(/:\s*Herb Selection$/, '');
}

// ─── Which questions show ────────────────────────────────────────────────────

function isChosen(answers: Answers, optionId: number, questionId: number): boolean {
  return answers[questionId]?.optionIds.includes(optionId) ?? false;
}

// A follow-up shows when its system is marked yes in Part 4 and, if it has
// conditions, when one of those answers is chosen on a question that itself shows.
export function visibleQuestionIds(bank: IntakeBank, answers: Answers): Set<number> {
  const memo = new Map<number, boolean>();
  const visit = (q: IntakeQuestion, depth: number): boolean => {
    const known = memo.get(q.id);
    if (known !== undefined) return known;
    if (depth > 50) return false; // guard against a condition cycle
    let shown = true;
    if (q.flowchartSlug && !q.isSystemScreen) {
      const screen = bank.screenBySlug.get(q.flowchartSlug);
      const yes = screen?.options.find((o) => o.key === 'yes');
      shown = !!screen && !!yes && isChosen(answers, yes.id, screen.id);
    }
    if (shown && q.conditionOptionIds.length) {
      shown = q.conditionOptionIds.some((optId) => {
        const opt = bank.optionById.get(optId);
        if (!opt || !isChosen(answers, optId, opt.questionId)) return false;
        const parent = bank.questionById.get(opt.questionId);
        return !!parent && visit(parent, depth + 1);
      });
    }
    memo.set(q.id, shown);
    return shown;
  };
  const out = new Set<number>();
  for (const q of bank.questions) if (visit(q, 0)) out.add(q.id);
  return out;
}

export function isAnswered(q: IntakeQuestion, a: Answer | undefined): boolean {
  if (!a) return false;
  if (q.answerType === 'text') return !!a.text?.trim();
  if (q.answerType === 'number') return a.number !== undefined && a.number !== null;
  return a.optionIds.length > 0;
}

// ─── Results ─────────────────────────────────────────────────────────────────

export interface FlaggedAnswer {
  question: IntakeQuestion;
  option: IntakeOption;
}

export interface HerbFlagSummary {
  herbId: number;
  name: string;
  severity: HerbFlagSeverity;
  reasons: string[];
}

export interface BranchScore {
  branch: BranchInfo;
  score: number;
  reasons: string[];
}

export interface ChartScore {
  slug: string;
  title: string;
  screenedYes: boolean;
  total: number;
  branches: BranchScore[];
}

export interface IntakeResults {
  referrals: FlaggedAnswer[];
  cautions: FlaggedAnswer[];
  herbs: HerbFlagSummary[];
  charts: ChartScore[];
}

// Short "why" text for the summary: the question for a yes, the answer alone
// for a scale ("Clearly cold"), otherwise "Question: answer".
function reasonLabel(q: IntakeQuestion, o: IntakeOption): string {
  if (q.answerType === 'yes_no') return q.prompt;
  if (q.answerType === 'scale') return o.label;
  return `${q.prompt.replace(/\?$/, '')}: ${o.label}`;
}

export function computeResults(bank: IntakeBank, answers: Answers): IntakeResults {
  const visible = visibleQuestionIds(bank, answers);
  const referrals: FlaggedAnswer[] = [];
  const cautions: FlaggedAnswer[] = [];
  const herbs = new Map<number, HerbFlagSummary>();
  const branchScores = new Map<number, BranchScore>();

  for (const q of bank.questions) {
    // The pre-consult form only feeds the full assessment; it is not scored itself.
    if (q.form !== 'full' || !visible.has(q.id)) continue;
    for (const optId of answers[q.id]?.optionIds ?? []) {
      const o = bank.optionById.get(optId);
      if (!o) continue;
      if (o.flag === 'refer') referrals.push({ question: q, option: o });
      if (o.flag === 'caution') cautions.push({ question: q, option: o });

      for (const f of bank.herbFlags.get(optId) ?? []) {
        const existing = herbs.get(f.herbId);
        const reason = f.note ? `${f.note} (${reasonLabel(q, o)})` : reasonLabel(q, o);
        if (existing) {
          if (f.severity === 'avoid') existing.severity = 'avoid';
          if (!existing.reasons.includes(reason)) existing.reasons.push(reason);
        } else {
          herbs.set(f.herbId, { herbId: f.herbId, name: f.name, severity: f.severity, reasons: [reason] });
        }
      }

      for (const l of bank.links.get(optId) ?? []) {
        const branch = bank.branches.get(l.edgeId);
        if (!branch) continue;
        const s = branchScores.get(l.edgeId) ?? { branch, score: 0, reasons: [] };
        s.score += l.weight;
        const reason = q.generated ? `Chose "${o.label}"` : reasonLabel(q, o);
        if (!s.reasons.includes(reason)) s.reasons.push(reason);
        branchScores.set(l.edgeId, s);
      }
    }
  }

  const charts = new Map<string, ChartScore>();
  for (const s of branchScores.values()) {
    const slug = s.branch.slug;
    if (!charts.has(slug)) {
      const screen = bank.screenBySlug.get(slug);
      const yes = screen?.options.find((o) => o.key === 'yes');
      charts.set(slug, {
        slug,
        title: shortChartTitle(bank.flowchartTitles.get(slug) ?? slug),
        screenedYes: !!screen && !!yes && isChosen(answers, yes.id, screen.id),
        total: 0,
        branches: [],
      });
    }
    const c = charts.get(slug)!;
    c.total += s.score;
    c.branches.push(s);
  }
  for (const c of charts.values()) c.branches.sort((a, b) => b.score - a.score);

  return {
    referrals,
    cautions,
    herbs: [...herbs.values()].sort((a, b) =>
      (a.severity === b.severity ? 0 : a.severity === 'avoid' ? -1 : 1) || a.name.localeCompare(b.name)),
    // Systems marked yes first, then by strength of evidence
    charts: [...charts.values()].sort((a, b) =>
      Number(b.screenedYes) - Number(a.screenedYes) || b.total - a.total),
  };
}

// ─── Pre-consult form -> full assessment ─────────────────────────────────────

// A pre-consult answer as plain text: the typed text, the number, or the chosen labels.
export function answerText(q: IntakeQuestion, a: Answer | undefined): string {
  if (!a) return '';
  if (q.answerType === 'text') return a.text?.trim() ?? '';
  if (q.answerType === 'number') return a.number === undefined || a.number === null ? '' : String(a.number);
  return q.options.filter((o) => a.optionIds.includes(o.id)).map((o) => o.label).join(', ');
}

// Copies the pre-consult answers to the full assessment. Fills only what is
// still empty there (a multi question gains any missing options), so it never
// overwrites what the practitioner has already entered and can be re-run.
// Returns the new answers and how many full-assessment questions it filled.
export function applyPrefill(bank: IntakeBank, answers: Answers): { answers: Answers; filled: number } {
  const next: Answers = { ...answers };
  const touched = new Set<number>();

  // Option maps: collect every full option a chosen pre-consult option points at.
  const candidates = new Map<number, number[]>();
  for (const p of bank.prefill) {
    if (p.preOptionId === null || p.fullOptionId === null) continue;
    if (!answers[p.preQuestionId]?.optionIds.includes(p.preOptionId)) continue;
    const list = candidates.get(p.fullQuestionId) ?? [];
    if (!list.includes(p.fullOptionId)) list.push(p.fullOptionId);
    candidates.set(p.fullQuestionId, list);
  }
  for (const [fullId, optionIds] of candidates) {
    const q = bank.questionById.get(fullId);
    if (!q) continue;
    const current = next[fullId] ?? { optionIds: [] };
    if (q.answerType === 'multi') {
      const missing = optionIds.filter((id) => !current.optionIds.includes(id));
      if (missing.length) {
        next[fullId] = { ...current, optionIds: [...current.optionIds, ...missing] };
        touched.add(fullId);
      }
    } else if (!current.optionIds.length) {
      // Two answers for one single choice (prediabetes and type 2): the later
      // option in the full question's list wins, which is the more serious one.
      const order = new Map(q.options.map((o, i) => [o.id, i]));
      const best = [...optionIds].sort((a, b) => (order.get(b) ?? -1) - (order.get(a) ?? -1))[0];
      next[fullId] = { ...current, optionIds: [best] };
      touched.add(fullId);
    }
  }

  // Text copies: one line per answered pre-consult question, in rule order.
  const lines = new Map<number, string[]>();
  for (const p of [...bank.prefill].sort((a, b) => a.sortOrder - b.sortOrder)) {
    if (p.preOptionId !== null) continue;
    const pre = bank.questionById.get(p.preQuestionId);
    if (!pre) continue;
    const text = answerText(pre, answers[p.preQuestionId]);
    if (!text) continue;
    const list = lines.get(p.fullQuestionId) ?? [];
    list.push(p.label ? `${p.label}: ${text}` : text);
    lines.set(p.fullQuestionId, list);
  }
  for (const [fullId, list] of lines) {
    const current = next[fullId] ?? { optionIds: [] };
    if (current.text?.trim()) continue;
    next[fullId] = { ...current, text: list.join('\n') };
    touched.add(fullId);
  }

  return { answers: next, filled: touched.size };
}

// ─── Saved intakes (per user) ────────────────────────────────────────────────

export interface IntakeMeta {
  id: number | null;
  clientLabel: string;
  visitDate: string;   // YYYY-MM-DD
  notes: string;
}

export interface SavedIntakeSummary {
  id: number;
  clientLabel: string;
  visitDate: string;
  updatedAt: string;
}

export function todayIso(): string {
  const d = new Date();
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
}

async function requireUserId(): Promise<string> {
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) throw new Error('You need to be logged in to save intakes.');
  return user.id;
}

export async function listSavedIntakes(): Promise<SavedIntakeSummary[]> {
  const { data, error } = await supabase
    .from('user_intakes')
    .select('id, client_label, visit_date, updated_at')
    .order('visit_date', { ascending: false })
    .order('updated_at', { ascending: false });
  if (error) throw new Error(error.message);
  return (data ?? []).map((r) => ({ id: r.id, clientLabel: r.client_label, visitDate: r.visit_date, updatedAt: r.updated_at }));
}

export async function loadSavedIntake(id: number): Promise<{ meta: IntakeMeta; answers: Answers }> {
  const [introRes, answers] = await Promise.all([
    supabase.from('user_intakes').select('id, client_label, visit_date, notes').eq('id', id).single(),
    fetchAll<{ question_id: number; option_id: number | null; text_value: string | null; number_value: number | null }>(() =>
      supabase.from('user_intake_answers')
        .select('question_id, option_id, text_value, number_value')
        .eq('intake_id', id).order('id')),
  ]);
  if (introRes.error) throw new Error(introRes.error.message);
  const out: Answers = {};
  for (const a of answers) {
    const cur = out[a.question_id] ?? { optionIds: [] };
    if (a.option_id !== null) cur.optionIds = [...cur.optionIds, a.option_id];
    if (a.text_value !== null) cur.text = a.text_value;
    if (a.number_value !== null) cur.number = Number(a.number_value);
    out[a.question_id] = cur;
  }
  const r = introRes.data;
  return { meta: { id: r.id, clientLabel: r.client_label, visitDate: r.visit_date, notes: r.notes }, answers: out };
}

// Saves the intake and replaces its answers. Returns the intake id.
export async function saveIntake(meta: IntakeMeta, answers: Answers): Promise<number> {
  const userId = await requireUserId();
  const label = meta.clientLabel.trim();
  if (!label) throw new Error('Add a client name or initials before saving.');

  let id = meta.id;
  if (id === null) {
    const { data, error } = await supabase
      .from('user_intakes')
      .insert({ user_id: userId, client_label: label, visit_date: meta.visitDate, notes: meta.notes })
      .select('id')
      .single();
    if (error) throw new Error(error.message);
    id = data.id as number;
  } else {
    const { error } = await supabase
      .from('user_intakes')
      .update({ client_label: label, visit_date: meta.visitDate, notes: meta.notes, updated_at: new Date().toISOString() })
      .eq('id', id);
    if (error) throw new Error(error.message);
    const del = await supabase.from('user_intake_answers').delete().eq('intake_id', id);
    if (del.error) throw new Error(del.error.message);
  }

  const rows: { user_id: string; intake_id: number; question_id: number; option_id: number | null; text_value: string | null; number_value: number | null }[] = [];
  for (const [qid, a] of Object.entries(answers)) {
    const questionId = Number(qid);
    for (const optionId of a.optionIds) {
      rows.push({ user_id: userId, intake_id: id, question_id: questionId, option_id: optionId, text_value: null, number_value: null });
    }
    const text = a.text?.trim();
    const hasNumber = a.number !== undefined && a.number !== null && !Number.isNaN(a.number);
    if (text || hasNumber) {
      rows.push({ user_id: userId, intake_id: id, question_id: questionId, option_id: null, text_value: text || null, number_value: hasNumber ? a.number! : null });
    }
  }
  for (const part of chunk(rows, 500)) {
    const { error } = await supabase.from('user_intake_answers').insert(part);
    if (error) throw new Error(error.message);
  }
  return id;
}

export async function deleteSavedIntake(id: number): Promise<void> {
  const { error } = await supabase.from('user_intakes').delete().eq('id', id);
  if (error) throw new Error(error.message);
}
