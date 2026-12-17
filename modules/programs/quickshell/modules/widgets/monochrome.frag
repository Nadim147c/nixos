#version 440
#extension GL_GOOGLE_include_directive : require
#include "../common/oklab.glsl"

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(binding = 1) uniform sampler2D imageTexture;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 targetColor;
};

void main() {
    vec4 texColor = texture(imageTexture, qt_TexCoord0);
    vec3 texOklch = srgb_to_oklch(texColor.rgb);
    vec3 targetOklch = srgb_to_oklch(targetColor.rgb);
    vec3 finalOklch = vec3(texOklch.xy, targetOklch.z);

    fragColor = vec4(oklch_to_srgb(finalOklch), texColor.w) * qt_Opacity;
}
