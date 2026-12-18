"""Render the book from the same source for screen and paper. No network access."""
import base64
import html
import json
import math
import re
import subprocess
from pathlib import Path
from urllib.parse import urlsplit
from hashlib import sha256

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CACHE = ROOT / '.build/atlas/media'
CACHE.mkdir(parents=True, exist_ok=True)
escape = html.escape
def read(name):
    return (HERE/name).read_text(encoding='utf-8')
def rows(name):
    return [s.split('|') for s in read(name+'.txt').splitlines() if s.strip()]
def sections(name):
    result=[]
    for record in rows(name):
        head=record[0]
        if head.startswith('# '):
            result.append((head[2:],record[1],[]))
        else:
            result[-1][2].append((int(head),*record[1:]))
    return result

db=json.loads(read('game.json'))
editions=json.loads(read('editions.json'))
ver=editions[-1][0]
sites={int(i):s for i,s in db['sites'].items()}
rooms={int(i):r for i,r in db['rooms'].items()}
sitegroups=sections('sites')
roomgroups=sections('rooms')
indices=[i for _,_,group in sitegroups for i,*_ in group]
room_ids=[i for _,_,group in roomgroups for i,*_ in group]
refs={int(id_):(org,title,topic,url) for id_,org,title,topic,url in rows('sources')}
people=db['people']+[a for r in rooms.values() for a in r['people']]
n_points=sum(len(r['props']) for r in rooms.values())
n_seats=sum(r['seats'] for r in rooms.values())
ids={k:n+1 for n,k in enumerate(indices)}
chapters=[]
media={}
used=set()
def verify():
    if sorted(sites)!=sorted(indices):raise ValueError('地标条目有遗漏或重复')
    if sorted(rooms)!=sorted(room_ids):raise ValueError('室内条目有遗漏或重复')
    if any(len(set(a['choices']))!=2 for a in people):raise ValueError('居民发言选项缺失')
    if len(refs)!=len(rows('sources')):raise ValueError('文献编号重复')
    for k,(_,_,_,url) in refs.items():
        if not url.startswith('https://') or ' ' in url:raise ValueError(f'无效文献地址 {k}')
    for _,_,group in sitegroups:
        for i,kind,ns,hist,game in group:
            if not hist or not game or not ns or kind not in ['遗址','传说','创作']:raise ValueError(i)
            if not all(int(n) in refs for n in ns.split()):raise ValueError(ns)
    for i,s in sites.items():
        if not (ROOT/s['image']).is_file():raise ValueError(s['image'])
        if s['room']>=0 and rooms[s['room']]['site']!=i:raise ValueError(s['name'])
    cfg=(ROOT/'export_presets.cfg').read_text()
    if re.search('application/short_version="([^"]+)"',cfg).group(1)!=ver:raise ValueError('请先更新版本札记')

def inline(path):
    path=Path(path)
    if not path.is_absolute():path=ROOT/path
    key=path.relative_to(ROOT).as_posix()
    if key not in media:
        src=path
        if path.suffix in ['.png','.wav']:
            audio=path.suffix=='.wav'
            target=CACHE/(sha256(path.read_bytes()).hexdigest()+('.mp3' if audio else '.webp'))
            if not target.exists():
                if audio:
                    subprocess.run(['ffmpeg','-loglevel','error','-y','-i',str(path),'-t','12','-af','afade=t=out:st=10.7:d=1.2','-b:a','128k',str(target)],check=True)
                else:
                    subprocess.run(['cwebp','-quiet','-q','92',str(path),'-o',str(target)],check=True)
            src=target
        fmt={'.webp':'image/webp','.jpg':'image/jpeg','.mp3':'audio/mpeg'}[src.suffix]
        media[key]='data:'+fmt+';base64,'+base64.b64encode(src.read_bytes()).decode('ascii')
    return escape(key)

def img(path,alt='',cls=''):
    return f'<img class="{cls}" data-media="{inline(path)}" alt="{escape(alt)}" decoding="sync">'
def art(i,cls=''):
    return img(sites[i]['image'],sites[i]['name'],cls)
def site_image(i):
    sprite=art(i)
    if i not in db['captures']:return sprite
    street=inline(HERE/f'plates/street{i}.webp')
    return sprite.replace('<img ',f'<img data-street="{street}" ')
def plate(name,alt,cls=''):
    return img(HERE/f'plates/{name}.webp',alt,cls)
def num(n):return f'{n:02d}'
def cite(*nums):
    used.update(nums)
    return '<span class="cite">'+''.join(f'<a href="#ref-{n}" title="{escape(refs[n][1])}">〔{num(n)}〕</a>' for n in nums)+'</span>'
def link(i,label=''):
    return f'<a class="ref" href="#site-{i}">{label or sites[i]["name"]}</a>'
def clock(h):
    m=round(h*60)
    return f'{m//60:02d}:{m%60:02d}'
def add(key,title,series,body,desc='',mode='',bare=False):
    chapters.append(dict(id=key,title=title,series=series,content=body,desc=desc,mode=mode,bare=bare))
def h(text):
    return f'<h3>{text}</h3>'
def p(text):
    return f'<p>{text}</p>'
def note(head,body):
    return f'<aside><b>{head}</b><div>{body}</div></aside>'
def fig(src,cap,cls=''):
    return f'<figure class="{cls}">{src}<figcaption>{cap}</figcaption></figure>'
def row_art(items,cls=''):
    return f'<div class="row-art {cls}">'+''.join(fig(x,y) for x,y in items)+'</div>'
def parts(items,cls=''):
    return f'<div class="parts {cls}">'+''.join('<div>'+h(title)+p(text)+'</div>' for title,text in items)+'</div>'
def route(names):
    return '<div class="route">'+'<i>→</i>'.join(link(i) for i in names)+'</div>'

def opening():
    y,m,d,minutes=map(int,db['start'])
    date=f'公元 {y} 年 {m} 月 {d} 日'
    add('cover','罗马一日','ROMA',f'''
      <div class="frame"></div><div class="cover-inner">
      <div class="roman">A N N O　·　C X L V</div>
      <h1>罗马一日</h1><div class="subtitle">游 戏 设 定 集</div>
      <div class="portal"><div class="halo"></div>{art(24,'hero-art')}{img('art/hero0.png','税务官','walker')}</div>
      <div class="cover-foot">街 巷　·　图 案　·　城 中 人</div>
      <div class="roman bottom">ROMA　/　VOL. I　　　{ver}　{editions[-1][1]}</div></div>''',mode='cover',bare=True)
    add('morning','早晨，第一筐菜还在路上','序　/　ROMA',f'''
      <div class="opening-date">{date}　·　{minutes//60:02d}:{minutes%60:02d}　·　安敦宁·庇护在位</div>
      {fig(plate('street0','圆形剧场外的清晨'),'图一　圣道一侧。主角身后的拱门通往台下，街边的货摊已经撑起棚布。','spread')}
      <div class="lead">在城里做一天税务官，先去听听车轮声。</div>
      {p('出门时，你和斗兽场只隔着一段石板路。有人赶着入场，有人捧着水罐走过。若跟上一辆运菜的车，你会在远离竞技场的另一条街上认出它。晚上回家，白天卸下的那几筐菜，已经有了可以查对的数目。')}
      {p('我们想做一座会呼吸的罗马。玩家随时可以停下脚步，居民还有自己的事情要办。关心一座建筑时，先问每天有谁推门进去。关心一条水渠时，沿着它走到最后一个用水的人。')}
      {note('纪年','故事发生在公元 145 年的一个春日。皇位继承关系与马可当年担任执政官可查。今日的货单、对话与偶遇由游戏编写。'+cite(1,2))}''',mode='intro')
    add('contents','翻阅这座城','目录　/　INDEX','@CONTENTS@',mode='contents')
    atlas_map()
def atlas_map():
    # Same road centre lines and river function as the game. Positions mark thresholds.
    line=lambda pts:' '.join(f'{x},{y}' for x,y in pts)
    river=line(db['river'])
    roads=''.join(f'<polyline points="{line(zip(lane[1::2],lane[2::2]))}" stroke-width="{lane[0]*.8}"/>' for lane in db['roads'])
    drawing=f'''<svg viewBox="0 0 3300 2400" preserveAspectRatio="none" aria-hidden="true">
      <defs><pattern id="plots" width="84" height="72" patternUnits="userSpaceOnUse"><path d="M0,0 H84 V72 H0Z" fill="none" stroke="#c9bc9f" stroke-width="1.9" opacity=".42"/></pattern></defs>
      <rect width="3300" height="2400" fill="url(#plots)"/>
      <polyline points="{river}" fill="none" stroke="#76a69d" stroke-width="156"/>
      <polyline points="{river}" fill="none" stroke="#95bcb2" stroke-width="120"/>
      <g fill="none" stroke="#fff9e9" stroke-linejoin="round">{roads}</g>
      <g font-size="60" fill="#584a36" letter-spacing="10" font-family="Songti SC,serif">
      <text x="2810" y="373">北 ↑</text><text x="870" y="765">战神广场</text><text x="1380" y="1500">罗马广场</text>
      <text x="1830" y="2112">帕拉蒂尼山</text><text transform="translate(472,815) rotate(93)" fill="#154f50">台 伯 河</text>
      </g></svg>'''
    pins,entries=[],[]
    for i in indices:
        s=sites[i]
        cls='inside' if s['room']>=0 else 'outside'
        x,y=100*s['x']/3300,100*s['y']/2400
        pins.append(f'<a class="pin {cls}" style="left:{x:.3f}%;top:{y:.3f}%" href="#site-{i}" aria-label="{s["name"]}" title="{s["name"]}">{num(ids[i])}</a>')
        entries.append(f'<a class="{cls}" href="#site-{i}"><b>{num(ids[i])}</b>{s["name"]}</a>')
    add('map','从一扇门走向下一扇门','城图　/　FORMA URBIS',f'''
      <div class="mapbox">{drawing}{''.join(pins)}</div><div class="listing">{''.join(entries)}</div>''',
      '点编号可跳转到图版。朱红标出可入内的地点。方位与距离取自游戏，河道和街区经过压缩。','map')
def catalogue():
    for n,(title,desc,group) in enumerate(sitegroups,1):
        body=''
        for i,kind,ns,hist,choice in group:
            s=sites[i]
            rid=s['room']
            action=f'<a class="go" href="#room-{rid}">进入室内 →</a>' if rid>=0 else '街面观察'
            if i==78:action='可调节配水'
            source=cite(*(int(k) for k in ns.split()))
            evidence={'传说':'古代传说','遗址':'历史原型','创作':'同类参照'}[kind]
            body+=f'''<article class="site" id="site-{i}">
              <div class="elevation">{site_image(i)}<div><a href="#map">回城图</a><span>{action}</span></div></div>
              <div class="entry"><h3><b>{num(ids[i])}</b>{s['name']}</h3><em>{s['latin']}</em>
              <p><strong>{evidence}</strong>{hist}{source}</p><p><strong class="design">游戏取舍</strong>{choice}</p></div></article>'''
        add(f'group-{n}',title,f'壹　/　建筑与街巷　·　{num(n)}',body,desc,'catalogue')
def interiors():
    for n,(heading,sub,group) in enumerate(roomgroups,1):
        body=''
        for rid,title,prose,prompt in group:
            r=rooms[rid]
            hrs='—'.join(clock(x) for x in r['hours']) if r['hours'] else '私人住宅'
            body+=f'''<article class="room" id="room-{rid}">
            {fig(plate(f'room{rid}',sites[r['site']]['name']+'全景'),'　·　'.join(r['zones']))}
            <div><div class="roomref">{link(r['site'])}　{hrs}</div>{h(title)}{p(prose)}<p class="try">{prompt}</p>
            <div class="stats">{len(r['props'])} 处互动　/　{r['seats']} 处可坐　/　{len(r['people'])} 位居民</div></div></article>'''
        add(f'interiors-{n}',heading,'贰　/　室内与陈设　·　'+num(n),body,sub,'interiors')

def detail_patterns():
    add('repair','先量一扇门，再看整座院子','叁　/　图案与贴图　·　01',f'''
      <div class="compare">{img('docs/立面对照.jpg','女祭司之家、双子神庙和双燕宅的 1.3 与 1.4 对照')}
      <div class="critique">
      <div>{h('后廊退到花木之后')}{p('旧图把院子深处的开间也按街门增高，后廊因此被拉长。新版用门、庭、水池、后廊四段交代远近。先看水面在两座屋顶之间露出了多少。'+cite(10))}</div>
      <div>{h('让双马走上山墙')}{p('旧图正面的立像几乎和细柱一样窄。新版撤下两像，用相向的金马讲饮马传说。山墙是美术选择，泉边出土残件不能证明马像原在屋顶。'+cite(11))}</div>
      <div>{h('保留一只看得清的燕子')}{p('在实际步行距离上，旧版的浅色碎纹会糊成一团。新版削去碎点，给蓝色飞燕留出一整块浅底，白天、黄昏都能认得。')}</div>
      </div></div>
      {note('读图','每行左侧为 1.3，右侧为 1.4，均取自同位置实机画面。现有 '+str(db['profiles'])+' 组门洞测量中，最小净高为 '+str(round(db['min_door']))+' 个游戏单位。砖缝可以补高，屋顶、雕饰和人物保持各自比例。')}''',
      '同一段石板路、同一个站位。把目光从人物头顶移向屋顶，就能看见修改发生在哪里。','repair')
    add('swallow','燕子飞了两次','叁　/　图案与贴图　·　02',f'''
      {fig(plate('street45','双燕宅外立面与相邻面包铺'),'街面　/　绿门上方的白底蓝燕。相邻的店铺用面包和遮阳棚招呼客人。','spread')}
      <div class="mosaic-house">{img('art/room8.png','双燕宅中庭的双燕枝叶镶嵌画')}</div>
      {parts([('从街上认出家门','一只燕子在门楣上向右飞，翅膀切出两道长弧。走进中庭，地上的两只燕子已经相向收拢。这个家徽为主角一家创作，没有给它虚构古代纹章谱系。'),('另一道门槛','洛德出土的罗马镶嵌画把禽鸟、枝蔓与容器编入门槛构图。它的地点和年代均与主角家不同。这里借它说明装饰如何标出空间的交界。'+cite(47))])}
      {note('辨认','外墙只在双燕宅使用。地板取自住宅内景原画的下部，游戏把这一段单独铺在门和集雨池之间。')}''',
      '一只在屋外，两只在屋里。一个人回家时，重复的图案比路标更亲切。','swallow')
    add('ornaments','叶子、翅膀和一张侧脸','叁　/　图案与贴图　·　03',
      row_art([(art(13),'和平祭坛　/　连续饰带'),(art(37),'福斯蒂娜神庙　/　侧面像'),(art(3),'朱庇特神庙　/　展翼纹')],'tall')+
      parts([('一片叶子怎样铺满围墙','和平祭坛的下层浮雕从一丛莨苕出发，卷须分枝，展翼的天鹅隔段出现。画成一栋很小的建筑时，最先保留的是枝叶往复生长的节奏。游戏没有把这些天鹅认作双燕宅的燕子。'+cite(16)),('一张脸怎样标出一个年代','福斯蒂娜神庙真正有用的线索是文字。公元 161 年追加的献辞让今天的游客读到两个人的名字。城里的时间还在 145 年，于是只保留一位受献者。头像是给玩家的视觉提示。'+cite(12))])+
      row_art([(img('art/rooms/accents12.png','狮首饮泉'),'弧顶和狮首'),(img('art/day/domus4.png','家神龛'),'小尺度的屋顶'),(img('art/rooms/tavern6.png','陶瓮与枝叶纹'),'柜台上的枝叶')],'mini')+
      note('配色','红墙下的一条浅色细线，能把两块装饰分开。博斯科特雷卡塞别墅的红地壁画也用细长构件划分色面。这里比较构图和配色，不推断神庙门板原有的颜料。'+cite(44)),
      '正面山墙只有手指那么宽，细节要有先后。先认轮廓，再读色面，最后才取一个能记得住的符号。','ornaments')
    add('mosaics','鱼纹下面没有水','叁　/　图案与贴图　·　04',f'''
      <div class="mosaic-grid">
      <div class="pool-cut">{img('art/room3.png','浴场的海豚与浪花图案')}</div>
      <div>{h('浴场　·　回旋')}{p('两翼的海豚向中间转身，尾部顺着浪头弯起。走到水边以前，人已经先从脚下读到了水。')}</div>
      <div class="fish-cut">{img('art/room7.png','葡萄藤酒馆的鱼纹铺地')}</div>
      <div>{h('酒馆　·　横穿')}{p('两尾大鱼在水草之间错身而过，小鱼沿斜线把视线引向长桌。鱼纹周围的空地也是端菜、找座和添水的路线。')}</div></div>
      {fig(plate('room7','葡萄藤酒馆全景'),'葡萄藤酒馆　/　柜台靠北，两桌相接，过道与鱼纹重合。','ribbon')}
      {note('异地参照','奥斯蒂亚海神浴场在地面铺上海马、海豚和海神的队列。两间游戏室内各自设计了水生动物图案。它们没有沿用遗址的整幅构图，也不能当作这两间房的历史地坪记录。'+cite(46,47))}''',
      '把三块镶嵌画放在一起看。家里的鸟把人迎进中庭，浴场的浪花和酒馆的游鱼把人留在过道上。','mosaics')
    add('oven','柜台上有三个圆口','叁　/　图案与贴图　·　05',
      row_art([(img('art/rooms/tavern6.png','热食柜台'),'热食柜台'),(img('art/rooms/accents11.png','石磨'),'手磨'),(img('art/rooms/tavern7.png','炉子'),'面包炉')],'objects')+
      parts([('庞贝，公元一世纪','第五区热食店的砌筑柜台内嵌陶瓮，外侧画着动物和神话形象。游戏把圆形开口放大，色块提示里面盛着不同食物。三只瓮是为画面选择的数目。'+cite(42)),('奥斯蒂亚，另一间店','狄安娜街热食店让人看清柜台、水池、货架与厨房的相对关系。游戏把手磨和烤炉放在同一侧，顾客无需穿过整间餐厅就能取到面包。'+cite(41))])+
      fig(plate('street29','红白遮棚下的葡萄藤酒馆'),'葡萄藤酒馆　/　红白棚给街上的人指路，客人进门后循着炉火去西厢。','ribbon')+
      note('去试试','手磨消耗一份谷物。带面粉烘烤等三秒，用店里的面团等七秒。回来取面包，再坐到桌边。等待时间是游戏节奏，不能拿来还原古代烘焙。'),
      '一间虚构酒馆，把两座古城里留存的线索拼到了一起。','oven')
    add('wax','木板上的一道划痕','叁　/　图案与贴图　·　06',
      row_art([(img(f'art/day/domus{i}.png',s),s) for i,s in [(2,'书写板与笔'),(10,'筹码与钱币'),(15,'校银铜秤'),(1,'加封的钱箱')]],'mini')+
      parts([('能从实物知道什么','伦敦博物馆收藏的一块罗马木质书写板，年代约为公元 80 至 120 年。书写者在蜡层上刻字。这件实物记录了一名遭奴役女子的买卖，保留下来的日常文书也见证了不自由。'+cite(45)),('哪些细节是游戏创作','主角被设定为负责核对市集货单的地方税务官。玩家核对的是送达的菜筐数，尚未模拟具体税率或征税制度。四样器物让核数、复查和封存各有一个清楚的位置。')])+
      fig(plate('room8','住宅三间全景'),'从西向东　/　账房、中庭、卧房。书写板与卷宗格集中在画面左侧。','wide-room')+
      note('家宅尺度','罗马中庭住宅提供了集雨、会客和家务分区的参照。游戏特意留出独立账房，却只给这家人一个小中庭。这样的财富和空间安排是人物设定，不能推广到所有税务人员。'+cite(43)),
      '写在蜡上的字可以改。什么时候封账，决定了下一筐菜记在哪一页。','wax')

def lives():
    def person(name):
        return next(a for a in people if a['name']==name)
    figures=[('安敦宁·庇护','弗拉维皇宫','在位的皇帝。游戏让他先问打水人的意见，借两区争泉的请愿，把宫中的谈话带回街上。'),
       ('马可·奥勒留','尤利亚元老院','皇帝的养子，正担任第二次执政官。为他安排了发言前默念开场白的习惯，保留年轻人的紧张。'),
       ('马库斯·科尔内利乌斯·弗龙托','广场与元老院之间','马可的修辞老师。往来的书信给了游戏灵感。请马可写短些，反倒收到两封信，是我们给老师编的笑话。'),
       ('小福斯蒂娜','帕拉蒂尼山一带','皇帝的女儿，在这一年与马可成婚。街上的她挑选花冠、读信和回信。游戏没有给婚礼指定某一天。'),
       ('卢基乌斯·维鲁斯','尤利亚巴西利卡','庇护的另一位养子。这个春天，他在游戏里仍是个会被下棋吸引的年轻旁听者。')]
    def faces(items):
        return ''.join(f'''<div class="face">{img(person(name)['image'],name)}<div><h3>{name}<small>{place}</small></h3>{p(text)}</div></div>''' for name,place,text in items)
    add('portrait','当马可还在练习发言','肆　/　城中人　·　01',faces(figures)+
       note('读人物','年代与家庭关系据王朝史及《弗龙托书信集》附录年表。这里的相遇、工作位置和每一句台词都由游戏创作。人物贴图在多个角色之间共用。'+cite(1,2)),
       '把时间固定在庇护治下，就有机会在同一座城里遇见在位的皇帝和两位后来的皇帝。','portraits')
    voices=[person(n) for n in ['萨比娜','瓦莱里娅','菲利克斯','普布利乌斯']]
    body=''.join(f'''<div class="voice">{img(a['image'],a['name'])}<div><h3>{a['name']}<small>{a['role']}</small></h3>
    <blockquote>“{a['line']}”</blockquote><div class="small">{'　→　'.join(a['tasks'])}</div></div></div>''' for a in voices)
    add('voices','听他们说完，再跟一段路','肆　/　城中人　·　02',body+
       note('脚步','人物向四个方向行走。每个方向的四个姿势按移动距离轮换，停下就收步。居民遇到缺货、下雨或换班时，也会谈起眼前的事。'),
       '选自游戏的四段初遇对白。台词之后列出的是人物实际走过的工作顺序。','voices')
    pets=db['animals']
    rows=[]
    for kind,caption,story in [(0,'猫','去酒馆的餐厅找水碗，添水后等蜂蜜过来。它会先走到碗边，再低头喝水。双燕宅里的琥珀只在家里活动。'),
       (1,'狗','斗兽场附近的小麦会跟着人走一段。再摸一次，它便停下。猫狗都有自己的活动范围，遇到雨雪时，街上的猫狗会寻找屋檐。'),
       (2,'狮','努比亚狮住在西栏。可以靠近观察，等它转头。把长凳放在外围，是为了给想多看一会儿的人留个位置。'),
       (3,'豹','斑点豹沿东栏来回巡视。围栏把人的行走路线和动物的活动范围分开。两栏之间的空隙是玩家和引座员共用的通道。')]:
        group=[a for a in pets if a['kind']==kind]
        rows.append(f'''<article>{img(group[0]['image'],caption)}<div><h3>{caption}<small>{'、'.join(a['name'] for a in group)}</small></h3>{p(story)}</div></article>''')
    add('animals','蜂蜜听见了水声','肆　/　城中人　·　03','<div class="bestiary">'+''.join(rows)+'</div>'+
        fig(img('docs/观兽通道.png','主角在围栏南面看狮与豹'),'观兽通道　/　方便停留与观察的虚构布置。古代竞技场地下机械另见资料。'+cite(4),'ribbon'),
        f'城里有 {len(pets)} 只动物。面对玩家靠近这件事，它们各有自己的反应。','animals')

    boy=person('提图斯')
    add('messages','在拱门下，替孩子捎句话','肆　/　城中人　·　04',
        '<div class="pair">'+fig(plate('greeting','卢基乌斯向提图斯打招呼'),'卫兵先问　/　“小提图斯，今天也来等你爹？”')+fig(plate('response','提图斯停步回答'),'孩子回答　/　“我还得替他往上送一壶水！”')+'</div>'+
        parts([('等他们说完','两个人必须在同一处相遇，中间有墙或柜台挡路就不会开口。看气泡下方的尖角，顺着它找到说话的人。交谈结束，孩子还要去泉边，卫兵也得接着巡街。'),
               ('换你接一句','提图斯的父亲在看台上方拉遮阳篷。你可以抬头问“'+boy['choices'][0]+'”也可以笑着说“'+boy['choices'][1]+'”再听他讲讲妹妹的近路。')])+
        fig(plate('choices','提图斯的两种回答和一条口信'),'数字键或鼠标直接选一句。用上下键选中后按回车也可以。按 E 告辞。','ribbon')+
        note('捎一句话',f'这趟漫游里有 {db["errands"]} 条可代传的口信。答应提图斯，再找卢基乌斯，把卫兵的回话带给孩子。青色空心菱形标出可选的口信，城图上的标记指向收信人常去的地方。'),
        f'街上和八处公共建筑里，{len(people)} 位居民各有两句可选的发言。人物之间的私事和对白均为游戏创作。','messages')

def systems():
    bars=''
    for name,weights in zip(db['policies'],db['splits']):
        bars+=f'<div><strong>{name}</strong><div class="stack">'+''.join(f'<span style="width:{x}%">{x}%</span>' for x in weights)+'</div></div>'
    add('water','听水流到台伯河','伍　/　日常如何运转　·　01',
        '<div class="pair">'+fig(plate('street15','高架渠与菜地'),'高架渠　/　引水入城')+fig(plate('street78','分水池的三根管道'),'分水池　/　三路出水')+'</div>'+
        '<div class="barhead">游戏中的目标分配比例　　'+''.join(f'<em>{a}</em>' for a in db['branches'])+'</div><div class="bars">'+bars+'</div>'+
        parts([('一池水怎样分出去','按 G 走到分水池，按 E 改变优先方向。储水量会缓冲流量的变化。街泉、浴场和菜圃接到的水需要一点时间才会趋于新的比例。'),('水用过以后','街泉溢水和浴场余水大多流入排水系统，田里的水更多渗入土中。调成阵雨再按 R，可以沿主排水线找到河口。西岸的小沟就近入河。')])+
        note('史料边界','古代罗马有多条输水线路。游戏用一座分水池把三种去向放在同一画面。上表是游戏参数。地下线位、管数和比例均不代表考古测量。'+cite(34,35,36,37)),
        '从拱顶走到分水池，水开始有了去向。流出喷泉以后，它还要经过格栅与暗沟。','hydro')
    def px(i):return db['people'][i]
    route_steps=[(9,'收菜','一块田成熟，马罗割下一筐莴苣。已有三筐等车时，他会等空位再收。'),
                 (26,'运送','莱昂只有装到菜筐才能出发。货卸在集市的那一刻，才按当天日期登记。随后他停下饮马。'),
                 (27,'出售','维比娅先查库存，再把鲜菜摆出来。只有摆好且有货才会卖出一筐。售出和送达分开计数。')]
    flow=''.join(f'''<div>{img(px(i)['image'],px(i)['name'])}<h3>{px(i)['name']}<small>{step}</small></h3>{p(text)}</div>''' for i,step,text in route_steps)
    add('crop','账上多出一筐菜的时刻','伍　/　日常如何运转　·　02',
        '<div class="workers">'+flow+'</div>'+
        row_art([(img('art/life/item6.png','莴苣田'),'成熟的田畦'),(img('art/life/item5.png','菜篮'),'等待装运'),(img('art/life/item4.png','车厢'),'运送途中'),(art(75),'到货入摊')],'mini')+
        parts([('天气改变班次','雷雨中车夫会去水槽边暂避。等雨停，他从所在位置继续原来的工作，车上的货仍在。这样，避雨不会使一筐菜被卸两次。'),('为何要再核一次','在蜡板上核过账，封箱前又到一车，就需要再对一遍。若当天已经封存，后来送到的筐数单列在附页。睡到明早，才开始下一天的账。')])+
        note('观察法','先去车马集市看一次卸货，回家按顺序查看蜡板、算筹、钱箱与卷宗格。变动的数字来自实际送达的货，主角能从家中读到远处刚发生的事。'),
        '一份货单能把三位居民的工作和玩家的一间房联系起来。','crop')
    season=''.join(f'<div><b>{mm:g}</b><span style="height:{mm/max(db["mm"])*148:.1f}px"></span><em>{d:g}</em><i>{i+1}月</i></div>' for i,(mm,d) in enumerate(zip(db['mm'],db['days'])))
    add('climate','雨会落在哪一个下午','伍　/　日常如何运转　·　03',
        '<div class="climate-caption">罗马　1971—2000　/　柱上为月降水量（毫米），下方为平均雨日（天）</div><div class="climate">'+season+'</div>'+
        '<div class="skylist">'+'　·　'.join(db['weather'])+'</div>'+
        parts([('一年里的差别','用月平均雨日除以当月天数，估算有降水的机会。七月的雨日少，十一月明显增多。某场雨从哪一刻开始、持续多久，另由游戏生成。'+cite(48)),('同一天里的差别','换到清晨，雾可能尚未散去。午间较热时，一些居民会休息得更久。太阳落下以后，城防队员、圣火看守、宫门卫士和水务测量员换上夜间路线。')])+
        fig(img('docs/时辰与天气.png','游戏的时辰与天气面板'),'按 T 调整日期、速度与天气。默认现实一秒等于城里一分钟。','thinpic')+
        note('回拨时辰','同一次漫游中把日期调回去，自动预报可以重现。成交、采收和玩家互动会保留。退出游戏后，这次漫游才结束。现代气候数据只用来模拟季节差异。'),
        '八类天气随季节轮换。季节影响降雨机会，光照、地面湿度和街上行人的去向各自响应。','weather')
    add('snow','循着脚印走过圣道','伍　/　日常如何运转　·　04',
        '<div class="pair">'+fig(plate('dusting','初雪落在圣道和屋瓦上'),'初雪　/　路缘先白，石板的花纹还清楚。')+fig(plate('covered','同一位置的厚雪和车道'),'积雪　/　瓦色渐淡，常走的路还依稀可辨。')+'</div>'+
        fig(plate('winter_walk','脚印向西伸向提图斯拱门'),'向西步行　/　脚印一左一右，身后一串印子会慢慢被新雪填平。','ribbon')+
        parts([('瓦上和树上','看屋顶最上面的一道白边。雪顺着瓦脊、檐口和树冠的轮廓堆积，门洞仍然通透。走到台伯河边，桥上留得住雪，河面仍露着水色。'),
               ('雪化以后','雪停了，街面上还会留着积雪。天暖或下起雨来，融水进入水沟、菜畦和双燕宅的集雨池。留几步车辙，等一阵，再沿原路折返。')])+
        note('现代参照',f'欧洲航天局记载，2018 年罗马迎来了六年来的第一场雪。{cite(49)}游戏让十二月至次年二月的降水有 {db["winter_chance"]*100:g}% 的机会转为雪。积雪每个游戏小时增加 {db["snow_rate"]*60:g} 厘米，最厚 {db["depth"]:g} 厘米。数值为游玩设定。'),
        '按 T 选雪天，把流速拨到 12×，关掉面板。站在同一处看十来秒，再走几步。','snow')
    sounds=[('sol','拨弦曲','合成的拨弦声让出高频，给脚步与鸟鸣留出位置。'),('fountain','街泉','接近街泉时，水量和距离共同决定它有多响。'),('hooves','蹄声','马车移动时才有连续蹄声，走近车道就能听清。'),('rain','雨幕','连续雨声里叠上分散的雨点，让耳朵听见轻重。'),('night','夜虫','虫鸣随夜色加深，降雪时渐渐安静下来。'),('purr','猫的回应','靠近猫时，短促的声音把注意力拉回脚下。')]
    tracks=''.join(f'<div class="track"><b>{num(n)}</b><strong>{title}</strong><span>{prose}</span><button type="button" data-audio="{inline("audio/"+key+".wav")}" aria-label="播放{title}">试听</button></div>' for n,(key,title,prose) in enumerate(sounds,1))
    add('sounds','站着不动，也能听见城在走','伍　/　日常如何运转　·　05',
        fig(img('docs/双燕宅.png','双燕宅的夜间灯光'),'图版　/　1.3 夜间实景。灯火围着集雨池，街上的声音渐渐退远。','ribbon')+
        '<div class="tracks">'+tracks+'</div>'+note('声音设计','配乐和环境声由项目脚本合成。音色、调式和乐句属于当代游戏配乐。离线网页版可逐段试听这里的六份游戏音源。'),
        '试着在街泉附近等车经过，再把时辰拨到日落之后。每件东西都有自己的距离。','sounds')
    log=''.join(f'<div><b>{v}</b><strong>{title}</strong><span>{body}</span></div>' for v,title,body in editions[-5:])
    add('editions','一座会呼吸的罗马城','伍　/　设计札记',
        parts([('让玩家自己决定停在哪里','不必交出一份差事才能看见下一条街。可以听完市集的一段争论，也可以只在门口坐下，等一只猫从面前走过去。每次添一件陈设，都要留出靠近、使用和离开的余地。'),('城里的事要能追到来处','如果摊上的面包卖光了，沿着面包师、谷物和码头往回找。若水从高架渠进来，就要看得见水去了哪里。这样的因果让一次无目的的散步也有值得追下去的线索。')])+
        '<div class="log">'+log+'</div>'+
        note('未实装构想','一次缺货能否留在第二天的谈话里？例如雷雨耽误了菜车，第二天掌柜记得哪桌客人没喝到汤。值得保留的细节，是居民能说出自己昨天经历过的事。'),
        '做一座允许人慢慢认识的城。建筑提供地点，物件留下痕迹，角色会从别处带来消息。','editions')

def appendix():
    def resident(a):
        task=(a['tasks'] or ['在这里歇脚'])[0]
        return f'''<div class="resident">{img(a['image'],a['name'])}<div>
        <b>{a['name']}</b><small><span>{a['role']}</span>　{task}</small></div></div>'''
    add('street-names','街上会遇到的人','附录　/　居民名册　·　01',
        '<div class="roster">'+''.join(resident(a) for a in db['people'])+'</div>',
        f'街上共有 {len(db["people"])} 位居民。每人附一项当班时的活动，试着在他们做事的地方再遇一次。','street-names')
    public=[i for i in sorted(rooms) if rooms[i]['people']]
    for n in range(0,len(public),4):
        chunk=public[n:n+4]
        panels=''
        for i in chunk:
            r=rooms[i]
            panels+=f'<section><h3>{link(r["site"])}<small>{"—".join(clock(v) for v in r["hours"])}</small></h3><div class="roster">' + ''.join(resident(a) for a in r['people'])+'</div></section>'
        add('names-'+str(n),'当班的人与来访的人','附录　/　居民名册　·　'+num(2+n//4),
            panels,'每组首位是室内主人。时间指居民在场的日常时段，散场后仍可能遇到值守或收拾场地的人。','room-names')
    for first in range(0,len(refs),10):
        keys=list(refs)[first:first+10]
        items=''
        for n in keys:
            org,name,topic,url=refs[n]
            host=urlsplit(url).netloc.removeprefix('www.')
            items+=f'''<a class="source" id="ref-{n}" href="{escape(url)}" target="_blank" rel="noopener noreferrer">
            <b>{num(n)}</b><div><strong>{escape(name)}</strong><span>{escape(topic)}</span></div>
            <div><span>{escape(org)}</span><small>{host}</small></div></a>'''
        add('refs-'+str(first),'资料与延伸阅读','附录　/　出处　·　'+num(first//10+1),items,
            '页内〔编号〕与这里对应，点条目可打开馆藏或原文。条目用中文说明查阅内容，题名作了简译。','sources')
    add('after','下一次，换条路走','卷末　/　ITINERA',f'''
        <div class="walks"><h3>往泉边去</h3>{route([15,78,25,80])}
        <h3>从法庭走到圣火旁</h3>{route([7,39,4,6,24])}
        <h3>饿了就跟一段车</h3>{route([76,75,29,45])}</div>
        {fig(plate('street24','女祭司之家与庭院'),'维斯塔女祭司之家　/　在院墙以外，也能看见后廊的一点阳光。','endpic')}
        <div class="credit"><b>罗马一日　·　游戏设定集　{ver}</b>
        <p>依据 Godot 游戏《罗马一日》编写。图像来自本项目的原画、游戏贴图和实机画面，部分原画由 ImageGen 生成。建筑朝向、色彩和比例为游玩调整。正文对参考资料做中文概述，游戏对白与声景均为创作。</p>
        <p>本版辑录　{len(sites)} 处地标　/　{len(rooms)} 处室内　/　{len(people)} 位居民　/　{len(db['animals'])} 只动物　/　{len(refs)} 条资料</p></div>''',
        '三条短线索。沿途的每一个名字都能翻回那扇门。','after')
def contents():
    links=[('morning','扉页','四月二十一日的清晨'),('map','全城','街巷与入口索引'),('group-1','壹','建筑原型与街面图版'),('interiors-1','贰','九处室内与陈设'),
       ('repair','叁','从壁画、镶嵌画到游戏贴图'),('portrait','肆','居民、动物与街头口信'),('water','伍','水、货物、时辰、雪与声音'),
       ('street-names','附录一','居民名册与当班时间'),('refs-0','附录二','资料与延伸阅读'),('after','卷末','三条散步路线')]
    numbers={a['id']:n for n,a in enumerate(chapters,1)}
    toc=''.join(f'<a href="#{key}"><em>{left}</em><span>{label}</span><i></i><b>{num(numbers[key])}</b></a>' for key,left,label in links)
    return f'''<nav class="toc">{toc}</nav>
    <div class="key"><div>{art(6)}<b>历史原型</b><p>遗址、藏品或文献中可核对的部分。遗迹常经多次修复，不能把今日所见直接搬回 145 年。</p></div>
    <div>{art(41)}<b>古代传说与同类参照</b><p>传说按故事来读。异地或异时的材料可以比较做法，不能证明某一扇门后就有同样的物件。</p></div>
    <div>{art(45)}<b>游戏取舍</b><p>为认路、互动和叙事设计的部分。所有建筑插图都是游戏美术，页内编号可回查资料。</p></div></div>'''
def render():
    verify()
    chapters.clear()
    opening()
    catalogue()
    interiors()
    detail_patterns()
    lives()
    systems()
    appendix()
    if set(refs)!=used:raise ValueError(f'文献索引不匹配 {set(refs)^used}')
    out=[]
    for n,c in enumerate(chapters,1):
        key,title=c['id'],c['title']
        body=contents() if key=='contents' else c['content']
        if not c['bare']:
            desc=f'<div class="desc">{c["desc"]}</div>' if c['desc'] else ''
            body=f'''<header><a href="#contents">{c['series']}</a><a href="#map">ROMA　·　{ver}</a></header>
            <h2>{title}</h2>{desc}<div class="body">{body}</div>
            <footer><a href="#contents">罗马一日　/　游戏设定集</a><i>◆</i><b>{num(n)}</b></footer>'''
        out.append(f'<section class="sheet {c["mode"]}" id="{key}" data-title="{title}" data-number="{n}">{body}</section>')
    template=read('reader.html')
    # Keep a source reference with the end of its sentence in the printed column.
    markup=re.sub(r'([一-鿿]{2}。)(<span class="cite">.*?</span>)',r'<span class="together">\1\2</span>',''.join(out))
    return (template.replace('@@VERSION@@',ver).replace('@@STYLE@@',read('book.css'))
            .replace('@@BOOK@@',markup).replace('@@SCRIPT@@',read('reader.js'))
            .replace('@@MEDIA@@',json.dumps(media,ensure_ascii=False,separators=(',',':'))))
