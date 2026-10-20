from pathlib import Path
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_CELL_VERTICAL_ALIGNMENT

root=Path(__file__).resolve().parents[1]
source=root/'docs/PRD_CONVERSATION_INTERPRETER_v1.2.md'
out=root/'Ganpan_대화통역기_PRD_v1.2.docx'
doc=Document();section=doc.sections[0]
section.page_width=Inches(8.5);section.page_height=Inches(11)
section.top_margin=section.bottom_margin=Inches(.7)
section.left_margin=section.right_margin=Inches(.8)
section.different_first_page_header_footer=False
for name,size in [('Normal',11),('Title',23),('Heading 1',16),('Heading 2',13),('Subtitle',11)]:
 style=doc.styles[name];style.font.name='Malgun Gothic';style.font.size=Pt(size);style.font.color.rgb=RGBColor(0,0,0)
 style.element.get_or_add_rPr().rFonts.set(qn('w:eastAsia'),'맑은 고딕')
 style.paragraph_format.space_after=Pt(6)
 style.paragraph_format.line_spacing=1.08
 if name.startswith('Heading'):style.paragraph_format.space_before=Pt(12)
# Remove inherited Word template rules and East Asian line-grid expansion.
for border in list(doc.styles.element.iter(qn('w:pBdr'))): border.getparent().remove(border)
for grid in list(section._sectPr.iter(qn('w:docGrid'))): grid.getparent().remove(grid)
for style in doc.styles:
 if style.type == 1:
  snap=OxmlElement('w:snapToGrid');snap.set(qn('w:val'),'0');style.element.get_or_add_pPr().append(snap)
doc.settings.odd_and_even_pages_header_footer=False
doc.styles['Subtitle'].font.italic=False
for part in [section.header,section.first_page_header,section.even_page_header]:
 p=part.paragraphs[0];p.text='Ganpan  |  개발 및 디자인 검토';p.runs[0].font.size=Pt(9);p.runs[0].font.color.rgb=RGBColor(0,0,0)
for part in [section.footer,section.first_page_footer,section.even_page_footer]:
 p=part.paragraphs[0];p.text='PRD v1.2   ·   ';p.alignment=WD_ALIGN_PARAGRAPH.RIGHT
 field=OxmlElement('w:fldSimple');field.set(qn('w:instr'),'PAGE');p._p.append(field)

def table(rows):
 t=doc.add_table(rows=1,cols=len(rows[0]));t.alignment=WD_TABLE_ALIGNMENT.CENTER;t.autofit=False
 widths=[.55,2.0,4.35] if len(rows[0])==3 else [1.55,5.35]
 for c,w in zip(t.columns,widths):c.width=Inches(w)
 for i,row in enumerate(rows):
  cells=t.rows[0].cells if i==0 else t.add_row().cells
  for j,(cell,text) in enumerate(zip(cells,row)):
   cell.width=Inches(widths[j]);cell.vertical_alignment=WD_CELL_VERTICAL_ALIGNMENT.CENTER
   cell.text=text
   pr=cell._tc.get_or_add_tcPr();borders=OxmlElement('w:tcBorders')
   for edge in ['top','left','bottom','right']:
    el=OxmlElement('w:'+edge);el.set(qn('w:val'),'single');el.set(qn('w:sz'),'4');el.set(qn('w:color'),'D9D9D9');borders.append(el)
   pr.append(borders)
   margins=OxmlElement('w:tcMar')
   for edge in ['top','left','bottom','right']:
    el=OxmlElement('w:'+edge);el.set(qn('w:w'),'90');el.set(qn('w:type'),'dxa');margins.append(el)
   pr.append(margins)
   shade=OxmlElement('w:shd');shade.set(qn('w:fill'),'E1EEF7' if i==0 else ('F7F9FA' if i%2==0 else 'FFFFFF'));pr.append(shade)
   for p in cell.paragraphs:
    p.paragraph_format.space_after=Pt(2);p.paragraph_format.line_spacing=1.1
    if j==0 and len(rows[0])==3:p.alignment=WD_ALIGN_PARAGRAPH.CENTER
    for r in p.runs:r.font.size=Pt(10);r.font.bold=i==0
  if i==0:
   repeat=OxmlElement('w:tblHeader');t.rows[0]._tr.get_or_add_trPr().append(repeat)
  trpr=t.rows[i]._tr.get_or_add_trPr();split=OxmlElement('w:cantSplit');trpr.append(split)
 doc.add_paragraph().paragraph_format.space_after=Pt(2)

lines=source.read_text(encoding='utf-8-sig').splitlines();i=0;new_page=False
while i<len(lines):
 line=lines[i].strip();i+=1
 if not line:continue
 if line=='---':new_page=True;continue
 if line.startswith('# '):doc.add_paragraph(line[2:],style='Title');continue
 if line.startswith('## '):
  p=doc.add_paragraph(line[3:],style='Heading 1');p.paragraph_format.page_break_before=new_page;new_page=False;continue
 if line.startswith('|'):
  rows=[line]
  while i<len(lines) and lines[i].strip().startswith('|'):rows.append(lines[i].strip());i+=1
  table([[v.strip() for v in row.strip('|').split('|')] for row in rows if not set(row.replace('|','').replace(' ','')).issubset({'-'})]);continue
 if len(line)>2 and line[0].isdigit() and line[1:3]=='. ':
  p=doc.add_paragraph(line.replace('. ','.\t',1));p.paragraph_format.left_indent=Pt(15);p.paragraph_format.first_line_indent=Pt(-15);p.paragraph_format.tab_stops.add_tab_stop(Pt(15));continue
 p=doc.add_paragraph(line)
 if line.startswith('버전 1.2'):p.style='Subtitle'
doc.core_properties.title='Ganpan 대화 통역기 개편 PRD';doc.core_properties.subject='개발 및 디자인 검토용 추가 명세'
doc.core_properties.author='Ganpan project';doc.core_properties.keywords='Ganpan, PRD, Interpreter, v1.2'
doc.save(out)
print(out)
