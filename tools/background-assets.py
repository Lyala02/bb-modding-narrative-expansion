"""Reproduce the three early background exports from their preserved masters."""
from pathlib import Path
import argparse,io
from PIL import Image
import background_frame

ROOT=Path(__file__).resolve().parents[1]
SOURCE=ROOT/'assets-source/backgrounds/0.6.0'
NAMES=('ne_corpse_carter','ne_tollboat_hand','ne_disbanded_levy')

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('command',choices=['export','check']);args=parser.parse_args()
    for name in NAMES:
        master=SOURCE/'masters'/(name+'.png');image=Image.open(master).convert('RGBA')
        image=image.resize((56,56),Image.Resampling.LANCZOS);image=background_frame.render(image)
        buffer=io.BytesIO();image.save(buffer,format='PNG');payload=buffer.getvalue()
        target=ROOT/'mod/gfx/ui/backgrounds'/(name+'.png')
        if args.command=='export':target.write_bytes(payload)
        elif target.read_bytes()!=payload:raise ValueError('Background export drift: '+name)
    print('PASS 3 early background vector-frame exports; preserved illustration masters')

if __name__=='__main__':main()
