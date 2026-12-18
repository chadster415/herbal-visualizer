// Pre-consult intake form as a fillable PDF, built from the same DB questions
// the app uses (552/553), so the PDF never drifts from the in-app form.
//
// Field names are stable keys, so a filled PDF can be read back:
//   text / number           q:<question key>
//   single / scale / yes_no q:<question key>        (radio group, value = option key)
//   multi                   q:<question key>:<option key>  (checkbox)
//   header                  client_name, form_date
//
// Loaded with a dynamic import so pdf-lib only downloads when it is used.

import {
  PDFCheckBox,
  PDFDocument,
  PDFRadioGroup,
  PDFTextField,
  StandardFonts,
  rgb,
  type PDFFont,
  type PDFPage,
} from 'pdf-lib';
import type { Answers, IntakeBank, IntakeQuestion } from '@/lib/intake';

const PAGE_W = 612;          // US Letter
const PAGE_H = 792;
const MARGIN = 50;
const CONTENT_W = PAGE_W - MARGIN * 2;
const FOOTER = 30;

const GREEN = rgb(0.13, 0.4, 0.2);
const GREY = rgb(0.4, 0.4, 0.4);
const RED = rgb(0.6, 0.1, 0.1);
const BLACK = rgb(0.1, 0.1, 0.1);
const FIELD_BORDER = rgb(0.6, 0.6, 0.6);
const FIELD_BG = rgb(0.97, 0.98, 0.97);

// Text boxes that get extra room.
const LARGE_TEXT = new Set(['pre:reason', 'pre:tried', 'pre:med_list', 'pre:supplements', 'pre:medical', 'pre:other']);

const FORM_TITLE = 'Pre-consultation intake';
const FORM_INTRO =
  'Please fill this out before your first visit. It takes about 10 to 15 minutes. ' +
  'You can type in this PDF and send it back, or print it and write on it. ' +
  'Skip anything you are unsure of; we will go through it all together.';

// Standard PDF fonts only cover WinAnsi; swap the usual typographic characters.
function clean(s: string): string {
  return s
    .replace(/\*\*(.+?)\*\*/g, '$1')
    .replace(/[\u2018\u2019]/g, "'")
    .replace(/[\u201C\u201D]/g, '"')
    .replace(/[\u2013\u2014]/g, '-')
    .replace(/[^\x20-\x7E\u00A0-\u00FF]/g, '');
}

function wrap(text: string, font: PDFFont, size: number, width: number): string[] {
  const lines: string[] = [];
  for (const para of clean(text).split('\n')) {
    let line = '';
    for (const word of para.split(/\s+/).filter(Boolean)) {
      const next = line ? `${line} ${word}` : word;
      if (font.widthOfTextAtSize(next, size) <= width || !line) line = next;
      else {
        lines.push(line);
        line = word;
      }
    }
    lines.push(line);
  }
  return lines;
}

export function preConsultQuestions(bank: IntakeBank): { sectionTitle: string; sectionKey: string; intro: string | null; questions: IntakeQuestion[] }[] {
  return bank.sections
    .filter((s) => s.form === 'pre_consult')
    .map((s) => ({ sectionTitle: s.title, sectionKey: s.key, intro: s.intro, questions: bank.questionsBySection.get(s.id) ?? [] }));
}

export async function buildBlankPreConsultPdf(bank: IntakeBank): Promise<Uint8Array> {
  const doc = await PDFDocument.create();
  doc.setTitle(FORM_TITLE);
  doc.setSubject('Pre-consultation intake form');
  const regular = await doc.embedFont(StandardFonts.Helvetica);
  const bold = await doc.embedFont(StandardFonts.HelveticaBold);
  const form = doc.getForm();

  let page: PDFPage = doc.addPage([PAGE_W, PAGE_H]);
  let y = PAGE_H - MARGIN;

  const newPage = () => {
    page = doc.addPage([PAGE_W, PAGE_H]);
    y = PAGE_H - MARGIN;
  };
  const ensure = (h: number) => {
    if (y - h < MARGIN + FOOTER) newPage();
  };
  const drawLines = (lines: string[], font: PDFFont, size: number, color = BLACK, x = MARGIN, lead = size * 1.3) => {
    for (const line of lines) {
      ensure(lead);
      page.drawText(line, { x, y: y - size, size, font, color });
      y -= lead;
    }
  };
  const textField = (name: string, x: number, w: number, h: number, multiline: boolean) => {
    const f = form.createTextField(name);
    if (multiline) f.enableMultiline();
    f.addToPage(page, { x, y: y - h, width: w, height: h, borderColor: FIELD_BORDER, borderWidth: 0.75, backgroundColor: FIELD_BG, font: regular });
    f.setFontSize(multiline ? 9.5 : 10);
  };

  // \u2500\u2500 Header \u2500\u2500
  page.drawText(FORM_TITLE, { x: MARGIN, y: y - 20, size: 20, font: bold, color: GREEN });
  y -= 34;
  drawLines(wrap(FORM_INTRO, regular, 10, CONTENT_W), regular, 10, GREY);
  y -= 8;
  page.drawText('Name', { x: MARGIN, y: y - 10, size: 10, font: bold, color: BLACK });
  textField('client_name', MARGIN + 38, 260, 18, false);
  page.drawText('Date', { x: MARGIN + 320, y: y - 10, size: 10, font: bold, color: BLACK });
  textField('form_date', MARGIN + 352, CONTENT_W - 352, 18, false);
  y -= 30;

  // \u2500\u2500 Sections \u2500\u2500
  for (const sec of preConsultQuestions(bank)) {
    ensure(70);
    y -= 8;
    page.drawText(clean(sec.sectionTitle), { x: MARGIN, y: y - 14, size: 14, font: bold, color: GREEN });
    y -= 20;
    page.drawLine({ start: { x: MARGIN, y }, end: { x: MARGIN + CONTENT_W, y }, thickness: 0.75, color: GREEN });
    y -= 6;
    if (sec.intro) {
      const urgent = sec.sectionKey === 'pre_urgent';
      drawLines(wrap(sec.intro, urgent ? bold : regular, 9.5, CONTENT_W), urgent ? bold : regular, 9.5, urgent ? RED : GREY);
    }
    y -= 6;

    sec.questions.forEach((q, qi) => {
      const promptLines = wrap(`${qi + 1}. ${q.prompt}`, bold, 10.5, CONTENT_W);
      const subLines = [
        ...(q.guidance ? wrap(q.guidance, regular, 9, CONTENT_W - 14) : []),
        ...(q.answerType === 'multi' ? ['Check all that apply.'] : []),
      ];
      // Keep the prompt with its first row of answers.
      ensure(promptLines.length * 14 + subLines.length * 12 + 34);
      drawLines(promptLines, bold, 10.5);
      if (subLines.length) drawLines(subLines, regular, 9, GREY, MARGIN + 14, 12);
      y -= 3;

      const name = `q:${q.key}`;
      if (q.answerType === 'text') {
        const h = LARGE_TEXT.has(q.key) ? 54 : 32;
        ensure(h + 4);
        textField(name, MARGIN + 14, CONTENT_W - 14, h, true);
        y -= h + 12;
        return;
      }
      if (q.answerType === 'number') {
        ensure(22);
        textField(name, MARGIN + 14, 90, 18, false);
        y -= 30;
        return;
      }

      // Choices: one row if they fit, else two columns, else one per line.
      const box = 9;
      const size = 9.5;
      const labels = q.options.map((o) => clean(o.label));
      const widths = labels.map((l) => regular.widthOfTextAtSize(l, size));
      const inlineW = widths.reduce((sum, w) => sum + box + 6 + w + 22, 0);
      const colW = (CONTENT_W - 14) / 2;
      const layout = inlineW <= CONTENT_W - 14 ? 'inline' : Math.max(...widths) + box + 10 <= colW - 8 ? 'two' : 'one';

      const radio = q.answerType === 'multi' ? null : form.createRadioGroup(name);
      const widget = (optKey: string, x: number, top: number) => {
        const rect = { x, y: top - box - 1, width: box, height: box, borderColor: FIELD_BORDER, borderWidth: 0.75, backgroundColor: rgb(1, 1, 1) };
        if (radio) radio.addOptionToPage(optKey, page, rect);
        else form.createCheckBox(`${name}:${optKey}`).addToPage(page, rect);
      };

      if (layout === 'inline') {
        ensure(16);
        let x = MARGIN + 14;
        q.options.forEach((o, i) => {
          widget(o.key, x, y);
          page.drawText(labels[i], { x: x + box + 5, y: y - box, size, font: regular, color: BLACK });
          x += box + 6 + widths[i] + 22;
        });
        y -= 16;
      } else if (layout === 'two') {
        const half = Math.ceil(q.options.length / 2);
        for (let row = 0; row < half; row++) {
          ensure(15);
          for (const col of [0, 1]) {
            const i = col * half + row;
            if (i >= q.options.length) continue;
            const x = MARGIN + 14 + col * colW;
            widget(q.options[i].key, x, y);
            page.drawText(labels[i], { x: x + box + 5, y: y - box, size, font: regular, color: BLACK });
          }
          y -= 15;
        }
      } else {
        q.options.forEach((o, i) => {
          const lines = wrap(labels[i], regular, size, CONTENT_W - 14 - box - 6);
          ensure(lines.length * 12 + 3);
          widget(o.key, MARGIN + 14, y);
          lines.forEach((line, li) => {
            page.drawText(line, { x: MARGIN + 14 + box + 5, y: y - box - li * 12, size, font: regular, color: BLACK });
          });
          y -= lines.length * 12 + 3;
        });
      }
      y -= 10;
    });
  }

  // \u2500\u2500 Closing note and footers \u2500\u2500
  ensure(30);
  y -= 6;
  drawLines(wrap('Thank you. Please send this back before your visit.', bold, 10, CONTENT_W), bold, 10, GREEN);

  const pages = doc.getPages();
  pages.forEach((p, i) => {
    const text = `${FORM_TITLE} - page ${i + 1} of ${pages.length}`;
    const w = regular.widthOfTextAtSize(text, 8);
    p.drawText(text, { x: (PAGE_W - w) / 2, y: MARGIN / 2, size: 8, font: regular, color: GREY });
  });

  form.updateFieldAppearances(regular);
  return doc.save();
}

export interface ImportedPreConsult {
  answers: Answers;       // pre-consult questions only
  clientName: string | null;
  formDate: string | null;
  answeredCount: number;
  fieldCount: number;     // 0 = not our fillable form (or a scan)
}

// Reads a filled copy of the PDF above. Questions whose fields are missing
// (an older copy of the form) are simply skipped.
export async function readFilledPreConsultPdf(bank: IntakeBank, bytes: ArrayBuffer): Promise<ImportedPreConsult> {
  const doc = await PDFDocument.load(bytes, { ignoreEncryption: true });
  const form = doc.getForm();
  const fieldCount = form.getFields().length;
  const answers: Answers = {};
  let answeredCount = 0;

  const text = (name: string): string | null => {
    const f = form.getFieldMaybe(name);
    return f instanceof PDFTextField ? (f.getText() ?? '').trim() || null : null;
  };

  for (const { questions } of preConsultQuestions(bank)) {
    for (const q of questions) {
      const name = `q:${q.key}`;
      if (q.answerType === 'text') {
        const t = text(name);
        if (t) answers[q.id] = { optionIds: [], text: t };
      } else if (q.answerType === 'number') {
        const t = text(name);
        const n = t === null ? NaN : Number(t.replace(',', '.'));
        if (!Number.isNaN(n)) answers[q.id] = { optionIds: [], number: n };
      } else if (q.answerType === 'multi') {
        const ids = q.options
          .filter((o) => {
            const f = form.getFieldMaybe(`${name}:${o.key}`);
            return f instanceof PDFCheckBox && f.isChecked();
          })
          .map((o) => o.id);
        if (ids.length) answers[q.id] = { optionIds: ids };
      } else {
        const f = form.getFieldMaybe(name);
        const value = f instanceof PDFRadioGroup ? f.getSelected() : undefined;
        const opt = value ? q.options.find((o) => o.key === value) : undefined;
        if (opt) answers[q.id] = { optionIds: [opt.id] };
      }
      if (answers[q.id]) answeredCount++;
    }
  }

  return { answers, clientName: text('client_name'), formDate: text('form_date'), answeredCount, fieldCount };
}
