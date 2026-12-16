import { strToU8, zipSync } from 'fflate';

/**
 * Minimal XLSX writer (ADR-0016): inline strings, numbers with a format, bold header.
 * Numbers are decimal strings so money never passes through a JS float.
 */
export type Cell = string | { num: string; format: 'money' | 'kwh' | 'int' } | null;

export interface Sheet {
  name: string;
  /** Column widths in characters. */
  widths: number[];
  header: string[];
  rows: Cell[][];
}

const MAIN = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
const REL = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
const PKG = 'http://schemas.openxmlformats.org/package/2006/relationships';
const CT = 'application/vnd.openxmlformats-officedocument.spreadsheetml';
const XML = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';

/** cellXfs below: 0 text, 1 bold, 2 money (₸, 2 decimals), 3 kWh (3 decimals), 4 integer. */
const STYLE = { money: 2, kwh: 3, int: 4 } as const;
const STYLES = `${XML}<styleSheet xmlns="${MAIN}">
<numFmts count="2"><numFmt numFmtId="164" formatCode="#,##0.00"/><numFmt numFmtId="165" formatCode="#,##0.000"/></numFmts>
<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts>
<fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills>
<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>
<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
<cellXfs count="5"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>
<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>
<xf numFmtId="165" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>
<xf numFmtId="1" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/></cellXfs>
<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>
</styleSheet>`;

/** XML-escaped; control characters XML 1.0 forbids (they would corrupt the file) are dropped. */
const allowed = (ch: string) => ch >= ' ' || ch === '\t' || ch === '\n' || ch === '\r';
const esc = (s: string) =>
  [...s]
    .filter(allowed)
    .join('')
    .replace(/[&<>"]/g, (c) => ENT[c]!);
const ENT: Record<string, string> = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' };
const NUM = /^-?\d+(\.\d+)?$/;

function cell(c: Cell, ref: string, bold: boolean): string {
  if (c === null) return '';
  if (typeof c === 'string') {
    return `<c r="${ref}" t="inlineStr"${bold ? ' s="1"' : ''}><is><t xml:space="preserve">${esc(c)}</t></is></c>`;
  }
  if (!NUM.test(c.num)) throw new Error(`not a decimal: ${c.num}`);
  return `<c r="${ref}" s="${STYLE[c.format]}"><v>${c.num}</v></c>`;
}

function sheetXml(s: Sheet): string {
  const row = (cells: Cell[], r: number, bold = false) =>
    `<row r="${r}">${cells.map((c, i) => cell(c, `${String.fromCharCode(65 + i)}${r}`, bold)).join('')}</row>`;
  const cols = s.widths.map((w, i) => `<col min="${i + 1}" max="${i + 1}" width="${w}" customWidth="1"/>`).join('');
  return `${XML}<worksheet xmlns="${MAIN}"><cols>${cols}</cols><sheetData>${[
    row(s.header, 1, true),
    ...s.rows.map((r, i) => row(r, i + 2)),
  ].join('')}</sheetData></worksheet>`;
}

export function xlsx(sheets: Sheet[]): Uint8Array {
  if (sheets.some((s) => s.header.length > 26)) throw new Error('at most 26 columns');
  const n = sheets.map((_, i) => i + 1);
  const files: Record<string, string> = {
    '[Content_Types].xml': `${XML}<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="xml" ContentType="application/xml"/>
<Override PartName="/xl/workbook.xml" ContentType="${CT}.sheet.main+xml"/>
<Override PartName="/xl/styles.xml" ContentType="${CT}.styles+xml"/>
${n.map((i) => `<Override PartName="/xl/worksheets/sheet${i}.xml" ContentType="${CT}.worksheet+xml"/>`).join('')}</Types>`,
    '_rels/.rels': `${XML}<Relationships xmlns="${PKG}"><Relationship Id="rId1" Type="${REL}/officeDocument" Target="xl/workbook.xml"/></Relationships>`,
    'xl/workbook.xml': `${XML}<workbook xmlns="${MAIN}" xmlns:r="${REL}"><sheets>${sheets
      .map((s, i) => `<sheet name="${esc(s.name)}" sheetId="${i + 1}" r:id="rId${i + 1}"/>`)
      .join('')}</sheets></workbook>`,
    'xl/_rels/workbook.xml.rels': `${XML}<Relationships xmlns="${PKG}">${n
      .map((i) => `<Relationship Id="rId${i}" Type="${REL}/worksheet" Target="worksheets/sheet${i}.xml"/>`)
      .join('')}<Relationship Id="rId${sheets.length + 1}" Type="${REL}/styles" Target="styles.xml"/></Relationships>`,
    'xl/styles.xml': STYLES,
  };
  sheets.forEach((s, i) => (files[`xl/worksheets/sheet${i + 1}.xml`] = sheetXml(s)));
  return zipSync(Object.fromEntries(Object.entries(files).map(([k, v]) => [k, strToU8(v)])));
}

/** Tiyn → tenge as an exact decimal string: 123456n → "1234.56". */
export function tenge(tiyn: bigint): string {
  const abs = tiyn < 0n ? -tiyn : tiyn;
  return `${tiyn < 0n ? '-' : ''}${abs / 100n}.${String(abs % 100n).padStart(2, '0')}`;
}

/** Wh → kWh as an exact decimal string: 1500 → "1.500". */
export const kwh = (wh: bigint): string => `${wh / 1000n}.${String(wh % 1000n).padStart(3, '0')}`;
