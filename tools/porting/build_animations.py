#!/usr/bin/env python3
"""Pack a curated set of real SWF timeline frames into a native Phaser sheet."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SPEC = ROOT / 'porting/animations.json'


def build():
    spec = json.loads(SPEC.read_text())
    cells, animations, sources, source_hashes, git_blobs, clips = [], {}, [], {}, {}, []
    for clip in spec['clips']:
        source = f'apache/source/movieclip/motion/people/people_{spec["model"]}/motion_0_{spec["model"]}_{clip["motion"]}_role.s118.swf'
        command = [sys.executable,str(ROOT/'tools/porting/catalog.py'),'extract',source,
                   '--kind','sprite','--symbol',str(clip['symbol']),'--frames',str(clip['frames'])]
        result = json.loads(subprocess.check_output(command,cwd=ROOT))
        directory = ROOT / result['directory']
        frames = sorted((p for p in directory.rglob('*.png') if p.parent.name.startswith('DefineSprite')),key=lambda p:int(p.stem))
        if len(frames) != clip['frames']:
            raise ValueError(f'{source}: expected {clip["frames"]} primary timeline frames, found {len(frames)}')
        unique = len({hashlib.sha256(p.read_bytes()).hexdigest() for p in frames})
        if unique < clip['minimumUnique']:
            raise ValueError(f'{source}: repeated pose export is not valid animation')
        start = len(cells)
        for frame in frames:
            image = Image.open(frame).convert('RGBA')
            if image.width > spec['frameWidth'] or image.height > spec['frameHeight'] * spec['originY']:
                raise ValueError('Frame exceeds fixed registration cell')
            cell = Image.new('RGBA',(spec['frameWidth'],spec['frameHeight']))
            cell.alpha_composite(image,((spec['frameWidth']-image.width)//2,round(spec['frameHeight']*spec['originY'])-image.height))
            cells.append(cell)
        animations[clip['name']] = {'start':start,'end':len(cells)-1,'frameRate':spec['fps'],'repeat':clip['repeat']}
        sources.append(source);source_hashes[source]=result['source_sha256']
        git_blobs[source]=subprocess.check_output(['git','rev-parse',':'+source],cwd=ROOT).decode().strip()
        clips.append({**clip,'source':source,'sha256':result['source_sha256'],'tool_version':result['tool_version'],
                      'unique_frames':unique,'cache_hit':result['cache_hit']})
    columns=spec['columns'];rows=(len(cells)+columns-1)//columns
    sheet=Image.new('RGBA',(columns*spec['frameWidth'],rows*spec['frameHeight']))
    for index,cell in enumerate(cells):sheet.alpha_composite(cell,((index%columns)*spec['frameWidth'],(index//columns)*spec['frameHeight']))
    output=ROOT/'native/public/assets/hero.png';sheet.save(output,optimize=True)
    metadata={'version':1,'model':spec['model'],'frameWidth':spec['frameWidth'],'frameHeight':spec['frameHeight'],
              'originY':spec['originY'],'frameCount':len(cells),'animations':animations,'clips':clips}
    # Cache hits describe build work, not the generated animation content.
    for clip in metadata['clips']:clip.pop('cache_hit')
    config=ROOT/'native/public/assets/hero.json';config.write_text(json.dumps(metadata,indent=2)+'\n')
    manifest_path=ROOT/'porting/assets.json';manifest=json.loads(manifest_path.read_text())
    manifest['assets']=[asset for asset in manifest['assets'] if asset['id'] not in ('hero-sheet','hero-animation-data')]
    for asset,path in [('hero-sheet',output),('hero-animation-data',config)]:
        manifest['assets'].append({'id':asset,'output':str(path.relative_to(ROOT)),
            'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'sources':sources,
            'source_hashes':source_hashes,'git_blobs':git_blobs,'extraction':'JPEXS 26.6.0 primary timeline PNG / fixed-cell atlas v1'})
    manifest_path.write_text(json.dumps(manifest,indent=2)+'\n')
    print(json.dumps({'frames':len(cells),'sheet':str(output.relative_to(ROOT)),
                      'clips':[{'name':c['name'],'frames':c['frames'],'unique':c['unique_frames']} for c in metadata['clips']]},indent=2))


if __name__=='__main__':build()
