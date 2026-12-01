#!/usr/bin/env python3
"""Author small original RGBA chart emblems, inspired by P0534's bronze/gold.

No source map pixels or third-party icon assets. Requires Pillow; not an
installation/runtime dependency. Regenerate from the repository root.
"""
from pathlib import Path
import math
import random
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1] / 'Logres/Media/Compass'
S = 256
rng = random.Random(538)

def make_medallion():
    image = Image.new('RGBA', (S, S))
    pixels = image.load()
    for y in range(S):
        for x in range(S):
            dx, dy = (x - 127.5) / 2, (y - 127.5) / 2
            r = math.hypot(dx, dy)
            if r > 63: continue
            angle = math.atan2(dy, dx)
            # Dark center, recessed progress track, engraved metallic bevels.
            shade = .82 + .20 * math.cos(angle + 1.9)
            noise = rng.uniform(-5, 5) + 2 * math.sin(x * .29 + y * .51)
            if r < 40: rgb = (76, 48, 25)
            elif r < 42: rgb = (155, 109, 55)
            elif r < 53: rgb = (49, 34, 23)
            elif r < 55: rgb = (192, 134, 61)
            elif r < 58: rgb = (110, 68, 29)
            elif r < 60: rgb = (217, 163, 83)
            elif r < 62: rgb = (115, 71, 31)
            else: rgb = (53, 29, 13)
            alpha = min(255, int(max(0, 63-r)*510))
            pixels[x,y] = tuple(max(0,min(255,int(c*shade+noise))) for c in rgb)+(alpha,)
    d = ImageDraw.Draw(image)
    # Cardinal engraved accents at rim, not progress marks.
    for angle in (0, math.pi/2, math.pi, 3*math.pi/2):
        cx,cy=128+114*math.sin(angle),128-114*math.cos(angle)
        pts=[]
        for a,b in ((0,-6),(5,0),(0,6),(-5,0)):
            pts.append((cx+a*math.cos(angle)-b*math.sin(angle),cy+a*math.sin(angle)+b*math.cos(angle)))
        d.polygon(pts,fill=(185,132,65,255),outline=(77,43,20,255))
    return image

def make_fire(lit=True):
    image=Image.new('RGBA',(S,S))
    d=ImageDraw.Draw(image)
    # A compact inked stone hearth with copper, gold and ivory flames.
    d.ellipse((28,170,228,233),fill=(32,18,10,180))
    for i in range(10):
        a=2*math.pi*i/10
        x=128+83*math.cos(a);y=191+26*math.sin(a)
        shade=82+int(20*math.cos(a))
        d.polygon([(x-22,y-10),(x-10,y-21),(x+12,y-19),(x+23,y-3),(x+14,y+15),(x-14,y+16)],fill=(shade+25,shade+4,shade-15,255),outline=(48,29,15,255),width=3)
    for x1,y1,x2,y2 in ((81,195,167,166),(84,164,173,197)):
        d.line((x1,y1,x2,y2),fill=(64,34,17,255),width=18)
        d.line((x1,y1,x2,y2),fill=(125,70,29,255),width=9)
    if not lit:
        for x,y in ((113,184),(139,177),(150,190),(120,194)):
            d.ellipse((x-4,y-3,x+4,y+3),fill=(102,72,46,255),outline=(55,38,25,255))
        return image
    d.polygon([(130,24),(146,55),(141,79),(159,64),(170,91),(165,115),(190,97),(196,135),(178,165),(153,182),(119,181),(90,170),(69,145),(80,116),(86,88),(106,108),(105,75),(122,58)],fill=(113,48,18,255),outline=(68,30,14,255),width=4)
    d.polygon([(130,45),(142,83),(138,105),(158,83),(169,115),(163,134),(182,122),(176,150),(153,173),(123,176),(96,160),(83,137),(101,120),(111,137),(111,96)],fill=(209,91,20,255))
    d.polygon([(129,79),(136,120),(151,108),(157,142),(143,165),(122,170),(105,155),(108,134),(119,120)],fill=(246,166,39,255))
    d.polygon([(131,123),(139,145),(129,165),(118,154)],fill=(255,224,132,255))
    for x,y in ((118,33),(159,43),(183,77),(89,63)):
        d.ellipse((x-2,y-2,x+2,y+2),fill=(244,180,66,235))
    return image

if __name__ == '__main__':
    for name,image in [('chart_medallion.tga',make_medallion()),('chart_campfire.tga',make_fire()),('chart_embers.tga',make_fire(False))]:
        image.resize((128,128),Image.Resampling.LANCZOS).save(ROOT/name)
