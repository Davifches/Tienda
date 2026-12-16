import 'dart:convert';

import 'package:archive/archive.dart';

// Un `.xlsx` mínimo (zip de XML), sin fórmulas: texto, números enteros y plata.

/// Plata en centavos: en la planilla queda como número en Bs con 2 decimales.
class Plata {
  const Plata(this.centavos);
  final int centavos;

  /// Con texto y enteros: nunca pasa por `double` (regla 5).
  String get numero {
    final n = centavos.abs();
    return '${centavos < 0 ? '-' : ''}${n ~/ 100}.${(n % 100).toString().padLeft(2, '0')}';
  }
}

/// Una hoja: la primera fila son los títulos. Cada celda es `String`, `int` o [Plata].
class Hoja {
  Hoja(this.nombre, this.anchos, this.filas);
  final String nombre;
  final List<int> anchos;
  final List<List<Object>> filas;
}

String _xml(String s) => s
    // Caracteres que XML no acepta: con uno solo, Excel no abre el archivo.
    .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F￾￿]'), '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

const _cabecera = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
const _main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
const _rel =
    'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
const _paq = 'http://schemas.openxmlformats.org/package/2006/relationships';
const _tipo = 'application/vnd.openxmlformats-officedocument.spreadsheetml';

String _hoja(Hoja h) {
  final b = StringBuffer(
    '$_cabecera<worksheet xmlns="$_main">'
    '<sheetViews><sheetView workbookViewId="0">'
    '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
    '</sheetView></sheetViews><cols>',
  );
  for (var i = 0; i < h.anchos.length; i++) {
    b.write(
      '<col min="${i + 1}" max="${i + 1}" width="${h.anchos[i]}" customWidth="1"/>',
    );
  }
  b.write('</cols><sheetData>');
  for (var f = 0; f < h.filas.length; f++) {
    b.write('<row r="${f + 1}">');
    for (var c = 0; c < h.filas[f].length; c++) {
      final ref = '${String.fromCharCode(65 + c)}${f + 1}';
      final v = h.filas[f][c];
      switch (v) {
        case Plata():
          b.write('<c r="$ref" s="1"><v>${v.numero}</v></c>');
        case int():
          b.write('<c r="$ref"><v>$v</v></c>');
        default:
          b.write(
            '<c r="$ref" t="inlineStr"${f == 0 ? ' s="2"' : ''}>'
            '<is><t xml:space="preserve">${_xml('$v')}</t></is></c>',
          );
      }
    }
    b.write('</row>');
  }
  b.write('</sheetData></worksheet>');
  return b.toString();
}

List<int> armarXlsx(List<Hoja> hojas) {
  final zip = Archive();
  void poner(String nombre, String texto) {
    final bytes = utf8.encode(texto);
    zip.addFile(ArchiveFile(nombre, bytes.length, bytes));
  }

  final n = hojas.length;
  poner(
    '[Content_Types].xml',
    '$_cabecera<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/xl/workbook.xml" ContentType="$_tipo.sheet.main+xml"/>'
        '<Override PartName="/xl/styles.xml" ContentType="$_tipo.styles+xml"/>'
        '${[for (var i = 1; i <= n; i++) '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="$_tipo.worksheet+xml"/>'].join()}'
        '</Types>',
  );
  poner(
    '_rels/.rels',
    '$_cabecera<Relationships xmlns="$_paq">'
        '<Relationship Id="rId1" Type="$_rel/officeDocument" Target="xl/workbook.xml"/>'
        '</Relationships>',
  );
  poner(
    'xl/workbook.xml',
    '$_cabecera<workbook xmlns="$_main" xmlns:r="$_rel"><sheets>'
        '${[for (var i = 1; i <= n; i++) '<sheet name="${_xml(hojas[i - 1].nombre)}" sheetId="$i" r:id="rId$i"/>'].join()}'
        '</sheets></workbook>',
  );
  poner(
    'xl/_rels/workbook.xml.rels',
    '$_cabecera<Relationships xmlns="$_paq">'
        '${[for (var i = 1; i <= n; i++) '<Relationship Id="rId$i" Type="$_rel/worksheet" Target="worksheets/sheet$i.xml"/>'].join()}'
        '<Relationship Id="rId${n + 1}" Type="$_rel/styles" Target="styles.xml"/>'
        '</Relationships>',
  );
  // Estilos: 0 normal, 1 plata (#,##0.00), 2 título en negrita.
  poner(
    'xl/styles.xml',
    '$_cabecera<styleSheet xmlns="$_main">'
        '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>'
        '<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
        '<fills count="2"><fill><patternFill patternType="none"/></fill>'
        '<fill><patternFill patternType="gray125"/></fill></fills>'
        '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
        '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
        '<cellXfs count="3"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
        '<xf numFmtId="4" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
        '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/></cellXfs>'
        '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
        '</styleSheet>',
  );
  for (var i = 1; i <= n; i++) {
    poner('xl/worksheets/sheet$i.xml', _hoja(hojas[i - 1]));
  }
  return ZipEncoder().encodeBytes(zip);
}
