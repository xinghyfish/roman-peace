#!/usr/bin/env python3
"""Capture, publish and check the illustrated game guide. Run from any directory."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode=True
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
WORK=ROOT/'.build/atlas'
HTML=HERE/'output/罗马一日·设定集.html'
PDF=HERE/'output/pdf/罗马一日·设定集.pdf'
LOCK=HERE/'edition.lock.json'
GAME_RECORD=HERE/'capture.json'
def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
def block(paths):
    h=hashlib.sha256()
    for p in sorted(paths):
        h.update(p.relative_to(ROOT).as_posix().encode())
        h.update(digest(p).encode())
    return h.hexdigest()
def watch():
    return {
        '游戏版本和场景':block([ROOT/'project.godot',ROOT/'export_presets.cfg',*ROOT.glob('scenes/**/*.tscn')]),
        '城市与玩法':block([*ROOT.glob('scripts/**/*.gd'),*ROOT.glob('scripts/**/*.gdshader')]),
        '游戏图像':block(ROOT.glob('art/**/*.png')),
        '游戏声音':block(ROOT.glob('audio/**/*.wav')),
        '采集脚本':digest(HERE/'snapshot.gd')}
def load(p):
    return json.loads(p.read_text(encoding='utf-8'))
def save(p,obj):
    p.write_text(json.dumps(obj,ensure_ascii=False,sort_keys=True,indent=2)+'\n',encoding='utf-8')
def ensure(test,msg):
    if not test:raise SystemExit(msg)
def capture():
    default='/Applications/Godot.app/Contents/MacOS/Godot'
    godot=os.environ.get('GODOT') or shutil.which('godot') or default
    cap=WORK/'captures'
    cap.mkdir(parents=True,exist_ok=True)
    log=WORK/'capture.log'
    stamp=watch()
    subprocess.run([godot,'--path',str(ROOT),'--resolution','1440x864','--audio-driver','Dummy',
                    '--log-file',str(log),'--quit-after','1500','--script','docs/atlas/snapshot.gd'],cwd=ROOT,check=True)
    output=log.read_text()
    ensure('ATLAS sites=' in output and 'ERROR:' not in output,'场景读取失败，请检查 '+str(log))
    data=load(WORK/'game.json')
    names=['room'+i for i in data['rooms']]+['street'+str(i) for i in data['captures']]+data['moments']
    dest=HERE/'plates'
    dest.mkdir(exist_ok=True)
    for name in names:
        png=cap/(name+'.png')
        ensure(png.stat().st_mtime>= (WORK/'game.json').stat().st_mtime,'缺少新截图 '+str(png))
        subprocess.run(['cwebp','-quiet','-q','91',str(png),'-o',str(dest/(name+'.webp'))],check=True)
    shutil.copyfile(WORK/'game.json',HERE/'game.json')
    ensure(stamp==watch(),'采集期间游戏内容发生变化，请重新采集')
    save(GAME_RECORD,stamp)
def editorial():
    inputs=[p for p in HERE.iterdir() if p.suffix in ('.txt','.json','.gd','.py','.html','.js','.cjs','.css') and p!=LOCK]
    inputs.extend((HERE/'plates').glob('*.webp'))
    inputs.extend((ROOT/'docs'/f) for f in ('立面对照.jpg','观兽通道.png','双燕宅.png','时辰与天气.png'))
    return block(inputs)
def metadata(book):
    return {'版本':book.ver,'地标':len(book.sites),'室内':len(book.rooms),'互动':book.n_points,
            '座位':book.n_seats,'居民':len(book.people),'动物':len(book.db['animals']),'资料':len(book.refs),
            '正文与图版':editorial(),'PDF':digest(PDF),'HTML':digest(HTML)}
def generate(book):
    HTML.parent.mkdir(parents=True,exist_ok=True)
    PDF.parent.mkdir(parents=True,exist_ok=True)
    tmp=WORK/'tmp/pdfs'
    tmp.mkdir(parents=True,exist_ok=True)
    env=os.environ.copy()
    bundled=Path.home()/'.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules'
    if bundled.exists():env['NODE_PATH']=os.pathsep.join(filter(None,[env.get('NODE_PATH'),str(bundled)]))
    before=editorial()
    with tempfile.TemporaryDirectory(dir=tmp) as td:
        folder=Path(td)
        src=folder/'guide.html'
        dst=folder/'guide.pdf'
        src.write_text(book.render(),encoding='utf-8')
        subprocess.run(['node',str(HERE/'print.cjs'),str(src),str(dst),td],cwd=ROOT,env=env,check=True)
        ensure(before==editorial() and watch()==load(GAME_RECORD),'排版过程中内容有变化，请重新运行')
        ensure(dst.is_file() and dst.stat().st_size>50000,'PDF 导出失败')
        src.replace(HTML)
        dst.replace(PDF)
    save(LOCK,metadata(book))
def run():
    parser=argparse.ArgumentParser(description='更新《罗马一日》设定集')
    args=parser.add_mutually_exclusive_group()
    args.add_argument('--check',action='store_true',help='仅检查是否与当前游戏同步')
    args.add_argument('--capture',action='store_true',help='重采实机数据与图版，交由编辑核对')
    args.add_argument('--refresh',action='store_true',help='先重采，再生成 HTML、PDF')
    opts=parser.parse_args()
    if opts.refresh or opts.capture:capture()
    if opts.capture:return
    ensure(GAME_RECORD.exists(),'缺少游戏快照记录，请先执行 --capture')
    record=load(GAME_RECORD)
    changes=[k for k,v in watch().items() if v!=record.get(k)]
    ensure(not changes,'设定集需要重新核对（'+'、'.join(changes)+'）。请更新相关章节与版本札记，并执行 --refresh。')
    import book
    book.verify()
    if not opts.check:generate(book)
    ensure(all(p.is_file() for p in [LOCK,HTML,PDF]),'设定集成品缺失，请运行 build.py。')
    state=metadata(book)
    ensure(load(LOCK)==state,'正文、图版或发布文件有变化，请运行 build.py 重新排版。')
    print('设定集与游戏同步　'+'　'.join(f'{k} {v}' for k,v in list(state.items())[:8]))
if __name__=='__main__':run()
