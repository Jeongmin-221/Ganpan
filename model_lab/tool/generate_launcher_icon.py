"""Generate original Model Lab artwork and Android resources; Pillow only.

Shared geometry drives SVG, Android vectors and antialiased PNGs. No font,
brand asset, model download or external image-generation service is used.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "design" / "launcher"
RES = ROOT / "android" / "app" / "src" / "main" / "res"
TEAL, INK, WHITE = "#08B6A7", "#00564F", "#F5FFF9"
BUBBLE = "M36,26 H72 Q84,26 84,38 V63 Q84,75 72,75 H46 L29,84 V73 Q24,71 24,63 V38 Q24,26 36,26 Z"
ARROWS = ("M38,43 H70 M63,36 L70,43 L63,50", "M70,60 H38 M45,53 L38,60 L45,67")


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(value, encoding="utf-8")


def svg(viewbox="18 18 72 72", background=True):
    bg = f'<rect width="108" height="108" fill="{TEAL}"/>' if background else ""
    arrows = "".join(f'<path d="{p}"/>' for p in ARROWS)
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="{viewbox}" role="img" aria-labelledby="title">
<title id="title">Traversation Model Lab — language exchange speech bubble</title>
{bg}<g transform="translate(54 54) scale(.84) translate(-54 -54)"><path d="{BUBBLE}" fill="{WHITE}"/>
<g fill="none" stroke="{INK}" stroke-width="5.5" stroke-linecap="round" stroke-linejoin="round">{arrows}</g>
</g></svg>
'''


def render(size, round_mask=False, mono=False):
    # Adaptive viewport is 108dp, launcher mask viewport is the inner 72dp.
    scale = size * 4 / 72
    image = Image.new("RGBA", (size * 4, size * 4), TEAL if not mono else "#CDEBE4")
    d = ImageDraw.Draw(image)
    def xy(point): return tuple(round((54+(v-54)*.84-18)*scale) for v in point)
    # Quadratic bubble path, sampled directly so all formats share the silhouette.
    points = [(36,26),(72,26)]
    def quad(start, control, end):
        for n in range(1,33):
            t=n/32
            points.append(((1-t)**2*start[0]+2*(1-t)*t*control[0]+t*t*end[0],
                           (1-t)**2*start[1]+2*(1-t)*t*control[1]+t*t*end[1]))
    quad((72,26),(84,26),(84,38)); points.append((84,63))
    quad((84,63),(84,75),(72,75)); points.extend([(46,75),(29,84),(29,73)])
    quad((29,73),(24,71),(24,63)); points.append((24,38))
    quad((24,38),(24,26),(36,26))
    d.polygon([xy(p) for p in points], fill=WHITE if not mono else INK)
    stroke = INK if not mono else "#CDEBE4"
    width = round(5.5*.84*scale)
    for line in [[(38,43),(70,43)],[(63,36),(70,43),(63,50)],
                 [(70,60),(38,60)],[(45,53),(38,60),(45,67)]]:
        d.line([xy(p) for p in line], fill=stroke, width=width, joint="curve")
        radius=width/2
        for point in line:
            x,y=xy(point); d.ellipse((x-radius,y-radius,x+radius,y+radius),fill=stroke)
    if round_mask:
        mask=Image.new("L",image.size); md=ImageDraw.Draw(mask)
        md.ellipse((0,0,*image.size),fill=255); image.putalpha(mask)
    return image.resize((size,size),Image.Resampling.LANCZOS)


def main():
    ART.mkdir(parents=True,exist_ok=True)
    write(ART/"model-lab-icon.svg",svg())
    write(ART/"adaptive-foreground.svg",svg("0 0 108 108",False))
    render(1024).save(ART/"model-lab-icon-1024.png")
    for density,size in [("mdpi",48),("hdpi",72),("xhdpi",96),("xxhdpi",144),("xxxhdpi",192)]:
        directory=RES/f"mipmap-{density}"; directory.mkdir(parents=True,exist_ok=True)
        render(size).save(directory/"ic_launcher.png")
        render(size,True).save(directory/"ic_launcher_round.png")
    vector_head='<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">\n'
    group='  <group android:pivotX="54" android:pivotY="54" android:scaleX="0.84" android:scaleY="0.84">\n'
    paths=group+f'  <path android:fillColor="{WHITE}" android:pathData="{BUBBLE}"/>\n'
    for path in ARROWS:
        paths+=f'  <path android:fillColor="#00000000" android:strokeColor="{INK}" android:strokeWidth="5.5" android:strokeLineCap="round" android:strokeLineJoin="round" android:pathData="{path}"/>\n'
    write(RES/"drawable/ic_launcher_foreground.xml",vector_head+paths+'</group>\n</vector>\n')
    # evenOdd transparent arrow cutouts preserve the exchange mark under any tint.
    cutouts="M38,40.25 H63 V33.25 L73.89,43 L63,52.75 V45.75 H38 Z M70,57.25 H45 V50.25 L34.11,60 L45,69.75 V62.75 H70 Z"
    write(RES/"drawable/ic_launcher_monochrome.xml",vector_head+group+
          f'  <path android:fillColor="#FFFFFFFF" android:fillType="evenOdd" android:pathData="{BUBBLE} {cutouts}"/>\n</group>\n</vector>\n')
    write(RES/"values/ic_launcher_colors.xml",f'<resources><color name="model_lab_launcher_background">{TEAL}</color></resources>\n')
    for version in [26,33]:
        mono='  <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>\n' if version==33 else ""
        adaptive='<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n  <background android:drawable="@color/model_lab_launcher_background"/>\n  <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'+mono+'</adaptive-icon>\n'
        for name in ['ic_launcher.xml','ic_launcher_round.xml']:
            write(RES/f'mipmap-anydpi-v{version}'/name,adaptive)
    # A small inspection sheet, never an app/runtime asset.
    sheet=Image.new('RGB',(820,310),'#F1F6F4'); draw=ImageDraw.Draw(sheet)
    font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',18)
    for i,(label,round_,mono) in enumerate([('Color',False,False),('Round mask',True,False),('Themed',True,True)]):
        pic=render(192,round_,mono); sheet.paste(pic,(28+i*270,28),pic)
        draw.text((28+i*270,234),label,fill=INK,font=font)
    for i,size in enumerate([48,32,24]):
        pic=render(size,True); sheet.paste(pic,(535+i*78,268),pic)
    sheet.save(ART/'launcher-preview.png')
    print('Generated original 1024 PNG/SVG, adaptive, round, monochrome and density icons.')


if __name__=='__main__': main()
