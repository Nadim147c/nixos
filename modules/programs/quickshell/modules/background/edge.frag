#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    float t;
};

layout(binding = 1) uniform sampler2D fromSource;
layout(binding = 2) uniform sampler2D toSource;

float luma(vec3 c) {
    return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

float sobelEdge(sampler2D tex, vec2 uv, vec2 texel) {
    float tl = luma(texture(tex, uv + vec2(-texel.x, texel.y )).rgb);
    float tc = luma(texture(tex, uv + vec2(0.0,      texel.y )).rgb);
    float tr = luma(texture(tex, uv + vec2(texel.x,  texel.y )).rgb);
    float ml = luma(texture(tex, uv + vec2(-texel.x, 0.0     )).rgb);
    float mr = luma(texture(tex, uv + vec2(texel.x,  0.0     )).rgb);
    float bl = luma(texture(tex, uv + vec2(-texel.x, -texel.y)).rgb);
    float bc = luma(texture(tex, uv + vec2(0.0,      -texel.y)).rgb);
    float br = luma(texture(tex, uv + vec2(texel.x,  -texel.y)).rgb);

    float gx = -tl - 2.0 * ml - bl + tr + 2.0 * mr + br;
    float gy = -tl - 2.0 * tc - tr + bl + 2.0 * bc + br;

    return clamp(length(vec2(gx, gy)), 0.0, 1.0);
}

void main() {
    if (t <= 0.0) {
        fragColor = texture(fromSource, qt_TexCoord0) * qt_Opacity;
        return;
    }
    if (t >= 1.0) {
        fragColor = texture(toSource, qt_TexCoord0) * qt_Opacity;
        return;
    }

    vec4 fromTex = texture(fromSource, qt_TexCoord0);
    vec4 toTex = texture(toSource, qt_TexCoord0);

    vec2 texel = 1.0 / vec2(size);
    float edge = sobelEdge(toSource, qt_TexCoord0, texel);
    edge = smoothstep(0.15, 0.65, edge);

    float phase1 = clamp(t / 0.5, 0.0, 1.0);
    float phase2 = clamp((t - 0.5) / 0.5, 0.0, 1.0);

    float edgeReveal = smoothstep(0.0, 1.0, phase1 * (0.35 + 1.65 * edge));
    vec3 edgeTint = mix(toTex.rgb * 1.35 + vec3(0.15), toTex.rgb, phase2);
    vec4 edgeStage = vec4(mix(fromTex.rgb, edgeTint, edgeReveal), mix(fromTex.a, toTex.a, edgeReveal));

    vec4 finalColor = mix(edgeStage, toTex, smoothstep(0.0, 1.0, phase2));
    fragColor = finalColor * qt_Opacity;
}
