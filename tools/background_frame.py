"""Owned vector frame for native 56px backgrounds; existing illustration masters stay intact."""
from pathlib import Path
import xml.etree.ElementTree as ET
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[1]
SOURCE=ROOT/'assets-source/backgrounds/shared/frame.svg'

def render(picture):
    if picture.size!=(56,56):raise ValueError('Background frame requires the native 56px export')
    scale=8;frame=Image.new('RGBA',(56*scale,56*scale));draw=ImageDraw.Draw(frame)
    for circle in ET.parse(SOURCE).getroot():
        if circle.tag!='{http://www.w3.org/2000/svg}circle':raise ValueError('Unsupported owned frame geometry')
        x,y,r=(float(circle.get(k)) for k in ('cx','cy','r'))
        bounds=tuple(round(v*scale) for v in (x-r,y-r,x+r,y+r))
        fill=circle.get('fill');stroke=circle.get('stroke')
        draw.ellipse(bounds,fill=None if fill=='none' else fill,outline=stroke,width=max(1,round(float(circle.get('stroke-width','1'))*scale)))
    frame=frame.resize((56,56),Image.Resampling.LANCZOS)
    bounds=picture.getchannel('A').point(lambda a:255 if a>=16 else 0).getbbox()
    if bounds is None:raise ValueError('Empty background illustration')
    art=picture.crop(bounds);art.thumbnail((42,42),Image.Resampling.LANCZOS)
    frame.alpha_composite(art,((56-art.width)//2,(56-art.height)//2))
    return frame
