#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Every effect gets the bounds of the view and a progress: 0 shows the view as it is, 1 shows nothing.
// Colors are premultiplied, so scaling a whole color fades it.

static float hash(float2 p) {
    float3 q = fract(float3(p.x, p.y, p.x) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

static float valueNoise(float2 p) {
    float2 cell = floor(p);
    float2 f = fract(p);
    float2 u = f * f * (3.0 - 2.0 * f);
    float bottom = mix(hash(cell), hash(cell + float2(1.0, 0.0)), u.x);
    float top = mix(hash(cell + float2(0.0, 1.0)), hash(cell + float2(1.0, 1.0)), u.x);
    return mix(bottom, top, u.y);
}

// Four octaves, stretched so that the values fill 0 to 1.
static float cloud(float2 p) {
    float sum = 0.0;
    float weight = 0.5;
    for (int i = 0; i < 4; i++) {
        sum += weight * valueNoise(p);
        p = p * 2.03 + float2(17.0, 9.0);
        weight *= 0.5;
    }
    return clamp((sum - 0.2) / 0.56, 0.0, 1.0);
}

static float2 centerOf(float4 bounds, float2 anchor) {
    return bounds.xy + bounds.zw * anchor;
}

// The distance from a point to the farthest corner.
static float reach(float4 bounds, float2 center) {
    float2 farthest = max(abs(center - bounds.xy), abs(bounds.xy + bounds.zw - center));
    return length(farthest);
}

// Burns away in the shape of clouds, with a glowing edge.
[[ stitchable ]] half4 st_dissolve(float2 position, SwiftUI::Layer layer, float4 bounds, float progress,
                                   float scale, float edgeWidth, half4 edge) {
    float noise = cloud(position / scale);
    // From just below the glow at 0 to just above the brightest noise at 1.
    float threshold = mix(-edgeWidth - 0.015, 1.015, progress);
    float visible = smoothstep(threshold - 0.012, threshold + 0.012, noise);
    float glow = 1.0 - smoothstep(threshold, threshold + edgeWidth, noise);
    half4 color = layer.sample(position);
    // Hot in the middle of the edge, the color of the edge around it.
    half3 heat = edge.rgb + half3(glow * glow * 0.6);
    color.rgb = mix(color.rgb, heat * color.a, half(glow) * edge.a);
    return color * half(visible);
}

// A ring runs outward like a drop in water, and takes the view with it.
[[ stitchable ]] half4 st_ripple(float2 position, SwiftUI::Layer layer, float4 bounds, float progress,
                                 float2 anchor, float amplitude, float wavelength) {
    float2 center = centerOf(bounds, anchor);
    float2 away = position - center;
    float distance = length(away);
    float width = wavelength * 2.5;
    float front = mix(-width, reach(bounds, center) + width, progress);
    float behind = distance - front;
    float envelope = exp(-behind * behind / (width * width * 0.5));
    float height = sin(behind / wavelength * 6.2832) * envelope;
    float2 direction = distance > 0.001 ? away / distance : float2(0.0);
    half4 color = layer.sample(position - direction * height * amplitude);
    color.rgb += half3(max(height, 0.0) * 0.22) * color.a;
    return color * half(smoothstep(-width * 0.55, -width * 0.05, behind));
}

// Blocks that grow, and then drop out one by one.
[[ stitchable ]] half4 st_pixelate(float2 position, SwiftUI::Layer layer, float4 bounds, float progress, float block) {
    float size = max(1.0, exp2(floor(log2(block) * smoothstep(0.0, 0.55, progress) + 0.01)));
    float2 cell = floor((position - bounds.xy) / size);
    float2 middle = bounds.xy + (cell + 0.5) * size;
    half4 color = size > 1.0 ? layer.sample(min(middle, bounds.xy + bounds.zw - 0.5)) : layer.sample(position);
    float gone = smoothstep(0.4, 1.0, progress) * 1.02;
    return color * half(step(gone, hash(cell + 7.0) + 0.0001));
}

// Turns around its middle like water in a drain.
[[ stitchable ]] half4 st_swirl(float2 position, SwiftUI::Layer layer, float4 bounds, float progress,
                                float2 anchor, float turns) {
    float2 center = centerOf(bounds, anchor);
    float radius = reach(bounds, center);
    float2 away = position - center;
    float inside = max(0.0, 1.0 - length(away) / radius);
    float angle = turns * 6.2832 * progress * inside * inside;
    float2 turned = float2(away.x * cos(angle) - away.y * sin(angle), away.x * sin(angle) + away.y * cos(angle));
    // The view shrinks into the drain at the end.
    float shrink = 1.0 / max(0.001, 1.0 - progress * progress);
    return layer.sample(center + turned * shrink) * half(1.0 - smoothstep(0.75, 1.0, progress));
}

// Torn into bands that jump sideways, with the colors apart.
[[ stitchable ]] half4 st_glitch(float2 position, SwiftUI::Layer layer, float4 bounds, float progress,
                                 float strength, float band) {
    // The picture changes in steps, like a bad signal.
    float beat = floor(progress * 14.0);
    float unrest = smoothstep(0.0, 0.25, progress);
    float row = floor((position.y - bounds.y) / (band * (0.6 + hash(float2(beat, 3.0)))));
    float jump = hash(float2(row, beat)) - 0.5;
    jump *= step(0.45, hash(float2(row + 31.0, beat)));
    float shift = jump * 2.0 * strength * unrest * (0.4 + progress);
    float split = strength * 0.22 * unrest;
    half4 red = layer.sample(position + float2(shift + split, 0.0));
    half4 green = layer.sample(position + float2(shift, 0.0));
    half4 blue = layer.sample(position + float2(shift - split, 0.0));
    half4 color = half4(red.r, green.g, blue.b, max(green.a, max(red.a, blue.a)));
    color.rgb *= half(1.0 - 0.18 * unrest * step(0.5, fract(position.y / 3.0)));
    // About a third of the bands are gone halfway, so that the next view already shows.
    float gone = smoothstep(0.25, 0.95, progress) * 1.02;
    return color * half(step(gone, hash(float2(row + 71.0, 5.0)) + 0.0001));
}

// A circle that closes, like at the end of an old film.
[[ stitchable ]] half4 st_iris(float2 position, SwiftUI::Layer layer, float4 bounds, float progress,
                               float2 anchor, float softness, float ring, half4 edge) {
    float2 center = centerOf(bounds, anchor);
    float radius = (1.0 - progress) * (reach(bounds, center) + softness + ring);
    float distance = length(position - center);
    half4 color = layer.sample(position);
    if (ring > 0.0) {
        float inRing = smoothstep(radius - ring - 1.0, radius - ring, distance);
        color.rgb = mix(color.rgb, edge.rgb * color.a, half(inRing) * edge.a);
    }
    return color * half(1.0 - smoothstep(radius - softness, radius, distance));
}

// Slats that turn away, one after the other.
[[ stitchable ]] half4 st_blinds(float2 position, SwiftUI::Layer layer, float4 bounds, float progress,
                                 float count, float2 direction) {
    float2 middle = bounds.xy + bounds.zw * 0.5;
    float extent = dot(abs(direction), bounds.zw);
    float along = dot(position - middle, direction) + extent * 0.5;
    float width = extent / count;
    float slat = floor(along / width);
    float inSlat = fract(along / width) - 0.5;
    // Every slat starts a little after the one before it.
    float delay = 0.4 * slat / max(1.0, count - 1.0);
    float turn = clamp((progress - delay) / 0.6, 0.0, 1.0);
    float open = cos(turn * 1.5708);
    float source = inSlat / max(open, 0.001);
    if (abs(source) > 0.5) {
        return half4(0.0);
    }
    half4 color = layer.sample(position + direction * (source - inSlat) * width);
    // The side that turns away gets darker.
    color.rgb *= half(1.0 - (1.0 - open) * (0.35 + 0.5 * (source + 0.5)));
    return color;
}

// Washed off by a wave that comes in from one side.
[[ stitchable ]] half4 st_wave(float2 position, SwiftUI::Layer layer, float4 bounds, float progress,
                               float2 direction, float amplitude, float wavelength) {
    float2 across = float2(-direction.y, direction.x);
    float extent = dot(abs(direction), bounds.zw);
    float2 start = bounds.xy + bounds.zw * (0.5 - 0.5 * direction);
    float along = dot(position - start, direction);
    float side = dot(position - start, across) / wavelength * 6.2832;
    float swell = sin(side + progress * 7.0) + 0.45 * sin(side * 1.9 - progress * 11.0);
    // The swell reaches 1.45 amplitudes, and the water in front of it is still felt 6 amplitudes on.
    float front = mix(-7.5 * amplitude, extent + 1.6 * amplitude, progress) + swell * amplitude;
    float ahead = along - front;
    // Right in front of the wave the view is pushed together, as if seen through water.
    float lens = exp(-max(ahead, 0.0) / (amplitude * 1.3));
    half4 color = layer.sample(position - direction * lens * amplitude * 1.6);
    float crest = exp(-ahead * ahead / (amplitude * amplitude * 0.06));
    color.rgb += half3(lens * 0.10 + crest * 0.45) * color.a;
    return color * half(smoothstep(-1.0, 1.0, ahead));
}
