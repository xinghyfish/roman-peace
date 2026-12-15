# 罗马一日 · ROMA

一款可以慢慢逛的中文 2D 游戏。公元 145 年，你站在弗拉维圆形剧场前，脚下是圣道。向西穿过提图斯凯旋门，会走到罗马广场。若想先去看水，往北找图拉真浴场的蓝窗。

![斗兽场谷地](docs/开场.png)

## 开始漫游

在 Mac 上打开与项目并排的「罗马一日.app」即可游玩。开发时用 Godot 4.8 导入本目录的 project.godot，按 F5 运行。项目使用 GDScript 和兼容渲染器，运行时无需联网。

| 操作 | 键盘 | 鼠标 |
| --- | --- | --- |
| 步行 | WASD 或方向键 | 点地面 |
| 跑步 | 按住 Shift 移动 | 点选目的地后自动快步前往 |
| 交谈、进门、查看建筑 | 走近后按 E、空格或回车 | 点人物、门口或建筑 |
| 收起谈话 | E、空格、回车或 Esc | 点击画面 |
| 城图 | M 或 Tab，方向键选择，回车出发 | 点右上角城图，再点地标 |
| 中断自动行走 | 任意移动键或 Esc | 右键 |
| 返回街道 | Esc，或在下方出口按 E | 点金色箭头或右上角返回 |
| 静音 | V | 点音符 |
| 其他 | H 显示提示，F11 切换全屏 | |

金边菱形里画着门的地方可以进入。靠近带省略号气泡的市民就能交谈，第二次找同一个人会听到另一句话。城图上的绿点记录本次漫游到访的地点。关掉游戏后，下次从斗兽场重新开始。

## 去哪里逛

- **沿圣道步行**　斗兽场 → 提图斯凯旋门 → 维斯塔神庙 → 演讲台 → 尤利亚元老院。年轻的马可·奥勒留在元老院里，修辞学家弗龙托在外面。
- **沿水而行**　图拉真浴场 → 图拉真市场 → 纪功柱 → 万神殿 → 和平祭坛 → 过桥到哈德良陵墓。
- **去帕拉蒂尼山**　参观尤利亚巴西利卡，再去弗拉维皇宫面见安敦宁·庇护。大竞技场就在宫殿以南。

城图收录 34 处地点。斗兽场、万神殿、尤利亚元老院、图拉真市场、图拉真浴场、弗拉维皇宫、尤利亚巴西利卡和葡萄藤酒馆各有独立室内场景。街上有 27 位居民，室内还有 8 位。没有强制任务或战斗。

[查看完整城图](docs/城图.png) · [皇宫对话](docs/皇宫.png) · [原画与生成提示词](docs/ART.md)

## 时代与取舍

以安敦宁·庇护在位时的罗马为背景。马可在这一年与庇护同任执政官。人物相遇、举止和台词均为创作。为方便步行，游戏缩短了街区距离，调整了建筑朝向、尺度和河道，室内选取一处代表性的空间。酒馆、宁芙泉庭、部分民居和街景为虚构。建筑以完整使用时的样子绘制，不能据此判断考古原貌、柱数或精确位置。

- 斗兽场考古公园的[罗马广场概览](https://colosseo.it/en/area/the-roman-forum/)、[尤利亚元老院](https://colosseo.it/en/marvels/curia-iulia/)和[观众席资料](https://colosseo.it/en/marvels/the-cavea-of-the-colosseum-and-the-belvedere-terrace/)用于核对广场地标和剧场的通行方式。
- [维纳斯与罗马神庙](https://colosseo.it/en/marvels/temple-of-venus-and-roma/)和[福斯蒂娜神庙](https://colosseo.it/en/marvels/temple-of-antoninus-and-faustina/)用于核对当时已建成的神庙和称谓。
- 罗马市旅游局的[万神殿](https://turismoroma.it/en/places/pantheon)、[图拉真市场](https://www.turismoroma.it/en/node/208)与[图拉真纪功柱](https://www.turismoroma.it/en/node/1021)用于核对光照、街区和纪功柱细节。
- [《弗龙托书信集》年表](https://en.wikisource.org/wiki/The_Correspondence_of_Marcus_Cornelius_Fronto/Volume_1/Chronological_Table)用于核对人物关系与年代。

## 项目结构

| 位置 | 用途 |
| --- | --- |
| scenes/city.tscn | 主场景、街道、室内、镜头与界面层 |
| scripts/rome.gd | 地标坐标、拉丁名、介绍和室内编号 |
| scripts/layout.gd、ground.gd | 城市陈设、铺装、河道和桥梁 |
| scripts/people.gd、actor.gd | 人物台词、活动范围、四向步行动画 |
| scripts/game.gd | 可行走区域、寻路、切换场景、交互与音效 |
| scripts/interface.gd | 地图、入口标记、对话与环境细节 |
| docs/sources、docs/prepare.gd | 11 张原始素材图与图集拆分工具 |
| docs/soundtrack.py | 原创循环拨弦曲、鸟鸣与交互音效的合成脚本 |

在项目根目录执行以下命令可运行回归测试。测试覆盖地标路线、碰撞、交谈、进出、静音与键盘接管。去掉 --headless 后，还会把实机截图写入本地 .build 目录。

```sh
mkdir -p .build
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . -- --tour-test
```

录制演示时，tests/preview.gd 通过正常的游戏点击与交互走完路线。

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --write-movie .build/walk.avi --fixed-fps 30 --script tests/preview.gd
```

本机导出预设使用 Godot 4.8 官方发行包中的 macos.zip，缓存于 .build。若迁移到其他电脑，可在导出预设中清空自定义模板路径，改用编辑器安装的对应版本模板。中文界面优先使用本机的宋体和苹方。已在 Apple Silicon Mac 上运行。独立应用含本地临时签名，未经 Apple 公证。

引擎采用 [Godot 的 MIT 许可](https://godotengine.org/license/)。引擎与第三方许可见 docs/licenses 目录和应用包内的同名文件。
