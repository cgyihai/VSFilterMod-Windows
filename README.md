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
than a true HDR additive clone of After Effects Deep Glow; separate glow
colour/alpha tags are not implemented yet.

The \rgb tag shifts the red and blue channels of the text in opposite
directions (chromatic aberration / glitch). \rgb4 and \rgb(4) are
equivalent, the distance is in output pixels and may be negative, 	
animation is supported, and \rgb0 disables it.

Knowing Issues
=====
* Opentype font (such as Source Han Sans) has a much smaller size when displayed vertically (used like @Source Han Sans). (subtitle renders which origin from VSFilter use GDI to render fonts, but GDI performs badly on opentype fonts.)

Use VSFilterMod in MPC-BE
====
1. run `regsvr32.exe VSFilterMod.dll` with administrator privileges
2. Select "VSFilter/xy-VSFilter" on the select of Options/Subtitles/Subtitle renderer

### Effect package (\glowc, \glowa, \iglow, \mblur, \bevel, \clipf)

Additional override tags, all animatable with \t and disabled by a zero value:

```ass
{\glowc&HBBGGRR&}    glow colour override (default: primary colour)
{\glowa&HAA&}        glow alpha override (ASS alpha, 00 opaque)
{\iglow8}            inner glow radius 8 (light bleeding inward from edges)
{\iglowc&HFFFFFF&}   inner glow colour (default white)
{\iglowa&HAA&}       inner glow alpha
{\mblur45,10}        directional motion blur: 45 degrees, 10 output pixels
{evel2}            smooth bevel/emboss relief, size 2
{\clipf15}           feathered clip edges, radius 15 (rect, vector, inverse)
```

Colour tags use ASS BGR hexadecimal notation. \iglow composites after the
glyph body and never spills outside the glyph interior. \mblur shifts the
finished bitmap deterministically. \clipf softens any clip of the same line;
vector clip masks are blurred once after parsing so every drawing path
inherits the soft edge.

