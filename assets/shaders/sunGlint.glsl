uniform vec2 gameSize;
uniform Image occlusionCanvas;
uniform vec3 sunPos;

vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
    float sunRadius = sunPos.z;
    vec2 sunXY = sunPos.xy;

    int samples = 0;
    int occluded = 0;
    vec2 clearPositionSum = vec2(0.0);
    int clearSamples = 0;

    float spacing = 8.0;

    for (float y = -sunRadius; y <= sunRadius; y += spacing)
    for (float x = -sunRadius; x <= sunRadius; x += spacing)

    if (x*x + y*y <= sunRadius*sunRadius)
    {
        vec2 p = sunXY + vec2(x, y);

        vec2 uv = p / gameSize;

        vec4 occ = Texel(occlusionCanvas, uv);

        samples++;

        if (occ.a > 0.0)
            occluded++;
        else
        {
            clearPositionSum += vec2(x, y) / (2.0 * sunRadius) + vec2(0.5);
            clearSamples++;
        }
    }

    float percentage = float(occluded) / float(samples);
    vec2 averageClearPosition = clearPositionSum / float(clearSamples);

    return vec4(percentage, averageClearPosition, 1.0);
}