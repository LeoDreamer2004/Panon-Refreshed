# Qt 6 shaders

The `.qsb` files are bundled so installing the widget does not require a shader
compiler. After editing the GLSL sources, rebuild using Qt 6 Shader Tools:

```sh
qsb --qt6 --qsbversion 64 -o lyric-fade.frag.qsb lyric-fade.frag
qsb --qt6 --qsbversion 64 -o circular-cover.frag.qsb circular-cover.frag
qsb --qt6 --qsbversion 64 -o radial.frag.qsb radial.frag
```

The cover and lyric effects use one texture sample per pixel. The radial
shader draws 64 rays and their glow from 16 four-component uniforms.
Software rendering uses the QML ray delegates instead.
The serialized format targets Qt 6.4 for compatibility with Plasma 6's Qt baseline.
Software rendering keeps circular covers via Canvas and disables the edge mask.
