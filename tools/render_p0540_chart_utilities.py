#!/usr/bin/env python3
"""Original bronze chart utility emblems, no imported Blizzard art.
Authoring-only Pillow dependency; run from any directory.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import math

ROOT = Path(__file__).resolve().parents[1] / 'Logres/Media/Compass'
S = 256
GOLD=(224,174,94,255)
DARK=(68,39,19,255)
INK=(103,67,31,255)
LIGHT=(239,203,133,255)

def plate():
    im=Image.new('RGBA',(S,S));d=ImageDraw.Draw(im)
    d.ellipse((6,6,250,250),fill=(55,32,17,255),outline=(130,83,36,255),width=8)
    d.ellipse((17,17,239,239),fill=(106,68,33,255),outline=GOLD,width=7)
    d.ellipse((29,29,227,227),fill=(72,47,26,255),outline=INK,width=4)
    d.arc((22,22,234,234),195,325,fill=LIGHT,width=5)
    d.arc((22,22,234,234),15,145,fill=DARK,width=5)
    return im,d

def tracking():
    im,d=plate()
    d.ellipse((58,58,198,198),outline=(160,110,55,255),width=6)
    for i in range(8):
        a=i*math.pi/4;R=89 if i%2==0 else 63;w=14 if i%2==0 else 9
        x=128+R*math.sin(a);y=128-R*math.cos(a)
        p=(128+w*math.cos(a),128+w*math.sin(a));q=(128-w*math.cos(a),128-w*math.sin(a))
        d.polygon([p,(x,y),q,(128,128)],fill=GOLD if i%2==0 else (161,112,59,255),outline=DARK,width=2)
    d.polygon([(128,39),(128,128),(109,128)],fill=LIGHT)
    d.ellipse((119,119,137,137),fill=LIGHT,outline=DARK,width=3)
    return im

def calendar():
    im,d=plate()
    d.rounded_rectangle((58,66,198,193),radius=9,fill=(163,117,59,255),outline=DARK,width=6)
    d.rectangle((67,88,189,182),fill=(213,172,103,255),outline=INK,width=4)
    d.rectangle((67,75,189,102),fill=(114,64,31,255))
    for x in (89,165):
        d.line((x,55,x,91),fill=DARK,width=14);d.line((x,55,x,91),fill=GOLD,width=7)
    for y in (117,142,167):
        for x in (87,128,169):
            d.rectangle((x-7,y-5,x+7,y+5),fill=INK)
    d.rectangle((121,136,135,147),fill=(133,41,23,255))
    return im

def mail():
    im=Image.new('RGBA',(S,S));d=ImageDraw.Draw(im)
    d.rounded_rectangle((17,47,239,212),radius=14,fill=(50,27,13,230))
    d.rounded_rectangle((23,36,233,198),radius=10,fill=(173,127,66,255),outline=DARK,width=7)
    d.polygon([(31,43),(128,126),(225,43)],fill=(220,180,109,255),outline=INK,width=6)
    d.line((31,186,109,108),fill=INK,width=5);d.line((225,186,147,108),fill=INK,width=5)
    d.ellipse((100,99,157,156),fill=(113,34,20,255),outline=(66,24,14,255),width=5)
    d.ellipse((110,109,147,146),outline=(182,75,43,255),width=4)
    d.polygon([(128,114),(139,128),(128,141),(117,128)],fill=(187,94,46,255))
    return im

if __name__=='__main__':
    for name,im in [('chart_tracking.tga',tracking()),('chart_calendar.tga',calendar()),('chart_mail.tga',mail())]:
        im.resize((128,128),Image.Resampling.LANCZOS).save(ROOT/name)
