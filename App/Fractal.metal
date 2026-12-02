#include <metal_stdlib>
using namespace metal;

struct Uniforms {
    float width;
    float height;
    float angle;
    uint iterations;
    uint samples;
};

vertex float4 fullscreenVertex(uint id [[vertex_id]]) {
    return float4(id == 1 ? 3.0f : -1.0f, id == 2 ? 3.0f : -1.0f, 0, 1);
}

// Spherical power-eight recurrence for a Mandelbulb implicit field.
static float field(float3 position, uint limit) {
    float3 orbit = position;
    for (uint index = 0; index < limit; ++index) {
        float radius = length(orbit);
        if (radius > 2.0f) {
            break;
        }
        if (radius < 1e-8f) {
            orbit = position;
            continue;
        }
        float azimuth = 8.0f * atan2(orbit.y, orbit.x);
        float polar = 8.0f * acos(clamp(orbit.z / radius, -1.0f, 1.0f));
        float radius2 = radius * radius;
        float radius4 = radius2 * radius2;
        float planar = sin(polar);
        orbit = position + radius4 * radius4 *
            float3(planar * cos(azimuth), planar * sin(azimuth), cos(polar));
    }
    return 4.0f - dot(orbit, orbit);
}

static float3 surfaceNormal(float3 point, float spacing, uint iterations, uint samples) {
    float3 gradient(0.0f);
    for (uint index = 0; index < samples; ++index) {
        float offset = spacing * (1.0f + 0.5f * float(index) / float(samples));
        float3 x = float3(offset, 0, 0);
        float3 y = float3(0, offset, 0);
        float3 z = float3(0, 0, offset);
        gradient += float3(field(point - x, iterations) - field(point + x, iterations),
                           field(point - y, iterations) - field(point + y, iterations),
                           field(point - z, iterations) - field(point + z, iterations)) / offset;
    }
    float magnitude = length(gradient);
    return magnitude > 1e-10f ? gradient / magnitude : normalize(point);
}

fragment float4 fractalFragment(float4 pixel [[position]],
                                 constant Uniforms &settings [[buffer(0)]]) {
    float2 uv = (2.0f * pixel.xy - float2(settings.width, settings.height)) /
                min(settings.width, settings.height);
    float angle = settings.angle + 2.8f;
    float3 eye = 3.0f * float3(cos(angle) * cos(0.4f), sin(angle) * cos(0.4f), sin(0.4f));
    float3 forward = normalize(-eye);
    float3 right = normalize(cross(forward, float3(0, 0, 1)));
    float3 up = cross(right, forward);
    float3 ray = normalize(forward + 0.62f * (right * uv.x - up * uv.y));
    float projection = dot(eye, ray);
    float discriminant = projection * projection - dot(eye, eye) + 4.0f;
    if (discriminant <= 0.0f) {
        return float4(0, 0, 0, 1);
    }

    float root = sqrt(discriminant);
    float entry = -projection - root;
    float exit = -projection + root;
    constexpr uint steps = 384;
    float delta = (exit - entry) / float(steps);
    float previous = entry;
    for (uint index = 0; index <= steps; ++index) {
        float current = entry + delta * float(index);
        if (field(eye + ray * current, settings.iterations) > 0.0f) {
            float lower = previous;
            float upper = current;
            for (uint refinement = 0; refinement < 8; ++refinement) {
                float middle = 0.5f * (lower + upper);
                if (field(eye + ray * middle, settings.iterations) > 0.0f) {
                    upper = middle;
                } else {
                    lower = middle;
                }
            }
            float distance = 0.5f * (upper + lower);
            float3 point = eye + ray * distance;
            float3 normal = surfaceNormal(point, max(0.0002f, distance * 0.00025f),
                                          settings.iterations, settings.samples);
            float3 lamp = normalize(-forward + 1.5f * up + 0.45f * right);
            float diffuse = max(0.0f, dot(normal, lamp));
            float shine = pow(max(0.0f, dot(reflect(ray, normal), lamp)), 8.0f);
            float stripe = dot(point, point) * 10.0f;
            float3 pigment = 0.5f + 0.5f * sin(stripe + float3(0, 2.05f, -2.05f));
            return float4(pigment * (0.28f + 0.44f * diffuse + 0.28f * shine), 1);
        }
        previous = current;
    }
    return float4(0, 0, 0, 1);
}
