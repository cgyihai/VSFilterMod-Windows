**English** | [简体中文](README.zh-CN.md) | [日本語](README.ja.md) | [한국어](README.ko.md)

📖 **[Effect Tag Usage Guide](USAGE.md)** | [特效标签使用文档](USAGE.zh-CN.md)

Usage
=====

    vsfm.TextSubMod(clip clip, string file[, int charset=1, float fps=-1.0, string vfr='', int accurate=0])
    vsfm.VobSub(clip clip, string file)

* clip: Clip to process. Only YUV420P8, YUV420P10, YUV420P16 and RGB24 are supported.
* accurate: 1: enable accurate render for 10/16bit (~2x slower). / 0: disable (default)


Text glow
=====

The \glow override tag draws a soft halo behind subtitle text:

```ass
{\glow20}Text
{\glow(20)}Text
{\glow(20,1.5)}Text with strength 1.5
{\glow0}Glow disabled
```

The radius is measured in output pixels, like \blur, and the strength defaults
to 1. The glow normally uses the primary text colour; body and outline shapes
contribute, but the shadow does not. Text alpha, fading,
rectangular/vector/moving clipping and \t animation are respected. The radius
is limited to 4096 output pixels and the strength multiplier to 64. The glow
uses a bloom-style multi-scale algorithm: the emitter shape is blurred at three
radii in a 16-bit linear-light pipeline, accumulated additively and compressed
with a Reinhard tone curve, so the halo keeps a smooth gradient instead of
saturating into a flat cloud. Strength acts as exposure, scaling the linear
emission before tone mapping. It is still an alpha-blended raster effect rather
than a true HDR additive clone of After Effects Deep Glow.

The \rgb tag shifts the red and blue channels of the text in opposite
directions (chromatic aberration / glitch). \rgb4 and \rgb(4) are
equivalent, the distance is in output pixels and may be negative, \t
animation is supported, and \rgb0 disables it.

Knowing Issues
=====
* Opentype font (such as Source Han Sans) has a much smaller size when displayed vertically (used like @Source Han Sans). (subtitle renders which origin from VSFilter use GDI to render fonts, but GDI performs badly on opentype fonts.)

Use VSFilterMod in MPC-BE
====
1. run `regsvr32.exe VSFilterMod.dll` with administrator privileges
2. Select "VSFilter/xy-VSFilter" on the select of Options/Subtitles/Subtitle renderer

### Arc text

`\arc(radius[,angle])` wraps the line baseline onto a circle of `radius`
output pixels centred on the line anchor (the `\pos` point for positioned
lines). At angle zero the centre of the line sits on top of the circle and
glyphs proceed clockwise: short text forms a rainbow arch, long text wraps
around the full circle disc-style. Positive radius puts text outside the
circle, negative inside; `\arc120` is shorthand, `\t` animation is
supported and `\arc0` disables the effect. Text is laid out per character,
so Latin ligatures/kerning are lost (CJK unaffected); `\fsp` spacing still
applies along the arc.

### `\wave(amp,freq[,phase])` — sine-wave text

Lays the line baseline onto a sine wave: each glyph is displaced
vertically by `amp*sin` of its advance position and rotated to the
wave tangent. `amp` and `freq` are output pixels (`freq` is the full
wavelength), `phase` is in degrees. `\wave0` disables the effect;
`\t` can animate all three parameters (animating `phase` makes the
wave flow). Text is split into single characters like `\arc`
(Latin ligatures are lost, CJK unaffected).

### `\contour(width[,gap[,count]])` / `\stripe(width[,gap[,angle[,count[,mode]]]])` — line effects

`\contour` rebuilds text as nested contour lines with adjustable thickness,
spacing and count (counters such as O/0 become true nested rings). `\stripe`
fills text with parallel horizontal, vertical or diagonal lines; thickness,
gap, direction and centred count are adjustable, and gaps can be transparent
or filled with the secondary colour for two-colour striped lettering.

### `\led(cols,rows[,size[,shape[,glow[,edge]]]])` — LED lamp matrix

Turns text into a traffic-light-style matrix of round or square lamp beads.
`cols`/`rows` choose the horizontal and vertical bead counts across the event,
`size` is the bead diameter in output pixels (0 = automatic), and the built-in
halo can be tinted with `\glowc` or disabled with glow 0. This is a discrete
bead reconstruction, distinct from `\crt` scanlines. `\led0` disables.


### `\pixel(size[,shape[,gap[,cols[,rows[,threshold]]]]])` — flat pixel blocks

Rebuilds text as a crisp mosaic of flat square or round blocks. `size` is the
block edge/diameter in output pixels, `shape` is 0 round / 1 square (square by
default), `gap` is the minimum clear spacing, `cols`/`rows` optionally fix the
horizontal and vertical block counts (0 = automatic), and `threshold` controls
how much ink coverage lights a block. Unlike `\led` there is no halo or hot
centre; this is the clean dot-matrix/pixel-art look. `\pixel0` disables.

### Effect package (\glowc, \glowa, \iglow, \mblur, \bevel, \clipf)

Additional override tags, all animatable with \t and disabled by a zero value:

```ass
{\glowc&HBBGGRR&}    glow colour override (default: primary colour)
{\glowa&HAA&}        glow alpha override (ASS alpha, 00 opaque)
{\iglow8}            inner glow radius 8 (light bleeding inward from edges)
{\iglowc&HFFFFFF&}   inner glow colour (default white)
{\iglowa&HAA&}       inner glow alpha
{\mblur45,10}        directional motion blur: 45 degrees, 10 output pixels
{\bevel2}            smooth bevel/emboss relief, size 2
{\clipf15}           feathered clip edges, radius 15 (rect, vector, inverse)
```

Colour tags use ASS BGR hexadecimal notation. \iglow composites after the
glyph body and never spills outside the glyph interior. \mblur shifts the
finished bitmap deterministically. \clipf softens any clip of the same line;
vector clip masks are blurred once after parsing so every drawing path
inherits the soft edge.

### `\extrude(depth[,angle[,color[,fade]]])` — 3D extrusion

Paints shadow-colour copies of each glyph at 1px steps along the
extrusion direction (default 45 degrees in screen coordinates),
forming solid side faces. Colour/alpha follow the shadow style
(`\4c`/`\4a`); works with zero shadow depth. `\extrude0` disables;
`\t` animates depth and angle.

### `\echo(count,dx,dy[,falloff])` — motion trail

Composites the fully rendered event at stepped integer offsets,
alpha scaled by `falloff` per copy (default 0.5), behind the main
copy. Every effect is captured exactly (glow, gradients, blur).
`count` caps at 32. `\echo0` disables; `\t` animates all
parameters. Event-level: the last override block wins for the line.

### `\persp(dist)` — true-perspective camera distance

Camera distance in output pixels for the `\frx`/`\fry` 3D
rotations. Small distances give dramatic foreshortening (near end
expands, far end compresses); large distances approach the
orthogonal look of legacy ASS. `\persp0` restores the legacy
projection; `\t` animates.

### Line-continuous image fills and `\imgscale(sx[,sy])`

`\1img`–`\4img` PNG fills now sample in line-level screen
coordinates rather than restarting the texture at every word's
overlay box, so a tiled image flows continuously across all words on
the line and remains stable under rectangular clipping. The legacy
image argument order `file,xoffset,yoffset[,angle]` is unchanged.

`\imgscale(sx[,sy])` divides texture sample coordinates before
wrapping: `2` magnifies the texture twofold, `0.5` shrinks it
twofold. Omitting `sy` uses `sx` for both axes; negative values use
their magnitude, zero or invalid input restores 1:1, and values are
clamped to [1/256,256]. `\imgscale0` is the compact reset form;
`\t` animation is supported.

Image storage and sampling are optimized without changing output pixels:
decoded PNG rows share one contiguous allocation, texture coordinates are
cached per overlay row/column, and exact integer or single-axis interpolation
uses equivalent fast paths.

### `\5img` / `\6img` / `\7img` — image fit modes

Image fill modes compatible with the AssRocket VSFilterMod extension,
scaling the PNG against the overlay's own bounding box instead of tiling
it 1:1. `\5img` stretches each axis independently to exactly fill the
box (distorting the aspect ratio), `\6img` scales uniformly to cover the
box and center-crops the overflow, and `\7img` scales uniformly to fit
inside the box and leaves the remaining margins transparent. The reference
frame is the per-overlay (per-word) box, so separate words or drawing runs
restart the fit; the optional `x,y` offsets still shift the image in output
pixels, out-of-range samples render transparent instead of wrapping, and
`\imgscale` does not apply to the fit modes.


### `\kk(charcount[,d1[,d2...]])` — typewriter reveal

Characters pop in one at a time, compatible with the AssRocket
VSFilterMod extension. Character i appears once the cumulative
centisecond delays d1+...+d(i+1) of the event have elapsed; empty or
missing delays default to 100cs, and characters beyond charcount all
appear together with the last controlled one. Spaces count as
characters, `\N`/`\n` do not. Timing matches the reference
renderer exactly.


### `\mesh([amount[,cx,cy[,radius]]])` — radial lens distortion

`\mesh` bends the event through a radial lens: positive `amount` magnifies
like a convex lens (bulge), negative pinches towards the centre, 0 disables
(bare tag = 50). `cx`/`cy` position the lens centre in bbox-relative UV
(default 0.5/0.5), `radius` is the lens radius in output pixels
(0 = half the smaller bbox dimension). Content outside the lens passes
through unchanged and the amount is `\t`-animatable — animate it for
liquid zoom-in/out transitions.

### `\flip([dur[,stagger[,dir]]])` — per-character rotate-in

Characters flip in from edge-on to front one at a time (the classic MV title
entrance). `dur` per-character rotation time in centiseconds (default 30),
`stagger` inter-character delay (cs, default 15), `dir` entry edge:
0 left / 1 right (vertical axis), 2 up / 3 down (horizontal axis).

### `\cfade([dur[,stagger[,mode[,dir]]]])` — per-character fade

Characters fade in (mode 0, default) or out (mode 1) one at a time, sweeping
left-to-right (dir 0) or right-to-left (dir 1). `dur`/`stagger` in centiseconds.

### `\particles(amount[,shape[,size[,angle[,spread[,stagger[,sizeend[,fade[,seed]]]]]]]]])` — particle system

Text scatters or gathers as square/circle/star/triangle particles (shape 0-3).
`amount` is the travel distance in px (bare = 60, 0 = formed); `angle`/`spread`
the direction fan in degrees, `stagger` the vanish-time spread, `size`/`sizeend`
the spawn and far sizes, `fade` the vanish window (0 = never), `seed` the noise.
Gather and scatter are one engine — animating amount down to zero gathers in.
See the [usage guide](USAGE.md).

### `\tear([amount[,seed[,count]]])` / `\dissolve([amount[,seed[,size]]])` / `\assemble([amount[,seed[,size]]])` — tear/dissolve/assemble

`\tear` splits the event along `count` jagged vertical noise
seams (1-8, default 1) into count+1 pieces that separate by `amount` output pixels (bare tag = 20,
`\tear(0)` closes the tear). `\dissolve` drops blocks in noise order as
`amount` percent of them vanish (bare tag = 50, 0 = intact, `size` block
edge default 4 px). `\assemble` shatters the event into a grid of shards
scattered outward by noise up to `amount` output pixels (bare tag = 60,
0 = fully assembled, `size` shard edge default 16). All amounts are
`\t`-animatable — animate down to zero for assemble-in / tear-close
transitions, up for tear-apart / dissolve-out.

### `\ripple([amp[,freq[,speed]]])` / `\fur([amount[,speed]])` — displacement effects

`\ripple` applies a horizontal water shear: rows displace sideways by
`amp*sin(2*pi*(y/freq + phase))`, resampled through a bit-exact bilinear
displacement engine. `amp`/`freq` are output pixels, `speed` waves per
second (bare tag = 4/32/1, `\ripple(0)` disables).
`\fur` fuzzes edges with two-axis noise displacement; edge anchoring keeps
the opaque interior intact while edges fuzz outward into hairs. `amount` is
the maximum displacement in output pixels (bare tag = 2, `\fur(0)`
disables), `speed` the noise quantisation steps per second (default 8,
0 = static). Both composite everything drawn into the event canvas,
including borders and shadows.


### `\cyl(radius[,angle[,speed]])` — cylinder text

Wraps the line baseline onto a vertical-axis cylinder of `radius` output
pixels. Each glyph rides the cylinder surface by its advance position and
rotates about its own vertical axis, so orientation and perspective
foreshortening match the curved surface. `angle` is the initial roll in
degrees, `speed` rolls continuously in degrees per second (0 = static) —
constant-speed rolling needs no per-frame event splitting, and manual
tracking only needs one angle value per frame. Combine with `\persp` for
camera depth. `\cyl(0)` disables; all parameters are `\t`-animatable.


### `\path(drawing)` — curved baseline text

Lays the line baseline along an arbitrary ASS vector drawing path. Supported
drawing commands are `m` (move), `l` (line) and `b` (cubic bezier, flattened
with fixed subdivisions); coordinates are output pixels (same discipline as
`\pin`). Glyph midpoints ride the path by arc length and rotate with the
local tangent; the horizontal alignment (1/4/7 left, 2/5/8 center, 3/6/9
right) distributes the line along the path. Example:
`{\path(m 30 150 b 160 40 320 150 480 40)}`. Empty argument disables.
Combines naturally with `\kk` for write-on effects along the curve.


### `\glitch([intensity[,speed]])` — signal interference

Horizontal slice displacement and line dropout driven by time-quantised
noise: rows grouped in 2-pixel bands jump sideways or drop out, and the
noise seed advances `speed` steps per second (default 12; 0 = static) for
jumpy interference. `intensity` in percent (bare `\glitch` = 30,
`\glitch(0)` disables). Combine with `\rgb` for channel separation.


### `\grain([amount])` / `\erode([amount[,seed]])` — noise textures

`\grain` modulates brightness with deterministic per-pixel hash noise,
multiplicatively on all channels (hue-preserving); `amount` is the depth in
percent (bare `\grain` = 30, `\grain(0)` disables).
`\erode` punches worm-eaten holes into the text alpha with
low-frequency value noise; `amount` is the threshold percent, `seed` the
field variation (bare `\erode` = 30/0, `\erode(0)` disables).
Both use bit-exact integer noise, so output is identical across platforms.


### `\reflect([strength[,gap[,fade]]])` — reflection

Vertically mirrored copy of the event composited below its bounding box.
`strength` is the opacity percent at the mirror line (default 40;
`\reflect(0)` disables), `gap` the pixel distance below the event
(default 2), `fade` the length in pixels over which the reflection fades
out (default 0 = auto, the event height). Animatable with `\t`.


### `\crt([mask[,scanline]])` — CRT screen emulation

Vertical aperture-grille triplet: column x%%3 keeps its matching channel
(blue/green/red in turn) at full strength while the other two are
attenuated by `mask` percent; every third row is darkened by `scanline`
percent. The phase is continuous across the per-word overlays of a line.
Bare `\crt` uses mask 60 / scanline 40; `\crt(0)` disables.


### `\hue(deg)` / `\posterize(levels)` — colour distortion

`\hue` rotates the hue of body, outline and shadow colours by the
given degrees around the luminance axis (the ffmpeg/CSS hue-rotate
matrix) as a bit-exact fixed-point transform; `\hue(0)` disables.
`\posterize` quantises each channel to the given number of levels
(2-255) for retro/cel-shaded looks; 0 or 1 disables.


### `\shadblur(radius)` / `\bordblur(radius)` — per-layer blur

Gaussian blur applied to one layer only: the shadow / outline pass
re-rasterizes the overlay with the layer radius added to the base
`\blur`. Crisp body with diffused shadow, or soft border over sharp
fill. Compact form `\shadblur4`, `\t` animation, zero disables.

### `\mgrad(c1,c2[,c3,...])` — multi-stop gradient

Two to eight colour stops in ASS hex order, evenly spaced along the
active gradient direction: the `\vgrad` angle or `\rgrad` radius
when set, horizontal otherwise. Piecewise-linear interpolation,
body channel. `\mgrad0` disables.

### `\pin(x1,y1,x2,y2,x3,y3,x4,y4)` — corner-pin perspective

Projective (homography) warp that fits the line onto any four-point
quad: the corners of the line layout box, clockwise from top-left,
map onto the four given output-pixel corner points. Text can be
pinned onto tilted signboards, screens or book covers with true
perspective foreshortening. The warp applies on top of all other
transforms (rotation, arc, wave compose underneath). `\pin0`
disables; `\t` animates all eight coordinates. Unlike legacy
`\distort` (three-point bilinear, box-relative), `\pin` is true
perspective in absolute output pixels.

### Gradients (\1vc, \vgrad, \rgrad)

The classic \1vc/\2vc/\3vc/\4vc tags interpolate four corner colours
bilinearly across each word. Two modifiers reshape that interpolation; both
use the first two vc colours as start and end, support \t animation and are
mutually exclusive — the later tag wins:

```ass
{\1vc(&H0000FF&,&HFF0000&,&H0000FF&,&HFF0000&)\vgrad45}linear gradient along 45 degrees
{\1vc(&H0000FF&,&HFF0000&,&H0000FF&,&HFF0000&)\rgrad1}radial gradient, centred
{\rgrad(1.5,0.5,0.2)}scaled 1.5x, centre at 50% width / 20% height
{\rgrad0}back to the bilinear corner mix
```

\vgrad(angle) projects the glyph box onto a direction in degrees (0 runs left
to right, 90 top to bottom). \rgrad(scale[,cx,cy]) radiates from a centre
point: the first vc colour sits at the centre and blends into the second at
the cap radius, which is the scaled distance from the centre to the farthest
box corner; cx/cy are the centre as a UV fraction of the box in screen
orientation and default to the box centre.

### Track mattes (\matte, \imatte)

A track matte uses one event's silhouette to mask events on a layer above it,
After Effects style. The matte event itself is hidden; events on the target
layer render fully - body, outline, shadow, glow and every post-effect - but
only where the matte is opaque:

```ass
Dialogue: 0,...,{\pos(320,180)}TEXT        visible base layer
Dialogue: 1,...,{\pos(320,180)\matte}TEXT  hidden matte copy, masks layer 2
Dialogue: 2,...,{\pos(320,180)\1vc(...)\rgrad1}WWWWW  gradient shows inside TEXT only
```

- `\matte` / `\matte1` / `\matte(1)` masks events on layer+1; `\matte2`
  reaches layer+2 for sparse layer numbering; `\matte0` disables.
- `\imatte` inverts: the effect shows everywhere except inside the matte.
- Several matte events on one layer union into a single mask.
- The mask is the matte's rendered silhouette (shadow, outline and body
  included); a blur or glow on the matte softens the mask edge accordingly.
- Everything animates per frame as usual, so moving or \t-transformed mattes
  and effects stay in sync.

Editor integration (tag metadata)
=====

Builds write `vsfiltermod-tags.json` next to `VSFilterMod.dll`: a UTF-8 JSON
document (`version`/`renderer`/`tags`, each tag carrying `name`, `signature`
and a one-line `help`) describing this build's extension tags. Subtitle
editors can merge it into autocompletion with plain file IO, or look up the
identical document through the `csri_typesub_tags_json()` plugin export.
Either channel only has to be implemented once - adding or updating tags
never requires a synchronous editor release.
