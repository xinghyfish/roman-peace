# 市民与市政设施

使用内置 ImageGen 生成九张透明图集。参考图为本项目原有的 16 张 NPC 立绘。原始图集位于 docs/life，使用 Godot 运行 docs/prepare_life.gd 拆帧。按每种人物的最大高度统一比例，脚底对齐，朝西时镜像东向帧。

## 步行图集 0–7 的共同提示词

Use case: production RPG sprite animation. Use the two attached reference sprites to make a single transparent CHARACTER WALK CYCLE ATLAS, portrait 2:3 aspect ratio, strict 4 COLUMNS by 6 ROWS, exactly 24 separate pixel art figures. Match each of the attached fictional 16-bit chibi Roman game sprites as closely as possible. Keep identical hair, clothing and accessories, facial features, large expressive eyes, head size, silhouette, shoes, warm dark plum outlines and rich palette. Precisely arranged as six horizontal lines of four equal sized figures each. Each figure centered in its equal sized slot, identical scale and feet aligned on the same baseline per row. Clean crisp square pixels, slightly elevated JRPG view. Draw no ground, no shadows, no grid, no environment or labels. Generous empty transparent gaps, NO cropping.
Top THREE ROWS are only CHARACTER A, the FIRST reference. Bottom THREE ROWS are only CHARACTER B, the SECOND reference.
ROW 1: A, all facing SOUTH toward viewer. Four foot poses of a walk cycle.
ROW 2: A, all facing EAST, strict right facing profile, walking to the right.
ROW 3: A, all facing NORTH, BACK VIEW walking away, NO faces.
ROW 4: B, all facing SOUTH toward viewer. Four foot poses of a walk cycle.
ROW 5: B, all facing EAST, strict right facing profile, walking to the right.
ROW 6: B, all facing NORTH, BACK VIEW walking away, NO faces.
In each row show a REAL alternating gait, across columns 1. neutral feet close, 2. left foot forward and right arm forward, 3. feet passing, 4. right foot forward and left arm forward. Cloth follows the motion, costume unchanged. Do not repeat a single pose. Only these two characters:

- 0.png　A: older bearded nobleman in purple toga and gold laurel. B: curly brown hair and beard, white toga with violet sash, holding a scroll.
- 1.png　A: lady in golden dress with dark braided updo and gold headband. B: scholarly old man in ivory with teal sash and papyrus.
- 2.png　A: Roman guard in red cloak, golden helmet with red plume and brown sandals, hands empty. B: brown bearded baker with white cap and apron holding a loaf.
- 3.png　A: fruit vendor in red headwrap and green dress with a basket of grapes. B: dark complexioned black haired trader, gold tunic with royal blue sash.
- 4.png　A: auburn haired boy in olive tunic and belt. B: dark braided girl in pink dress, gold belt.
- 5.png　A: woman in long white veil and white dress with fine gold trim. B: bearded sailor with navy blue short tunic and coiled rope.
- 6.png　A: bearded farm worker in wide straw hat and ochre tunic. B: copper haired scribe, green cloak with gold clasp, white tunic, brown book.
- 7.png　A: gray-haired lady with burgundy dress holding terracotta jug. B: girl with dark hair wearing blue dress and holding red and white flowers.

## 8.png

Use case: production transparent 2D GAME ASSET ATLAS. Landscape aspect ratio 4:3, strict grid of FOUR COLUMNS, THREE ROWS. Draw twelve separate isolated detailed 16-bit pixel art props for a sunny ancient Rome handheld farming JRPG. Soft golden ivory stone, teal water, terracotta and emerald highlights, crisp warm plum pixel outlines, strong discrete pixel clusters. Slightly overhead orthographic front elevation game view with roof visible like a top-down JRPG. Each sprite centered within ONE equal-sized slot. Clean generous transparent gap around every item. NO background, no drop shadows, no floating fragments, NO people, NO layout lines or words.
Exactly these objects in reading order:
ROW ONE four consecutive walking frames of the same SMALL WORK HORSE, chestnut brown with dark mane, white blaze on nose, cream socks on two hooves, simple brown pulling harness. Facing RIGHT in strict side profile, full body, no cart or rider, strong leg motion. Frame one feet together, frame two front left leg extended and other tucked, frame three passing, frame four front right leg extended. Same size.
ROW TWO four independent items: 1 empty Roman wooden farm cart in side view with pole extending toward the right, big visible wooden spoked wheel on left side, no animal. 2 full wicker harvest basket loaded with grapes and green lettuce. 3 a square patch of three neat rows of ripe green lettuce growing in rich garden soil seen from above. 4 a square patch of three neat rows of tiny green sprouts in tilled earth.
ROW THREE infrastructure: 1 large uninterrupted brick Roman water distribution tower, squat rectangular Roman masonry roofless tank full of turquoise water visible on top, three narrow bronze pipe outlets at bottom, no stairs. 2 low wide isolated Roman public stone water trough with tiny lion head pouring WATER into turquoise basin. 3 Low stone semicircular arched sewer outlet with dark iron grate in the end of thick stone embankment, only the masonry exterior. 4 stand-alone small wooden roadside merchant's stall overflowing with pottery amphoras and glazed colorful bowls with terracotta tile roof.
