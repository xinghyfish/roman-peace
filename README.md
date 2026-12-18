# 罗马一日 · ROMA

一款可以慢慢逛的中文 2D 游戏。公元 145 年，你站在弗拉维圆形剧场前，脚下是圣道。向西穿过提图斯凯旋门，会走到罗马广场。若想先去看水，往北找图拉真浴场的蓝窗。

[快速开始](#快速开始)　·　[桌面部署](#桌面部署)　·　[游戏设定集 · PDF](docs/atlas/output/pdf/罗马一日·设定集.pdf)　·　[离线阅读与原声试听](docs/atlas/output/罗马一日·设定集.html)　·　[设定集维护说明](docs/atlas/README.md)

设定集随游戏更新。点城图编号可查建筑的历史原型与美术取舍，也能翻到室内全景、人物名册、图案考据和城市运转笔记。网页版请先下载再打开，插图、检索和六段游戏音源均可离线使用。

![斗兽场谷地](docs/开场.png)

## 快速开始

[Windows](#windows) · [macOS](#macos) · [Linux](#linux) · [操作说明](#开始漫游) · [常见问题](#常见问题)

仓库包含 Godot 工程、图像、音频和设定集。**只想玩游戏，导入工程后按 F5 即可**。独立应用需要按下文自行导出。游戏采用 GDScript 和 Compatibility 渲染器，使用键盘与鼠标，运行时无需联网。

1. 下载对应系统的 [Godot 4.8 stable 标准版](https://godotengine.org/download/archive/4.8-stable/)。运行游戏无需安装 .NET、Python 或 Node.js。
2. 在 GitHub 选择 **Code → Download ZIP** 并完整解压。也可用 Git 获取项目。

   ```sh
   git clone https://github.com/xinghyfish/roman-peace.git
   cd roman-peace
   ```

3. 打开 Godot 项目管理器，选择「导入」，选中仓库根目录的 [project.godot](project.godot)。等首次资源导入完成后，按 **F5** 运行主场景。
4. 看到斗兽场前的圣道后，用 **WASD** 移动，靠近居民按 **E**，用 **1–3** 选择发言。按 **T** 可以调整时间和天气。退出游戏会重置本次漫游。

## 桌面部署

下列命令都从包含 `project.godot` 的目录执行。每个平台的第一段命令从源码启动游戏，关闭游戏后可继续在同一终端打包。请按实际安装位置修改 Godot 路径。

**仅在导出独立应用时**，先在 Godot 的「编辑器 → 管理导出模板」中安装与编辑器版本匹配的官方模板。仓库已提供 [三个导出预设](export_presets.cfg)。也可从「项目 → 导出」选对应预设，点「导出项目」，取消勾选调试导出。macOS 需先完成下方的模板准备。

| 系统 | 导出预设 | 默认架构 | 要一起保留的文件 |
| --- | --- | --- | --- |
| Windows | `Windows Desktop` | x86-64 | `roman-peace.exe`、`roman-peace.pck` 和同目录依赖 |
| macOS | `macOS` | Apple Silicon 与 Intel 通用 | 完整的 `罗马一日.app` |
| Linux | `Linux` | x86-64 | `roman-peace.x86_64`、`roman-peace.pck` 和同目录依赖 |

### Windows

解压标准版编辑器到一个固定目录。以下示例在 PowerShell 中使用随编辑器提供的 `_console.exe`，方便查看导入进度和报错。

```powershell
$Godot = 'C:\Tools\Godot\Godot_v4.8-stable_win64_console.exe'
& $Godot --headless --path . --import
& $Godot --path .
```

导出到 `.build\windows`，然后双击 `roman-peace.exe` 或运行下面的最后一行。

```powershell
New-Item -ItemType Directory -Force -Path '.build\windows' | Out-Null
& $Godot --headless --path . --export-release 'Windows Desktop' '.build\windows\roman-peace.exe'
Copy-Item -Path '.\docs\licenses\*.txt' -Destination '.\.build\windows'
& '.\.build\windows\roman-peace.exe'
```

### macOS

将标准版 `Godot.app` 放入「应用程序」，在终端运行以下命令。

```sh
GODOT="/Applications/Godot.app/Contents/MacOS/Godot"
"$GODOT" --headless --path . --import
"$GODOT" --path .
```

现有 macOS 预设从 `.build/macos.zip` 读取发布模板。以下示例将官方 4.8 stable 模板复制到该位置，保留原压缩包，无需解压。若已经有对应版本的本地缓存，可跳过第一条 `cp` 命令。使用其他版本或自定义模板目录时，也可在导出预设里开启高级选项，清空「自定义模板 → 发布」以使用已安装的默认模板。

```sh
mkdir -p .build/macos
cp "$HOME/Library/Application Support/Godot/export_templates/4.8.stable/macos.zip" .build/macos.zip
"$GODOT" --headless --path . --export-release "macOS" ".build/macos/罗马一日.app"
cp docs/licenses/*.txt .build/macos/
open ".build/macos/罗马一日.app"
```

命令显式指定了输出目录。预设使用本地临时签名，适合本机测试。面向其他 Mac 分发时请参考 [Godot 的 macOS 签名和公证说明](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html)。

### Linux

解压官方 Linux 编辑器，给可执行文件添加运行权限。下面假设 x86-64 版已放到 `$HOME/Tools/Godot`。如果系统已提供同版本的 `godot` 命令，也可以设置 `GODOT=godot` 并跳过第一条 `chmod`。

```sh
GODOT="$HOME/Tools/Godot/Godot_v4.8-stable_linux.x86_64"
chmod +x "$GODOT"
"$GODOT" --headless --path . --import
"$GODOT" --path .
```

导出到 `.build/linux`。若从压缩包或其他文件系统复制后丢失执行权限，重新执行 `chmod`。

```sh
mkdir -p .build/linux
"$GODOT" --headless --path . --export-release "Linux" .build/linux/roman-peace.x86_64
cp docs/licenses/*.txt .build/linux/
chmod +x .build/linux/roman-peace.x86_64
./.build/linux/roman-peace.x86_64
```

**分发和验证**　请把对应平台的整个输出目录连同许可文件一起打包。目标电脑无需安装 Godot。1.5 已在 macOS 上从干净的源码副本导出以上三个平台的应用，并在 Apple Silicon Mac 上启动验证。Windows 和 Linux 已核对导出产物与资源包，尚未在对应系统实机运行。

### 常见问题

- **找不到工程或纹理缺失**　确认当前目录有 `project.godot`、`art` 和 `audio`。先执行所在平台的 `--import` 命令，等它结束后再运行或导出。Linux 下注意文件名大小写。
- **导出提示模板缺失**　确认模板与正在调用的 Godot 版本一致。macOS 还要检查 `.build/macos.zip`。若提示找不到预设，请直接使用表格中的名称，保留 `Windows Desktop` 中间的空格。
- **独立版提示找不到资源包**　将生成的 `.pck` 与可执行文件放回同一目录并保留原文件名。macOS 上直接打开完整的应用包。
- **中文显示为方框**　游戏使用系统字体。Windows 可安装简体中文字体，macOS 默认使用苹方和宋体，Linux 可安装 Noto Sans CJK SC 和 Noto Serif CJK SC。装好后重启游戏。
- **窗口无法打开**　游戏需要图形桌面和支持兼容渲染器的显卡驱动。请核对 [Godot 的系统要求](https://docs.godotengine.org/en/stable/about/system_requirements.html)。`--headless` 用于导入、打包和自动测试，游玩时请去掉该参数。

更多参数见 [Godot 命令行说明](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html) 和 [项目导出文档](https://docs.godotengine.org/en/stable/tutorials/export/exporting_projects.html)。

## 1.5　雪中人语

开场先在斗兽场前等一会儿。晴天时，卫兵卢基乌斯会叫住跑腿的提图斯。等气泡移到孩子头上，点一下就能走过去和他说话。你可以问他哪位水手是他爹，也可以打赌他妹妹跑得更快。

![提图斯和主角的对话选项](docs/atlas/plates/choices.webp)

69 位居民各有两种专属回应。选项旁的小点表示这次漫游里已经说过这句话。遇到青色空心菱形，你还可以替人捎口信。答应提图斯后，去找卢基乌斯，再把卫兵的回答带给孩子。城图标出收信人常去的区域，走近时对方的名字也会变为青色。口信一共有六条，可以同时接下，也可以随时离开。重新启动游戏会重置本次漫游。

![圣道上的雪和脚印](docs/atlas/plates/winter_walk.webp)

按 **T** 选「雪天」，把流速调到 **12×** 并关闭面板。左上角能看到积雪深度。先看屋顶和路沿怎样变白，再沿圣道走一段，回头看脚印。雪大时，孩子和摊贩会去檐下避雪。按 **F** 回双燕宅，走到集雨池旁，能看见雪片从天井落下。等天转暖，檐下会有融水。

## 1.4　街巷与陈设

从罗马广场的双子神庙出发，看看山墙上的两匹金马。往东南走到维斯塔女祭司之家，透过门廊可以看见庭院里的花木、长池和后廊。再按 **F** 回家，留意双燕宅上方那只蓝燕。街上只有你家的门楣有这个图案，进门后还能在中庭的镶嵌画上找到它的同伴。

下图左列是 1.3，右列是 1.4。三组画面依次为女祭司之家、卡斯托尔与波吕克斯神庙、双燕宅。

![三处建筑的同位置实机画面对照](docs/立面对照.jpg)

这次重绘了 28 张立面。屋顶、雕饰和门框保持原画比例，少数入口需要增高时，只在平直的砌缝或木板处补齐。街道与宅地之间移除了 19 棵挤占通道的树。原先树干所在的位置，现在都可以从斗兽场前步行抵达。

九处室内按用途重新布置。酒馆从热食柜台到入口留出一条通道，围桌的长凳留给结伴的客人，东侧小厅适合独坐。去市场可以在每个摊位旁找到对应的货篮。元老院的座席分列两侧，双燕宅的账桌、凳子与卷宗架都集中在西厢。

## 1.3　天光与归家

按 **T** 或点左上角的时钟。把时间拖到傍晚，选 **24×** 并收起面板，看看圣道的影子如何伸长。果贩结束一天的买卖，卢基乌斯提着灯走上夜巡路线。再切到阵雨，雨点会在石板上溅开，河口的排水也会增加。

![时辰与天气面板](docs/时辰与天气.png)

按 **F** 沿街走到你在城里的家「双燕宅」，抵达后按 **E** 进门。你是负责核对市集货单的地方税务官。西边账房的蜡板记录今天从菜圃运到集市的菜筐。先核账，再去钱箱压印封存，之后就能在卷宗格里查到。封印前有新货送达，需要再核一次。中庭接雨的水池旁有家神龛、肖像和两张卧榻。东厢有家书、衣橱和一张能睡到次日早上七点的床。摸摸家猫「琥珀」，它会跟着你穿过中庭。

![夜里的双燕宅中庭](docs/双燕宅.png)

日期从公元 145 年 4 月 21 日早上 09:10 开始。默认现实一秒相当于游戏一分钟，全天约 24 分钟。打开时辰面板时会暂停计时，角色仍会行走。日期、时间和天气都能分别调整，手动选择的天气一直保持到改回「自动」。回看同一天会得到同一份自动天气预报。调时改变光线和作息，已经发生的交易、互动和存货不会倒转。关掉游戏后，本次漫游、账目与天气设置一同重置。

建筑调整以街面门洞的净高为准。程序为 62 个有门或拱券的立面实例检查了 68 组尺寸，同一层连续开间用最矮一处作基准。最低净高 70 个世界单位，玩家和居民计入步行起伏后的最高值不到 60。屋顶、台阶与道路碰撞范围分开处理。小块宅地改用独门住宅，圆形剧场和大竞技场重新绘制。河岸散植香草，宅前放陶罐、花木和路灯，保留通往街道的石板小径。

## 1.2　酒馆与兽栏

从开场往右上走，进弗拉维圆形剧场。沿中间的通道向北，在围栏外观察狮子和豹。坐在长凳上等一会儿，饲养人会从身边经过。

![剧场的观兽通道](docs/观兽通道.png)

回到街上，按 **M**，在城图上点选葡萄藤酒馆，抵达后按 **E**。从地上的鱼纹马赛克往东走，给水碗添水，等橘猫「蜂蜜」过来。摸摸它，它会跟你走一段。再摸一次可以让它停下来。街上和其他室内也有猫狗，它们只在各自熟悉的区域活动。

点画面上方的「炉灶间」，往北走到麦袋旁的石磨。用城里运来的谷物磨面粉，放进烤炉，三秒后回来取面包。也可以用店里的面团，等七秒再取。带着面包回餐厅点一张餐桌，就能蘸汤吃。面粉、面包和火盆的状态会保留到这次游玩结束。

![酒馆全景，西侧炉灶、中央餐厅和东侧小厅](docs/酒馆.png)

八座公共建筑都有中央大厅和两侧空间，镜头会随人左右、上下移动。这八处共有 139 处互动点，其中 33 个座位可以入座。街上另有十张石凳，分布在浴场门前、泉庭、台伯河畔和集市等地。试试去浴场洗手、拿浴巾，或拿上面包和无花果，到市场用铜秤称一称。

## 1.1　水渠街市

从斗兽场出发，按 **G** 步行到克劳狄分水池。走到池边，按 **E** 在均衡、街泉优先、浴场优先和菜圃优先之间切换。按 **R** 可以看见地下水路，青色表示供水，金色表示排水。分水池会储水，改变配水后，水柱、浴场补水、菜苗生长和河口出流会陆续变化。

沿拱廊向东南走，就能看到马罗的三块菜畦。马罗收菜、装筐、汲水和补种。莱昂装车往西，在维比娅的摊前卸货，回程去水槽饮马。靠近园圃或车马集市按 **E** 可以核对收成和库存。靠近居民能看见他们正在做的事。按下任意移动键就能接管自动步行。

![分水池、园圃与车马集市](docs/水渠街市.png)

## 开始漫游

首次运行请看[快速开始](#快速开始)。想给其他电脑打包，请看[桌面部署](#桌面部署)。

| 操作 | 键盘 | 鼠标 |
| --- | --- | --- |
| 步行 | WASD 或方向键 | 点地面 |
| 跑步 | 按住 Shift 移动 | 点选目的地后自动快步前往 |
| 交谈、进门、查看建筑 | 走近后按 E、空格或回车 | 点人物、门口或建筑 |
| 显示互动点 | Q，金色菱形标座位，青色标其他物件 | 在室内点右上角「互动点」 |
| 坐下、操作物件、招呼动物 | 走近按 E | 点击目标，会自动走近 |
| 起身 | 移动、E 或 Esc | 点地面或右键 |
| 在室内换区 | 直接走过去 | 点击顶部的区域名 |
| 选择发言 | 数字键 1–3，也可用 ↑ ↓ 或 W / S 选择后按回车 | 点击选项，点街上的气泡可走近说话人 |
| 告辞 | E、空格或 Esc | 点「告辞」或按右键 |
| 收起物件说明 | E、空格、回车或 Esc | 点击画面 |
| 供排水路线 | R，街道与城图都能切换 | 点右上角水道 |
| 前往分水池 | G，抵达后按 E 调节 | 打开水道后点前往分水池 |
| 时辰与天气 | T 显示或关闭 | 点左上角时钟，拖动时间线 |
| 调整时间 | [ / ] 前后移一小时，面板内左右键微调 15 分钟 | 在面板内点日期或时间按钮 |
| 日期 | 面板内上下键切换日期 | 上个月、前一天、后一天、下个月 |
| 暂停计时和变速 | P 暂停或恢复，− / + 切换速度 | 暂停、1×、4×、12×、24× |
| 天气 | Y 轮换天气，包括自动 | 点天气图标 |
| 回家 | F，抵达后按 E | 城图点「我的家」，或直接点住宅 |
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

城图收录 39 处地点。斗兽场、万神殿、尤利亚元老院、图拉真市场、图拉真浴场、弗拉维皇宫、尤利亚巴西利卡、葡萄藤酒馆与双燕宅各有独立室内场景。双燕宅有 28 处互动点，九处室内合计 167 处，其中 37 处可以坐下。街上有 28 位居民，室内有 8 位主人和 33 位访客。全城有 10 只猫狗和 2 只猛兽。没有强制任务或战斗。

[查看完整城图](docs/城图.png) · [皇宫对话](docs/皇宫.png) · [原画与生成提示词](docs/ART.md) · [居民步行与市政设施图集](docs/LIFE_ART.md) · [家具、坐姿与动物图集](docs/ROOM_ART.md) · [双燕宅与街景素材](docs/DAY_ART.md) · [立面原画与门洞配准](docs/FACADES.md)

## 时代与取舍

以安敦宁·庇护在位时的罗马为背景。马可在这一年与庇护同任执政官。人物相遇、举止和台词均为创作。为方便步行，游戏缩短了街区距离，调整了建筑朝向、尺度和河道，室内布局和动物展示方式也作了简化。酒馆、宁芙泉庭、部分民居和街景为虚构。建筑以完整使用时的样子绘制，不能据此判断考古原貌、柱数或精确位置。

- 斗兽场考古公园的[罗马广场概览](https://colosseo.it/en/area/the-roman-forum/)、[尤利亚元老院](https://colosseo.it/en/marvels/curia-iulia/)和[观众席资料](https://colosseo.it/en/marvels/the-cavea-of-the-colosseum-and-the-belvedere-terrace/)用于核对广场地标和剧场的通行方式。
- [维纳斯与罗马神庙](https://colosseo.it/en/marvels/temple-of-venus-and-roma/)和[福斯蒂娜神庙](https://colosseo.it/en/marvels/temple-of-antoninus-and-faustina/)用于核对当时已建成的神庙和称谓。
- 罗马市旅游局的[万神殿](https://turismoroma.it/en/places/pantheon)、[图拉真市场](https://www.turismoroma.it/en/node/208)与[图拉真纪功柱](https://www.turismoroma.it/en/node/1021)用于核对光照、街区和纪功柱细节。
- [《弗龙托书信集》年表](https://en.wikisource.org/wiki/The_Correspondence_of_Marcus_Cornelius_Fronto/Volume_1/Chronological_Table)用于核对人物关系与年代。

### 罗马的天气与作息

八类天气包括晴朗、薄云、阴天、细雨、阵雨、雷雨、雾和雪天。逐月采用[世界气象组织世界天气信息服务的罗马气候资料](https://worldweather.wmo.int/en/city.html?cityId=201)中 1971–2000 年的平均高低温、降水量与雨日数。现代观测用来模拟罗马当地的季节差异，无法复原公元 145 年的逐日天气。

自动模式每天的降水概率为当月平均雨日数除以当月天数。雨日的降水量服从下限 1 毫米的偏态分布，以月总量除以平均雨日数为均值。一次降雨有起止时间，附近时段渐转阴云。雾、云量、雷雨概率和降雨时段是根据季节设定的游戏参数。雾更常出现在凉季清晨，盛夏的雷雨偏向午后。降雨影响排水、菜地湿度、集雨池和居民避雨，雨停后地面逐渐变干。

[欧洲航天局的卫星影像说明](https://www.esa.int/ESA_Multimedia/Images/2018/02/Snowbound_Italy)记录了罗马在 2018 年时隔六年又遇降雪。游戏在 12 月、1 月和 2 月的降水日中抽取约 0.8% 转为雪天，手动模式全年可选。持续降雪每个游戏小时积起 2.7 厘米，上限 8 厘米，之后新雪仍可盖住脚印和车辙。概率、气温修正和积雪速度都是游戏设定。

暂停计时、直接调钟、查看城图或对话都不会增加雪深。睡觉时按实际跨过的时段结算雪深。天气切换后，原有积雪会保留，温度和雨水决定融化速度。融水影响排水、菜地和住宅的集雨池。

日出日落根据罗马纬度和一年中的日期近似计算，以当地太阳时正午为基准，按儒略历规则置闰。居民的上工、午休、夜巡和归家安排为剧情设计。太阳落下后仍可进公共建筑，部分主人和访客会离开。市民回到岗位后会接着完成手上的工作。

双燕宅参考了[庞贝考古公园发掘指南第 51 页](https://pompeiisites.org/wp-content/uploads/A-Guide-to-the-Pompeii-Excavations-2.pdf#page=51)介绍的银行家凯基利乌斯·尤昆杜斯住宅，借用中庭、家神龛、账房和蜡板收据等生活线索。屋主的职务、住宅格局、核账和封存流程均为游戏创作。

### 水道与植栽

[弗龙提努斯《罗马水道》](https://penelope.uchicago.edu/Thayer/E/Roman/Texts/Frontinus/De_Aquis/Bennett/1%2A.html)与 [Digital Augustan Rome 的供水研究](https://www.digitalaugustanrome.org/records/aqueducts-water-supply-and-population-density/)提供了引水、储配、街泉和浴场用水的背景。历史上的罗马有多条水源和供水线路。为了让人能沿路观察因果，游戏将它们压缩成一座可调节的分水池和三路供水。阀位、百分比、供水范围、流速和作物生长时间均为游戏设定。

排水参考[罗马市旅游局的大排水沟介绍](https://www.turismoroma.it/en/node/1029)。广场下的干沟通往台伯河，西岸小沟另行入河。城图上的管道位置是示意。庭院和步道的对称种植、绿篱和水景布局参考[盖蒂别墅的罗马式花园](https://www.getty.edu/visit/villa/top-things-to-do/gardens/)。

## 项目结构

| 位置 | 用途 |
| --- | --- |
| scenes/city.tscn | 主场景、街道、室内、镜头与界面层 |
| scripts/rome.gd | 地标坐标、拉丁名、介绍和室内编号 |
| scripts/layout.gd、ground.gd、streets.gd | 街道中心线、陈设、桥梁、庭院植物和铺装 |
| scripts/frontage.gd、frontage.gdshader | 门洞测量、立面配准、砌缝补齐与点击检测 |
| scripts/almanac.gd、sky_panel.gd | 季节、日历、天气预报、积雪与融水、玩家控制 |
| scripts/flurry.gdshader、snowfield.gd、snow_ground.gdshader、frontage.gdshader | 批量飘雪、路网和河面遮罩、屋瓦与树冠挂雪、脚印车辙 |
| scripts/conversation.gd、voices.gd、social.gd | 玩家选项、口信进度、居民相遇与气泡 |
| scripts/daily.gd | 工时、午休、巡夜、避雨与室内访客 |
| scripts/atmosphere.gd、daylight.gdshader、weather_floor.gd | 环境光、灯火、降雨、地面积水和投影 |
| scripts/water.gd、water_fx.gd、water.gdshader、drainage.gd | 分水、取水、水面、喷泉、田沟及河口 |
| scripts/life.gd | 36 人的工作路线、供货、库存、灌溉和收成 |
| scripts/people.gd、actor.gd | 人物台词、工种动作和四向步行动画 |
| scripts/room.gd、room_layout.gd、room_floor.gd | 室内寻路、陈设尺寸、空间分区和地面铺装 |
| scripts/visitors.gd、animal.gd | 访客的活动与对话，猫狗跟随、饮水和猛兽巡视 |
| scripts/interactions.gd、ambience.gd | 座位、物件、烘焙、用水、火光与微粒 |
| scripts/game.gd | 可行走区域、寻路、切换场景、交互与音效 |
| scripts/interface.gd | 地图、入口标记、对话与环境细节 |
| docs/atlas | 游戏设定集、实景采集、文献与同步校验 |
| docs/sources、docs/prepare.gd | 11 张原始素材图与图集拆分工具 |
| docs/life、docs/prepare_life.gd | 9 张新图集和以脚底为原点的拆帧脚本 |
| docs/rooms、docs/prepare_rooms.gd | 五张图集与 80 个家具、动物和坐姿素材的拆分脚本 |
| docs/day、docs/prepare_day.gd、docs/day_sounds.py | 庭院、植栽与家具图集拆分，雨声、雷声与虫鸣合成 |
| docs/facades、docs/prepare_facades.gd | 7 张透明图集和 28 张立面的拆分脚本 |
| docs/room_sounds.py | 落座、陶罐、水声、猫狗声合成，依赖 NumPy |
| docs/street_sounds.py | 流水与马车声合成，依赖 NumPy |
| docs/soundtrack.py | 原创循环拨弦曲、鸟鸣与交互音效的合成脚本 |

## 回归测试与实机录制

以下命令以 macOS 为例，在项目根目录执行。Linux 可将 Godot 可执行文件路径替换为 `"$GODOT"`，Windows PowerShell 可改为 `& $Godot`。设定集校验另需 Python 3。测试覆盖地标路线、碰撞、交谈、进出、静音与键盘接管。去掉 --headless 后，还会把实机截图写入本地 .build 目录。

```sh
mkdir -p .build
python3 docs/atlas/build.py --check
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --import
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . -- --tour-test
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/city_life.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/interiors.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/day.gd
/Applications/Godot.app/Contents/MacOS/Godot --path . --script tests/winter.gd
```

城市测试检查 25 条街段的通行宽度、树干与路缘及周边障碍的距离、19 处原树位的可达性、每一处工作点和入口、配水及河口响应、所有居民的步行动画与活动。测试以固定步长模拟 180 秒，每步核对田里、筐中、车上、摊位和已售出的菜量。另有一次断粮和补货检查。

室内测试逐一检查家具间距、餐桌与座位的配对、走道、可达性、镜头边界、座位起身、访客对话、火盆、猫狗跟随、兽栏和洗浴，还会完成一次磨麦、烤制、取面包和用餐的过程。

日历测试逐月抽取固定种子的 400 年天气，检查平均雨日和降水量。也会验证门洞尺寸、立面比例、入口点击、昼夜巡逻、室内开闭、运货中断和恢复、集雨与新宅的核账和睡眠。用窗口运行 tests/day.gd 会额外检查时辰面板的鼠标操作。

冬季测试会逐个打开 69 位居民的对话，分别用键盘和鼠标作答，传递全部六条口信。还会检查八处公共室内的居民交谈、离场恢复、降雪季节、暂停、脚印、融水和过夜结算。窗口模式会额外检查气泡点击与文字宽度。

录制演示时，tests/preview.gd 游览剧场和浴场，tests/life_preview.gd 从街泉走到分水池与车马集市，tests/rooms_preview.gd 演示看狮子、给猫添水、落座和烤面包。tests/day_preview.gd 从斗兽场的晴天开始，调快时间，走过夜雨中的圣道，回家核账睡觉。tests/renewal_preview.gd 从双子神庙前出发，经过女祭司之家、双燕宅和葡萄藤酒馆。tests/winter_preview.gd 从一段街谈开始，替孩子来回捎话，再看圣道和家中天井的雪。

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --write-movie .build/winter.avi --fixed-fps 30 --script tests/winter_preview.gd
```

## 引擎许可

引擎采用 [Godot 的 MIT 许可](https://godotengine.org/license/)。引擎与第三方许可见 [docs/licenses](docs/licenses)。
