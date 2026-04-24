#include <metal_stdlib>
using namespace metal;

struct VertexOut {
    float4 position [[position]];
    float2 texCoord;
};

// Full-screen triangle strip: VID 0..3 covers the entire NDC quad.
// Syphon textures use OpenGL convention (origin bottom-left), so flip V only.
vertex VertexOut fullscreenVertex(uint vid [[vertex_id]]) {
    const float4 positions[4] = {
        float4(-1.0,  1.0, 0.0, 1.0),  // top-left
        float4( 1.0,  1.0, 0.0, 1.0),  // top-right
        float4(-1.0, -1.0, 0.0, 1.0),  // bottom-left
        float4( 1.0, -1.0, 0.0, 1.0),  // bottom-right
    };
    const float2 texCoords[4] = {
        float2(0.0, 1.0),   // top-left    → texture bottom-left
        float2(1.0, 1.0),   // top-right   → texture bottom-right
        float2(0.0, 0.0),   // bottom-left → texture top-left
        float2(1.0, 0.0),   // bottom-right→ texture top-right
    };
    VertexOut out;
    out.position = positions[vid];
    out.texCoord = texCoords[vid];
    return out;
}

fragment float4 textureFragment(VertexOut in [[stage_in]],
                                texture2d<float> tex [[texture(0)]]) {
    constexpr sampler s(filter::linear, address::clamp_to_edge);
    return tex.sample(s, in.texCoord);
}
