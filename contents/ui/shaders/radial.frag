#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float side;
    vec4 primary;
    vec4 secondary;
    vec4 tertiary;
    vec4 bands0;
    vec4 bands1;
    vec4 bands2;
    vec4 bands3;
    vec4 bands4;
    vec4 bands5;
    vec4 bands6;
    vec4 bands7;
    vec4 bands8;
    vec4 bands9;
    vec4 bands10;
    vec4 bands11;
    vec4 bands12;
    vec4 bands13;
    vec4 bands14;
    vec4 bands15;
};

// Qt Quick maps vector4d properties to vec4 uniforms.
float band(int index) {
    int group = index / 4;
    vec4 values;
    if (group < 4) values = mat4(bands0, bands1, bands2, bands3)[group];
    else if (group < 8) values = mat4(bands4, bands5, bands6, bands7)[group - 4];
    else if (group < 12) values = mat4(bands8, bands9, bands10, bands11)[group - 8];
    else values = mat4(bands12, bands13, bands14, bands15)[group - 12];
    return values[index - group * 4];
}

float capsule(vec2 p, float radius, float halfLength, float aa) {
    p.y = max(abs(p.y) - max(halfLength - radius, 0.0), 0.0);
    return 1.0 - smoothstep(radius - aa, radius + aa, length(p));
}

void main() {
    const float stepAngle = 6.28318530718 / 64.0;
    vec2 p = (qt_TexCoord0 - 0.5) * side;
    float aa = max(0.001, 0.55 * fwidth(p.x));
    float inner = side * 0.47 * 0.56 + 7.0;
    float radial = length(p);
    if (radial < inner - aa || radial > inner + 3.0 + side * 0.205 + aa) {
        fragColor = vec4(0.0);
        return;
    }
    float ray = floor(atan(p.x, -p.y) / stepAngle + 0.5);
    int index = int(mod(ray, 64.0));
    float angle = ray * stepAngle;
    float level = pow(max(0.025, band(index)), 0.78);
    float halfLength = 0.5 * (3.0 + level * side * 0.205);
    vec2 local = vec2(dot(p, vec2(cos(angle), sin(angle))),
                      dot(p, vec2(sin(angle), -cos(angle))) - inner - halfLength);
    float glow = capsule(local, 2.5, halfLength, aa) * (0.08 + 0.12 * level);
    float core = capsule(local, 0.9 + level * 0.6, halfLength, aa) * (0.52 + 0.42 * level);
    int tint = index - (index / 3) * 3;
    vec4 color = tint == 0 ? primary : (tint == 1 ? secondary : tertiary);
    fragColor = color * (core + glow * (1.0 - core)) * qt_Opacity;
}
