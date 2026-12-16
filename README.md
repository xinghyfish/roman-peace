# 罗马一日 · ROMA

一款可以慢慢逛的中文 2D 游戏。公元 145 年，你站在弗拉维圆形剧场前，脚下是圣道。向西穿过提图斯凯旋门，会走到罗马广场。若想先去看水，往北找图拉真浴场的蓝窗。

![斗兽场谷地](docs/开场.png)

## 1.2　酒馆与兽栏

从开场往右上走，进弗拉维圆形剧场。沿中间的通道向北，在围栏外观察狮子和豹。坐在长凳上等一会儿，饲养人会从身边经过。

![剧场的观兽通道](docs/观兽通道.png)

回到街上，按 **M**，在城图上点选葡萄藤酒馆，抵达后按 **E**。从地上的鱼纹马赛克往东走，给水碗添水，等橘猫「蜂蜜」过来。摸摸它，它会跟你走一段。再摸一次可以让它停下来。街上和其他室内也有猫狗，它们只在各自熟悉的区域活动。

点画面上方的「炉灶间」，沿长桌向北找石磨。用城里运来的谷物磨面粉，放进烤炉，三秒后回来取面包。也可以用店里的面团，等七秒再取。带着面包回餐厅点一张餐桌，就能蘸汤吃。面粉、面包和火盆的状态会保留到这次游玩结束。

![餐厅的长凳与西边的炉灶间](docs/酒馆.png)

八座建筑都有中央大厅和两侧空间，镜头会随人左右、上下移动。室内共有 166 处互动点，其中 50 个座位可以入座。街上另有十张石凳，分布在浴场门前、泉庭、台伯河畔和集市等地。试试去浴场洗手、拿浴巾，或拿上面包和无花果，到市场用铜秤称一称。

## 1.1　水渠街市

从斗兽场出发，按 **G** 步行到克劳狄分水池。走到池边，按 **E** 在均衡、街泉优先、浴场优先和菜圃优先之间切换。按 **R** 可以看见地下水路，青色表示供水，金色表示排水。分水池会储水，改变配水后，水柱、浴场补水、菜苗生长和河口出流会陆续变化。

沿拱廊向东南走，就能看到马罗的三块菜畦。马罗收菜、装筐、汲水和补种。莱昂装车往西，在维比娅的摊前卸货，回程去水槽饮马。靠近园圃或车马集市按 **E** 可以核对收成和库存。靠近居民能看见他们正在做的事。按下任意移动键就能接管自动步行。

![分水池、园圃与车马集市](docs/水渠街市.png)

## 开始漫游

在 Mac 上打开与项目并排的「罗马一日.app」即可游玩。开发时用 Godot 4.8 导入本目录的 project.godot，按 F5 运行。项目使用 GDScript 和兼容渲染器，运行时无需联网。

| 操作 | 键盘 | 鼠标 |
| --- | --- | --- |
| 步行 | WASD 或方向键 | 点地面 |
| 跑步 | 按住 Shift 移动 | 点选目的地后自动快步前往 |
| 交谈、进门、查看建筑 | 走近后按 E、空格或回车 | 点人物、门口或建筑 |
| 显示互动点 | Q，金色菱形标座位，青色标其他物件 | 在室内点右上角「互动点」 |
| 坐下、操作物件、招呼动物 | 走近按 E | 点击目标，会自动走近 |
| 起身 | 移动、E 或 Esc | 点地面或右键 |
| 在室内换区 | 直接走过去 | 点击顶部的区域名 |
| 收起谈话 | E、空格、回车或 Esc | 点击画面 |
| 供排水路线 | R，街道与城图都能切换 | 点右上角水道 |
| 前往分水池 | G，抵达后按 E 调节 | 打开水道后点前往分水池 |
| 城图 | M 或 Tab，方向键选择，回车出发 | 点右上角城图，再点地标 |
| 中断自动行走 | 任意移动键或 Esc | 右键 |
| 返回街道 | Esc，或在下方出口按 E | 点金色箭头或右上角返回 |
| 静音 | V | 点右上角的声音或静音 |
| 其他 | H 显示提示，F11 切换全屏 | |

金边菱形里画着门的地方可以进入。靠近带省略号气泡的市民就能交谈，多次拜访能听到不同的话。部分居民还会谈及送货、库存或水情。城图上的青色小点记录本次漫游到访的地点。关掉游戏后，下次从斗兽场重新开始。

## 去哪里逛

- **沿圣道步行**　斗兽场 → 提图斯凯旋门 → 维斯塔神庙 → 演讲台 → 尤利亚元老院。年轻的马可·奥勒留在元老院里，修辞学家弗龙托在外面。
- **沿水而行**　图拉真浴场 → 图拉真市场 → 纪功柱 → 万神殿 → 和平祭坛 → 过桥到哈德良陵墓。
- **去帕拉蒂尼山**　参观尤利亚巴西利卡，再去弗拉维皇宫面见安敦宁·庇护。大竞技场就在宫殿以南。

城图收录 38 处地点。斗兽场、万神殿、尤利亚元老院、图拉真市场、图拉真浴场、弗拉维皇宫、尤利亚巴西利卡和葡萄藤酒馆各有独立室内场景。街上有 28 位居民，室内有 8 位主人和 33 位访客。这一版新增 9 只猫狗和 2 只猛兽。没有强制任务或战斗。

[查看完整城图](docs/城图.png) · [皇宫对话](docs/皇宫.png) · [原画与生成提示词](docs/ART.md) · [居民步行与市政设施图集](docs/LIFE_ART.md) · [家具、坐姿与动物图集](docs/ROOM_ART.md)

## 时代与取舍

以安敦宁·庇护在位时的罗马为背景。马可在这一年与庇护同任执政官。人物相遇、举止和台词均为创作。为方便步行，游戏缩短了街区距离，调整了建筑朝向、尺度和河道，室内布局和动物展示方式也作了简化。酒馆、宁芙泉庭、部分民居和街景为虚构。建筑以完整使用时的样子绘制，不能据此判断考古原貌、柱数或精确位置。

- 斗兽场考古公园的[罗马广场概览](https://colosseo.it/en/area/the-roman-forum/)、[尤利亚元老院](https://colosseo.it/en/marvels/curia-iulia/)和[观众席资料](https://colosseo.it/en/marvels/the-cavea-of-the-colosseum-and-the-belvedere-terrace/)用于核对广场地标和剧场的通行方式。
- [维纳斯与罗马神庙](https://colosseo.it/en/marvels/temple-of-venus-and-roma/)和[福斯蒂娜神庙](https://colosseo.it/en/marvels/temple-of-antoninus-and-faustina/)用于核对当时已建成的神庙和称谓。
- 罗马市旅游局的[万神殿](https://turismoroma.it/en/places/pantheon)、[图拉真市场](https://www.turismoroma.it/en/node/208)与[图拉真纪功柱](https://www.turismoroma.it/en/node/1021)用于核对光照、街区和纪功柱细节。
- [《弗龙托书信集》年表](https://en.wikisource.org/wiki/The_Correspondence_of_Marcus_Cornelius_Fronto/Volume_1/Chronological_Table)用于核对人物关系与年代。

### 水道与植栽

[弗龙提努斯《罗马水道》](https://penelope.uchicago.edu/Thayer/E/Roman/Texts/Frontinus/De_Aquis/Bennett/1%2A.html)与 [Digital Augustan Rome 的供水研究](https://www.digitalaugustanrome.org/records/aqueducts-water-supply-and-population-density/)提供了引水、储配、街泉和浴场用水的背景。历史上的罗马有多条水源和供水线路。为了让人能沿路观察因果，游戏将它们压缩成一座可调节的分水池和三路供水。阀位、百分比、供水范围、流速和作物生长时间均为游戏设定。

排水参考[罗马市旅游局的大排水沟介绍](https://www.turismoroma.it/en/node/1029)。广场下的干沟通往台伯河，西岸小沟另行入河。城图上的管道位置是示意。庭院和步道的对称种植、绿篱和水景布局参考[盖蒂别墅的罗马式花园](https://www.getty.edu/visit/villa/top-things-to-do/gardens/)。

## 项目结构

| 位置 | 用途 |
| --- | --- |
| scenes/city.tscn | 主场景、街道、室内、镜头与界面层 |
| scripts/rome.gd | 地标坐标、拉丁名、介绍和室内编号 |
| scripts/layout.gd、ground.gd、streets.gd | 街道中心线、陈设、桥梁、树阵和铺装 |
| scripts/water.gd、water_fx.gd、water.gdshader、drainage.gd | 分水、取水、水面、喷泉、田沟及河口 |
| scripts/life.gd | 36 人的工作路线、供货、库存、灌溉和收成 |
| scripts/people.gd、actor.gd | 人物台词、工种动作和四向步行动画 |
| scripts/room.gd、room_layout.gd、room_floor.gd | 室内寻路、陈设尺寸、空间分区和地面铺装 |
| scripts/visitors.gd、animal.gd | 访客的活动与对话，猫狗跟随、饮水和猛兽巡视 |
| scripts/interactions.gd、ambience.gd | 座位、物件、烘焙、用水、火光与微粒 |
| scripts/game.gd | 可行走区域、寻路、切换场景、交互与音效 |
| scripts/interface.gd | 地图、入口标记、对话与环境细节 |
| docs/sources、docs/prepare.gd | 11 张原始素材图与图集拆分工具 |
| docs/life、docs/prepare_life.gd | 9 张新图集和以脚底为原点的拆帧脚本 |
| docs/rooms、docs/prepare_rooms.gd | 五张图集与 80 个家具、动物和坐姿素材的拆分脚本 |
| docs/room_sounds.py | 落座、陶罐、水声、猫狗声合成，依赖 NumPy |
| docs/street_sounds.py | 流水与马车声合成，依赖 NumPy |
| docs/soundtrack.py | 原创循环拨弦曲、鸟鸣与交互音效的合成脚本 |

在项目根目录执行以下命令可运行回归测试。测试覆盖地标路线、碰撞、交谈、进出、静音与键盘接管。去掉 --headless 后，还会把实机截图写入本地 .build 目录。

```sh
mkdir -p .build
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --import
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . -- --tour-test
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/city_life.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/interiors.gd
```

城市测试检查 25 条街段的通行宽度、每一处工作点和入口、配水及河口响应、所有居民的步行动画与活动。测试以固定步长模拟 180 秒，每步核对田里、筐中、车上、摊位和已售出的菜量。另有一次断粮和补货检查。

室内测试逐一检查可达性、镜头边界、座位起身、访客对话、火盆、猫狗跟随、兽栏和洗浴，还会完成一次磨麦、烤制、取面包和用餐的过程。

录制演示时，tests/preview.gd 游览剧场和浴场，tests/life_preview.gd 从街泉走到分水池与车马集市，tests/rooms_preview.gd 演示看狮子、给猫添水、落座和烤面包。三条路线都通过游戏内的移动和交互完成。

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --write-movie .build/rooms.avi --fixed-fps 30 --script tests/rooms_preview.gd
```

本机导出预设使用 Godot 4.8 官方发行包中的 macos.zip，缓存于 .build。若迁移到其他电脑，可在导出预设中清空自定义模板路径，改用编辑器安装的对应版本模板。中文界面优先使用本机的宋体和苹方。已在 Apple Silicon Mac 上运行。独立应用含本地临时签名，未经 Apple 公证。

引擎采用 [Godot 的 MIT 许可](https://godotengine.org/license/)。引擎与第三方许可见 docs/licenses 目录和应用包内的同名文件。
