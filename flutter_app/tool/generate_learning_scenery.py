"""Editable source for eight original Traversation SVG travel environments.

Run from any directory: python -X utf8 tool/generate_learning_scenery.py
Requires fontTools only for outlining the already bundled Noto Sans KR signage.
No downloaded art, raster images, SVG filters, runtime fonts, or animation.
"""
from pathlib import Path
from xml.sax.saxutils import escape

from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/learning_scenes'
FONT = TTFont(ROOT / 'assets/reference/NotoSansKR-700.ttf')
GLYPHS = FONT.getGlyphSet()
CMAP = FONT.getBestCmap()
UNITS = FONT['head'].unitsPerEm


def rect(x, y, w, h, fill, radius=0, stroke=None, sw=2):
    edge = f' stroke="{stroke}" stroke-width="{sw}"' if stroke else ''
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{radius}" fill="{fill}"{edge}/>'


def path(d, fill='none', stroke=None, sw=3):
    edge = f' stroke="{stroke}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round"' if stroke else ''
    return f'<path d="{d}" fill="{fill}"{edge}/>'


def ellipse(x, y, rx, ry, fill):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}"/>'


def group(content, transform='', ident=None):
    name = f' id="{ident}"' if ident else ''
    return f'<g{name} transform="{transform}">{content}</g>'


def label(text, x, baseline, size, color, max_width=500):
    """Actual Korean outlines; Flutter's SVG renderer does not require <text>."""
    advance = sum(GLYPHS[CMAP[ord(c)]].width for c in text)
    scale = min(size / UNITS, max_width / advance)
    cursor = 0
    pieces = []
    for char in text:
        name = CMAP[ord(char)]
        pen = SVGPathPen(GLYPHS)
        GLYPHS[name].draw(pen)
        pieces.append(f'<path transform="translate({cursor},0)" d="{pen.getCommands()}"/>')
        cursor += GLYPHS[name].width
    return f'<g aria-label="{escape(text)}" fill="{color}" transform="translate({x - advance * scale / 2},{baseline}) scale({scale},{-scale})">'+''.join(pieces)+'</g>'


def cloud(x, y, scale=1):
    shape = 'M0 27C-6 13 9 5 23 10C27-7 54-9 64 7C83-2 103 11 98 28Z'
    return group(path(shape, '#FFFDF2'), f'translate({x},{y}) scale({scale})')


def background(sky, hills, ground, afternoon=False):
    s = rect(0, 0, 720, 640, sky)
    s += ellipse(565 if not afternoon else 140, 109, 42, 42, '#FFE5A0')
    s += cloud(60, 80, .9) + cloud(375, 52, 1.2) + cloud(600, 190, .65)
    s += path('M-30 281Q50 190 131 232Q215 125 310 228Q401 166 481 236Q591 134 752 260V400H-30Z', hills)
    s += path('M-20 309Q71 246 165 290Q255 199 364 290Q452 238 541 285Q641 224 746 300V430H-20Z', '#C2D5BD')
    s += path('M0 384Q300 351 720 379V640H0Z', ground)
    return group(s, ident='sky-and-distant-hills')


def distant_town(colors=('#D8CCB2', '#C7CEBE', '#DCC7AE')):
    s = ''
    for i, (x, y, w, h) in enumerate([(0, 239, 93, 141), (92, 271, 82, 103),
            (260, 248, 96, 129), (359, 214, 76, 166), (458, 263, 115, 127), (611, 239, 109, 161)]):
        c = colors[i % 3]
        s += rect(x, y, w, h, c, 5)
        s += path(f'M{x-4} {y+3}L{x+w/2} {y-25}L{x+w+4} {y+3}Z', '#B7BFA9')
        for col in range(2):
            for row in range(2):
                s += rect(x + 15 + col * 34, y + 26 + row * 40, 17, 23, '#ECEDDA', 3)
    return group(s, ident='distant-neighborhood')


def lane(ground='#E6D7BD', paved=True):
    s = path('M315 345L414 345L704 640H81Z', ground)
    s += path('M315 345L81 640M414 345L704 640', stroke='#D0BFA2', sw=4)
    if paved:
        for y, left, right in [(399, 280, 465), (445, 245, 510), (502, 203, 567), (572, 143, 636)]:
            s += path(f'M{left} {y}Q{(left+right)/2} {y+8} {right} {y}', stroke='#D6C5AA', sw=2)
        for x, y, w in [(308, 417, 28), (380, 462, 34), (282, 518, 38), (460, 545, 43), (350, 591, 56), (195, 582, 36), (496, 607, 48)]:
            s += path(f'M{x} {y}h{w}l8 8h-{w}Z', '#EEDFC6')
    return group(s, ident='street-and-perspective')


def tree(x, y, scale=1, pink=False):
    dark, mid, light = ('#D98A88', '#ECA6A0', '#F7C2B2') if pink else ('#6C9472', '#85AA7D', '#ACC48D')
    s = ellipse(0, 4, 49, 10, '#C3C6A1')
    s += path('M-7 0L-5-98H7L10 0Z', '#A48460')
    s += path('M1-65L-25-99M2-53L27-86', stroke='#A48460', sw=6)
    s += path('M-48-69C-71-87-57-115-35-118C-42-145-10-160 10-148C30-169 61-150 54-126C80-110 66-77 46-73C25-53-15-54-32-65Z', dark)
    s += path('M-48-104C-51-125-31-139-11-133C-4-153 26-150 34-130C57-132 68-107 50-91C25-83-2-94-14-86C-33-80-54-87-48-104Z', mid)
    s += path('M-33-118Q-19-143 0-127Q21-145 32-124Q18-108-2-111Q-20-105-33-118Z', light)
    return group(s, f'translate({x},{y}) scale({scale})')


def planter(x, y, scale=1, flowers=False):
    s = ellipse(0, 5, 27, 7, '#C4B79B')
    s += path('M-21-29H21L15 0Q0 8-15 0Z', '#C38360')
    s += rect(-24, -35, 48, 10, '#E0A17A', 4)
    s += path('M0-36C-35-30-34-57-21-62Q-6-63 0-42C-13-84 12-84 9-52C22-83 41-63 19-41C35-51 39-31 0-36Z', '#608F6C')
    s += path('M0-38Q-16-65-15-72Q5-69 7-41Q17-64 28-65Q30-48 10-38Z', '#8DB184')
    if flowers:
        for px, py in [(-16,-65),(4,-73),(20,-60)]:
            s += path(f'M{px} {py}C{px-13} {py-13} {px+3} {py-22} {px+8} {py-8}C{px+25} {py-9} {px+19} {py+7} {px+6} {py+2}Z', '#F3B497')
            s += ellipse(px+5,py-5,4,4,'#F9DA8C')
    return group(s, f'translate({x},{y}) scale({scale})')


def window(x, y, w, h, wood='#6A8D86', lit=False):
    s = rect(x-5, y-5, w+10, h+10, '#FFF4DB', 7)
    s += rect(x, y, w, h, '#F7D69A' if lit else '#B5D5CF', 4)
    s += path(f'M{x+5} {y+5}h{w*.48}L{x+5} {y+h*.8}Z', '#F6F4DD')
    s += path(f'M{x+w*.55} {y+4}h{w*.2}L{x+8} {y+h-4}H{x+4}Z', '#D4E7DC')
    s += path(f'M{x+w/2} {y}V{y+h}M{x} {y+h*.6}H{x+w}', stroke=wood, sw=4)
    s += rect(x-8, y+h+2, w+16, 7, wood, 3)
    return s


def door(x, y, w, h, color):
    s = rect(x-5,y-6,w+10,h+7,'#FFF1D4',4)
    s += rect(x,y,w,h,color,3)
    s += rect(x+8,y+10,w-16,h*.58,'#C4DBCD',3)
    s += path(f'M{x+9} {y+12}h{w*.45}L{x+9} {y+h*.55}Z','#EEF1D9')
    s += rect(x+w-11,y+h*.68,4,13,'#F6D992',2)
    s += path(f'M{x-9} {y+h+2}h{w+22}l8 9h-{w+30}Z','#BDB196')
    return s


def awning(x, y, w, color, cream='#FFF2D8'):
    s = path(f'M{x} {y}h{w}l14 32H{x-14}Z',color)
    for i in range(1,8,2):
        a=x+w*i/8;b=x+w*(i+1)/8
        s+=path(f'M{a} {y}H{b}L{b+(-14+28*(i+1)/8)} {y+32}H{a+(-14+28*i/8)}Z',cream)
    scallops = ''.join(f'q{-(w+28)/16} 10 {-(w+28)/8} 0' for _ in range(8))
    s+=path(f'M{x-14} {y+32}H{x+w+14}v10'+scallops+f'V{y+32}Z',color)
    s+=path(f'M{x-14} {y+32}H{x+w+14}',stroke='#8B7660',sw=2)
    return s


def shop(x, base, w, h, wall, side, accent, title, roof=False, balcony=False):
    y=base-h
    s=path(f'M{x} {base}L{x+w} {base}L{x+w+71} {base+31}L{x+49} {base+36}Z','#C8B99B')
    s+=path(f'M{x+w} {y}l26-16V{base-15}l-26 15Z',side)
    s+=rect(x,y,w,h,wall,6)
    s+=path(f'M{x} {y}l26-16h{w}l-26 16Z','#F5E4C7')
    if roof:
        s+=path(f'M{x-18} {y+4}Q{x+w*.25} {y-19} {x+w*.52} {y-57}Q{x+w*.8} {y-17} {x+w+23} {y+4}Q{x+w/2} {y+19} {x-18} {y+4}Z',accent)
        for i in range(1,10):
            sx=x-8+i*(w+20)/10
            s+=path(f'M{sx} {y+7}Q{sx-2} {y-8} {x+w*.52} {y-49}',stroke='#D3A586',sw=2)
        s+=path(f'M{x-19} {y+6}Q{x+w/2} {y+20} {x+w+24} {y+6}',stroke='#7B6757',sw=6)
    else:
        s+=rect(x-8,y-8,w+17,13,accent,4)
    if balcony:
        s+=window(x+20,y+25,w-40,47,accent)
        s+=rect(x+10,y+65,w-20,8,accent,3)
        for i in range(9):
            s+=path(f'M{x+18+i*(w-36)/8} {y+55}v23',stroke=accent,sw=3)
    sign_y=y+(86 if balcony else 23)
    s+=rect(x+15,sign_y+4,w-30,47,'#CCB18A',7)
    s+=rect(x+15,sign_y,w-30,47,accent,6)
    s+=label(title,x+w/2,sign_y+34,29,'#FFF6DE',w-52)
    lower=sign_y+83
    s+=window(x+20,lower,w*.48,base-lower-19,accent)
    s+=door(x+w*.69,lower-4,w*.21,base-lower+4,accent)
    s+=awning(x+8,lower-27,w-16,accent)
    s+=path(f'M{x+10} {base-3}H{x+w-8}',stroke=side,sw=5)
    for bx,by in [(x+9,sign_y+61),(x+w-34,base-14),(x+9,base-42)]:
        s+=path(f'M{bx} {by}h18m-9 5h20',stroke=side,sw=2)
    return group(s)


def menu_board(x, y, title='메뉴', color='#476C5B'):
    s=ellipse(x+12,y+5,32,8,'#C5B79D')
    s+=path(f'M{x-23} {y}l7-78h44l17 78M{x-17} {y-13}h54',stroke='#997552',sw=6)
    s+=rect(x-18,y-76,47,62,color,4)
    s+=label(title,x+5,y-52,17,'#FFF1D5',40)
    s+=path(f'M{x-8} {y-39}h25m-25 9h17m-17 9h23',stroke='#D9DDC1',sw=2)
    return s


def table(x, y, scale=1):
    s=ellipse(2,6,50,12,'#C8BA9B')
    s+=path('M-22-35L-29 0M22-35L30 0M-38-45V-10M38-45V-10',stroke='#8E7559',sw=5)
    s+=ellipse(0,-40,43,12,'#BE9267')+ellipse(0,-44,43,12,'#F2D5A5')
    s+=rect(-8,-63,15,16,'#FFF9E6',3)+path('M7-59q14 0 9 9H7',stroke='#FFF9E6',sw=4)
    s+=ellipse(0,-63,7,2,'#8D6E53')
    s+=path('M-41-21h-20v-34M42-21h20v-34',stroke='#6E9280',sw=6)
    return group(s,f'translate({x},{y}) scale({scale})')


def lamp(x,y,scale=1):
    s=ellipse(9,4,24,7,'#BCB79B')
    s+=path('M0 0V-146q0-27 25-27h10',stroke='#647E70',sw=7)
    s+=path('M18-170q0-21 30-21q25 0 25 21Z','#789181')
    s+=ellipse(45,-169,25,6,'#FFE2A3')
    s+=rect(-9,-8,18,9,'#647E70',3)
    return group(s,f'translate({x},{y}) scale({scale})')


def bicycle(x,y,scale=1):
    s=ellipse(0,4,74,9,'#C8B99A')
    for px in [-43,43]:
        s+=f'<circle cx="{px}" cy="-22" r="26" fill="#E3D9BD" stroke="#688077" stroke-width="5"/>'
        s+=path(f'M{px} -47v50m-25-25h50',stroke='#B6BDA4',sw=2)
    s+=path('M-43-22L-14-60L9-22H-43M-14-60H26L9-22M26-60L43-22M26-60L25-73H39M-14-60L-18-71H-31',stroke='#C48460',sw=5)
    return group(s,f'translate({x},{y}) scale({scale})')


def bench(x,y,scale=1):
    s=ellipse(3,4,66,9,'#B8BC98')
    s+=path('M-48-18L-53 0M48-18L53 0M-50-37v24M50-37v24',stroke='#6B8272',sw=6)
    s+=rect(-59,-22,118,12,'#D3AE79',4)
    s+=rect(-58,-55,116,11,'#DDBB88',4)+rect(-58,-40,116,11,'#DDBB88',4)
    return group(s,f'translate({x},{y}) scale({scale})')


def foliage():
    s=path('M0 598Q21 568 53 583Q60 542 93 557Q122 555 132 586Q173 578 196 614L205 640H0Z','#71976E')
    s+=path('M0 621Q31 590 63 612Q87 579 113 610Q151 603 169 640H0Z','#91AE7C')
    s+=path('M720 571Q683 559 673 594Q641 573 625 608Q592 590 568 640H720Z','#678C6D')
    s+=path('M720 611Q689 590 667 623Q641 609 620 640H720Z','#95AF80')
    for x,y in [(40,608),(90,587),(143,624),(658,623),(695,592)]:
        s+=path(f'M{x} {y}q-11-22 1-35q15 21-1 35Z','#B5C991')
    return group(s,ident='foreground-garden')


def restaurant():
    s=background('#F8E5CF','#DED7B7','#E6D6B8',True)+distant_town()+lane()
    mid=shop(23,472,252,265,'#F2D7A8','#D7B78B','#A46C50','김밥',True)
    mid+=shop(466,443,189,221,'#EAC8AB','#C7AA8F','#618574','국수')
    mid+=tree(695,457,.9)+planter(294,486,.8)+planter(38,500,.85,True)
    mid+=menu_board(210,531)+table(520,500,.75)
    mid+=path('M272 236Q385 280 480 242',stroke='#9B8E70',sw=2)
    for x,y in [(301,249),(347,260),(395,262),(443,254)]:
        mid+=path(f'M{x} {y-3}v14',stroke='#9B8E70',sw=2)+ellipse(x,y+17,7,9,'#EFBD7F')
    return s+group(mid,ident='restaurant-alley')+foliage()


def cafe():
    s=background('#E8EFDC','#C9D4B9','#D8DCBE')+distant_town(('#D4D4BE','#D9D5B9','#DCCDB2'))+lane('#E7D9BE')
    mid=tree(52,439,1.35)+shop(139,479,294,291,'#F4E2BD','#D6C49F','#6B8D78','카페',False,True)
    mid+=shop(511,409,153,174,'#E0C5AA','#C1AD97','#AE8870','꽃집')
    mid+=table(485,530,1)+table(617,476,.6)+planter(124,501,.85,True)
    mid+=planter(436,479,.7,True)+bicycle(294,563,.7)
    mid+=path('M498 315V257h69v58Z','#F2D4A7','#A9906C',3)
    mid+=label('커피',532,286,22,'#795B43',58)
    return s+group(mid,ident='cafe-terrace')+foliage()


def transport():
    s=background('#DFEEF1','#C6D8CD','#DADCC6')+distant_town(('#CEDBD3','#BCCDC8','#D0D7C9'))
    mid=rect(0,421,720,219,'#D5CDB6')+path('M0 455H720V582H0Z','#9EAFA7')
    mid+=path('M0 473H720M0 568H720',stroke='#EFF0DA',sw=4)
    for x in range(40,720,105): mid+=rect(x,519,55,5,'#F5E6BB',2)
    mid+=shop(29,408,177,199,'#ECD9B4','#CABB9A','#71918B','역')
    # Glass bus shelter: transparent-looking flat color, no blur or filter.
    mid+=path('M452 273H681L697 289H435Z','#6A8B7E')
    mid+=rect(449,290,7,155,'#648578',3)+rect(676,290,7,155,'#648578',3)
    mid+=rect(460,299,207,118,'#C6DFD4',5)
    mid+=path('M468 304h90l-86 99h-4Z','#E6EBD6')
    mid+=bench(566,440,.6)+rect(614,318,36,55,'#F7E8C7',4)
    mid+=path('M622 330h20m-20 9h15m-15 10h20',stroke='#9AAE99',sw=3)
    mid+=rect(391,295,7,152,'#6A8375',3)+rect(371,263,47,51,'#668E89',12)
    mid+=label('버스',395,294,17,'#FFF3D7',42)
    # Bus has a side and front plane, consistent with the architectural view.
    bus=ellipse(8,10,145,15,'#879D8B')
    bus+=path('M115-139l27 15v118l-27 18Z','#3F756C')
    bus+=rect(-140,-143,262,149,'#609B8B',22)
    bus+=rect(-130,-129,184,67,'#BADBD5',9)+rect(65,-126,42,113,'#E0D3A6',5)
    bus+=path('M-123-120h75l-59 52h-16Z','#EAF2E2')
    for x in [-68,-9,53]: bus+=path(f'M{x}-128v64',stroke='#528477',sw=5)
    bus+=rect(-128,-48,176,9,'#D9E6BD',3)+rect(-139,-16,260,14,'#4C7C6D',5)
    for x in [-85,79]:
        bus+=ellipse(x,1,23,25,'#4A665B')+ellipse(x,1,12,13,'#E0DFC2')
    bus+=rect(-129,-29,20,8,'#F9DA8D',3)+rect(109,-28,9,8,'#D9A486',2)
    bus+=label('서울',-33,-84,25,'#4F786C',108)
    mid+=group(bus,'translate(282,499)')+tree(711,427,1.05)+planter(17,448,.8)
    return s+group(mid,ident='station-and-bus-stop')+foliage()


def shopping():
    s=background('#F6E8DB','#D9D2BA','#DFD4BA')+distant_town()+lane('#E8D9BF')
    mid=shop(25,466,237,245,'#EAD4BC','#C6AB91','#A96C67','시장',False,True)
    mid+=shop(467,455,221,249,'#F3DFB3','#D8BB8C','#6D8D78','상점')
    # Low fruit stall integrates with the store frontage.
    mid+=path('M443 439h215v64H443Z','#B49167')+rect(438,431,225,14,'#D7B07C',4)
    for x in range(452,648,35):
        mid+=rect(x,449,28,40,'#CBAB7D',3)+path(f'M{x+3} 454l20 28m0-28l-20 28',stroke='#AE8C60',sw=2)
        mid+=ellipse(x+13,426,13,10,'#E6AE6A')+ellipse(x+22,417,11,10,'#D9945F')
    mid+=awning(431,365,228,'#BF7B65')
    mid+=path('M179 184Q367 240 551 177',stroke='#AB987A',sw=2)
    for i,(x,y) in enumerate([(221,198),(277,210),(337,215),(397,208),(457,196),(509,184)]):
        mid+=path(f'M{x} {y}v29l22-7V{y-3}Z',['#D19B73','#83A28B','#D7BC7D'][i%3])
    mid+=planter(291,489,.8)+menu_board(112,527,'입구','#805F54')+tree(703,415,.85)
    return s+group(mid,ident='market-street')+foliage()


def stay():
    s=background('#E8E8ED','#CFCFC5','#DCD4C4',True)+distant_town(('#D5CFCA','#D3D6C8','#DED3BD'))+lane('#E3D8C5')
    mid=shop(71,492,276,328,'#F0DFBE','#CCBBA4','#7D839B','숙소',False,True)
    # A second upper floor and a porch make a quiet lodging street.
    for x in [104,186,268]:
        mid+=window(x,187,43,49,'#7D839B',True)
    mid+=path('M61 163L95 123H356L371 163Z','#8D92A1')
    mid+=rect(98,115,256,10,'#A4A6AE',4)
    mid+=shop(484,428,165,194,'#D9D9BD','#B7B9A2','#78947C','게스트')
    mid+=tree(678,469,1.18)+tree(30,428,.8)+bench(478,532,.8)
    mid+=planter(61,520,1,True)+planter(365,507,.8)
    suitcase=rect(-21,-44,42,49,'#B98865',8)+path('M-10-44v-15h20v15',stroke='#826C56',sw=5)
    suitcase+=path('M-11-34V-5M11-34V-5',stroke='#E4C49B',sw=3)
    suitcase+=ellipse(-12,8,4,5,'#637A6B')+ellipse(12,8,4,5,'#637A6B')
    mid+=group(suitcase,'translate(333,530)')+lamp(414,485,.78)
    return s+group(mid,ident='guesthouse-garden')+foliage()


def directions():
    s=background('#E5EEDB','#C4D5BA','#D8DABD')+distant_town(('#D3D8BE','#D9D4BD','#D3CDB3'))
    s+=path('M312 350H405L525 463L720 512V640H544L350 494L122 640H0V561L235 441Z','#E9DCC0')
    s+=path('M0 556L234 438L311 350M720 508L526 459L407 350',stroke='#C9BCA0',sw=5)
    mid=shop(9,429,164,193,'#EEDBBA','#CAB99A','#85916F','안내')
    mid+=shop(552,419,137,166,'#DECAA9','#C1AC8B','#B48B69','가게')
    mid+=tree(91,508,1.3)+tree(639,500,1.25)+tree(470,404,.65)
    mid+=rect(346,259,12,251,'#937C57',4)
    mid+=path('M284 263H397L420 282L397 302H284Z','#6A9278')
    mid+=label('역',348,290,23,'#FFF1D2',83)
    mid+=path('M416 319H309L285 339L309 359H416Z','#C79469')
    mid+=label('관광',355,347,22,'#FFF1D2',83)
    mid+=path('M290 377H395L419 397L395 416H290Z','#AAB281')
    mid+=label('입구',351,405,22,'#FFF6DE',83)
    # A physical neighborhood map, not a floating map icon.
    mid+=rect(457,393,7,110,'#8B805D',2)+rect(532,393,7,110,'#8B805D',2)
    mid+=rect(442,338,111,102,'#A7946D',6)+rect(449,345,97,87,'#F1E7C7',3)
    mid+=path('M458 416l20-23-7-28m7 28l26 9 31-43m-31 43v22',stroke='#9BB58D',sw=7)
    mid+=ellipse(504,402,5,5,'#C78663')
    mid+=bench(228,530,.65)+planter(420,517,.75)+lamp(540,483,.75)
    return s+group(mid,ident='neighborhood-crossroads')+foliage()


def sightseeing():
    s=background('#E6EBDC','#C4D0B7','#DAD4B7')
    s+=path('M0 344Q190 286 365 347Q514 304 720 340V504H0Z','#B3C29D')
    s+=path('M311 354H409L637 640H99Z','#E8D8B9')
    mid=tree(78,438,1.45,True)+tree(655,439,1.5,True)
    # Stone enclosure and an open hanok gateway, with visible inner courtyard.
    mid+=rect(115,340,487,127,'#C7BEA1',3)
    for row in range(4):
        yy=350+row*29
        for col in range(9):
            xx=118+col*60+(row%2)*-30
            if xx<585:
                mid+=rect(xx,yy,55,24,['#D7CEB2','#CFC5A6','#DED5B9'][(row+col)%3],3)
    mid+=path('M103 338H611L597 320H118Z','#7D8C79')
    mid+=rect(228,289,264,184,'#D7B388',4)
    mid+=path('M284 471V353Q359 315 433 353V471Z','#6F8772')
    mid+=path('M300 471V363Q360 335 418 363V471Z','#DAD8B6')
    mid+=path('M307 471L348 392H376L413 471Z','#EFE2C1')
    mid+=path('M187 285Q260 275 360 209Q456 276 532 285Q362 317 187 285Z','#6D8175')
    for xx in range(210,518,23):
        mid+=path(f'M{xx} 293Q{xx+6} 270 360 219',stroke='#98A38A',sw=3)
    mid+=path('M185 289Q360 319 534 289',stroke='#526E63',sw=9)
    for xx in [245,462]:
        mid+=rect(xx,300,17,176,'#B48A60',4)+rect(xx-5,463,27,11,'#D0C4A3',3)
    mid+=rect(312,299,96,37,'#536F60',4)+label('관광',360,326,24,'#F8E9BC',80)
    mid+=path('M170 479H549L565 494H152Z','#B9AF90')
    mid+=path('M155 494H565L581 508H139Z','#CFC2A0')
    mid+=bench(589,529,.65)+planter(180,499,.8,True)+planter(544,500,.8,True)
    return s+group(mid,ident='hanok-and-courtyard')+foliage()


def everyday():
    s=background('#F7E9D5','#D6D5B7','#DAD5B7',True)+distant_town()+lane('#EADCC0')
    mid=shop(31,458,223,229,'#E5C4A4','#C7A78C','#8A9B7B','동네',False,True)
    mid+=shop(470,449,199,237,'#EBDAB6','#C9BA9B','#B28B6E','책방')
    mid+=tree(408,411,.83)+tree(706,457,1.12)+bench(343,532,1.05)
    mid+=bicycle(159,538,.68)+planter(469,490,.8,True)+planter(19,500,.9)
    # Low neighborhood garden, water fountain and posted notice board.
    mid+=rect(286,345,8,87,'#8B805E',3)+rect(356,345,8,87,'#8B805E',3)
    mid+=rect(272,299,106,73,'#A58C64',6)+rect(279,306,92,58,'#EBDAB3',3)
    mid+=rect(287,316,30,34,'#F9EFCE',2)+rect(327,316,34,21,'#D0DBB7',2)
    mid+=path('M290 325h22m-22 8h16m36 14h14',stroke='#BAA98A',sw=2)
    mid+=ellipse(541,547,38,10,'#C1BB9B')+rect(527,504,28,39,'#A3B5A1',5)
    mid+=ellipse(541,503,23,8,'#C4D0B7')+path('M541 502v-17h12',stroke='#749183',sw=5)
    return s+group(mid,ident='everyday-neighborhood')+foliage()


SCENES = dict(restaurant=restaurant, cafe=cafe, transport=transport,
              shopping=shopping, stay=stay, directions=directions,
              sightseeing=sightseeing, everyday=everyday)

if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    for category, draw in SCENES.items():
        svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="720" height="640" viewBox="0 0 720 640">'
               f'<title>Traversation {category} travel scenery</title>' + draw() + '</svg>\n')
        svg = svg.replace('><', '>\n<')
        (OUT / f'{category}.svg').write_text(svg, encoding='utf-8')
        print(f'{category}: {len(svg.encode()) // 1024} KiB')
