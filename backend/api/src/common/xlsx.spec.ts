import { strFromU8, unzipSync } from 'fflate';
import { kwh, tenge, xlsx } from './xlsx';

describe('xlsx', () => {
  const book = unzipSync(
    xlsx([
      {
        name: 'Сессии',
        widths: [20, 12],
        header: ['Статья', 'Сумма, ₸'],
        rows: [
          ['A & <B>\u0001', { num: '1234.56', format: 'money' }],
          [null, { num: '7', format: 'int' }],
        ],
      },
      { name: 'Пусто', widths: [10], header: ['X'], rows: [] },
    ]),
  );
  const file = (p: string) => strFromU8(book[p]!);

  it('has every OOXML part a spreadsheet needs', () => {
    expect(Object.keys(book).sort()).toEqual(
      [
        '[Content_Types].xml',
        '_rels/.rels',
        'xl/_rels/workbook.xml.rels',
        'xl/styles.xml',
        'xl/workbook.xml',
        'xl/worksheets/sheet1.xml',
        'xl/worksheets/sheet2.xml',
      ].sort(),
    );
    expect(file('xl/workbook.xml')).toContain('<sheet name="Сессии" sheetId="1" r:id="rId1"/>');
    expect(file('xl/_rels/workbook.xml.rels')).toContain('Id="rId3"');
  });

  it('bold header, escaped text without control characters, typed numbers', () => {
    const s = file('xl/worksheets/sheet1.xml');
    expect(s).toContain('<c r="A1" t="inlineStr" s="1"><is><t xml:space="preserve">Статья</t></is></c>');
    expect(s).toContain('<t xml:space="preserve">A &amp; &lt;B&gt;</t>');
    expect(s).toContain('<c r="B2" s="2"><v>1234.56</v></c>');
    expect(s).toContain('<row r="3"><c r="B3" s="4"><v>7</v></c></row>');
  });

  it('refuses a number that is not a plain decimal', () => {
    expect(() => xlsx([{ name: 'X', widths: [], header: ['A'], rows: [[{ num: '1e5', format: 'int' }]] }])).toThrow();
  });

  it('tenge and kWh are exact decimals', () => {
    expect(tenge(123456n)).toBe('1234.56');
    expect(tenge(5n)).toBe('0.05');
    expect(tenge(-100n)).toBe('-1.00');
    expect(tenge(9_007_199_254_740_993n)).toBe('90071992547409.93');
    expect(kwh(1500n)).toBe('1.500');
    expect(kwh(7n)).toBe('0.007');
  });
});
