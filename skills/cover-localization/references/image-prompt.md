# 图像编辑指令模板

给支持「图生图 + 局部指令编辑」的图像模型（Gemini Image Edit / Flux Kontext / GPT-Image-1 等）下指令时，prompt 必须包含下面四要素，缺一项就容易连带改掉不该动的东西。

## 要素一：全局锁定声明

放在 prompt 开头，明确除文字外的一切都不动：

```
Edit [image] by removing the target Japanese/Korean/English text and replacing it with Simplified Chinese,
while keeping every other visual element (characters, portraits, illustrations, DAW interface, background colors,
lighting, speech bubbles, ornaments, and logos) 100% unchanged.
```

中文版本：

```
把图中指定的日文/韩文/英文文字替换为简体中文，人物、立绘、DAW 工程界面、背景、配色、光照、气泡、装饰与角标一律保持原样不变。
```

## 要素二：逐行样式映射

每一处要替换的文字单独一句，写清：位置 + 原文 + 译文 + 字体 + 颜色 + 描边 + 发光 + 投影 + 倾斜。

模板：

```
- [位置] 把「<原文>」替换为「<译文>」，字体保持<字体描述>，颜色<颜色描述>，描边<描边描述>，
  外发光<发光描述>，投影<投影描述>，倾斜角度<角度>不变。
```

原图上没有的效果不要硬加：黑底白字这类本来就没有描边、没有发光、没有投影、也没有倾斜，写成「无描边、无外发光、无投影、无倾斜」或直接省略该项，否则模型会自己补一个出来。

常用样式描述词（挑与原图对应的，不要全堆）：

| 效果 | 英文描述 |
| --- | --- |
| 综艺 / V 家特效字 | `huge bold hot-pink serif text with a thick white outline and dark purple drop shadow` |
| 黑底渐变大字 | `ultra-bold heavy sans-serif block characters with a vertical gradient from red-orange to bright yellow` |
| 圆体可爱字 | `rounded playful display font in soft pastel colors with a subtle white glow` |
| 双色高亮气泡字 | `inside the white speech bubble, replace line 1 with '<译文>' where '<前半>' is bold black and '<后半>' is bold hot-pink` |
| 描边立体字 | `extruded 3D letters with a metallic sheen and a soft ambient shadow` |

## 要素三：排版方向锁定

原文如果是竖排或倾斜，必须显式指定：

```
stacked vertically with vertical quotation brackets 「」
```

```
keep the original tilted angle and text alignment exactly
```

竖排译成中文后若要改成横排，写明「改为横排居中，保持原位置与色块大小」。

## 要素四：画幅比例

```
output aspect ratio exactly 16:9 (YouTube thumbnail)
```

## 完整示例

```
Edit [image] by removing the target Japanese text and replacing it with Simplified Chinese,
while keeping every other visual element (the DAW interface, the piano keyboard illustration, background colors,
lighting, the channel badge in the bottom-right, and the playback counter style) 100% unchanged.

- The large main title in the upper-left: replace「プロデューサー本人作編曲解説」with「制作人本人作编曲讲解」,
  keep the original ultra-bold heavy sans-serif block characters with the vertical gradient from red-orange
  to bright yellow, keep the thick white outline and the dark purple 3D drop shadow, keep the same tilt angle.
- The small label below the title: replace「前編」with「前篇」, keep the same rounded bold style and white color,
  keep it inside the same dark rounded rectangle.
- The playback counter in the top-right: replace「2.2億回再生」with「2.2亿次播放」, keep the same small
  white bold font and the same semi-transparent black plate.
- Do not touch the channel badge「THE CREATE」in the bottom-right corner.

output aspect ratio exactly 16:9 (YouTube thumbnail)
```

## 常见失败与对策

| 失败现象 | 原因 | 对策 |
| --- | --- | --- |
| 人物 / DAW 界面被重画 | 全局锁定声明缺失或不够强 | 把锁定对象逐个点名写进第一句 |
| 中文字重绘后换了一套字体 | 只给了译文，没给样式描述 | 每处都补字体、颜色、描边、投影 |
| 画面比例被改成 1:1 或 4:3 | 没写画幅 | 单独一句写 `16:9` |
| 气泡位置挪动 | 没写位置 | 每处替换都带 `[位置]` 前缀 |
| 译文字号与原文字号不匹配 | 没提字数 | 在指令里补「保持与原文相同的字号与占位宽度」 |
