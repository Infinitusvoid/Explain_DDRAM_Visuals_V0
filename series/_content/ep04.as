#include "lib/kit.as"
#include "lib/config.as"

// ---------------------------------------------------------------------------
//  Episode 04 -- The Read Transaction
//  A datasheet-style timing diagram: named lanes, a cycle grid, brackets with
//  values, and a latency budget bar that shows where the time actually goes.
// ---------------------------------------------------------------------------

float g_len = 44.0;

float[] CK_T   = {  0.0,  6.0, 14.0, 22.0, 30.0, 35.6, 40.4, 44.0 };
float[] CK_AZ  = { 88.0, 88.5, 87.6, 87.0, 86.6, 87.0, 88.0, 88.0 };
float[] CK_EL  = {  5.0,  6.0,  7.0,  6.2,  5.2,  8.0,  6.0,  4.6 };
float[] CK_D   = { 16.0, 15.6, 15.2, 15.0, 15.2, 10.6, 14.6, 13.0 };
float[] CK_FOV = { 46.0, 46.0, 46.0, 46.0, 46.0, 40.0, 46.0, 46.0 };
Vec3[]  CK_TG  = {
    Vec3(0.90, 2.70, 0.0),
    Vec3(0.90, 2.70, 0.0),
    Vec3(0.80, 2.65, 0.0),
    Vec3(0.95, 2.70, 0.0),
    Vec3(1.05, 2.65, 0.0),
    Vec3(0.00, 0.78, 0.0),
    Vec3(0.30, 2.40, 0.0),
    Vec3(0.20, 2.40, 0.0)
};

const float X0 = -7.40;
const float X1 =  9.60;
const float Y_CLK = 4.55;
const float Y_CMD = 2.75;
const float Y_DQ  = 1.05;
const float Y_BUDGET = 0.30;

const float X_ACT  = -4.25;
const float X_RD   =  2.20;
const float X_DATA =  4.60;
const float X_PRE  =  8.10;
const float PULSE_W = 0.70;
const float CMD_H = 0.55;
const float DQ_H = 0.62;

float g_px = 0.0;

void build_scene(Scene@ scene)
{
    kit_build(scene, "project/textures/cards.png", 7,
              460, 100, 70,
              70000, 0,
              400, 240,
              CFG_W, CFG_H, CFG_FPS, g_len,
              "renders/ep04_the_read_transaction.mp4",
              80);
}

// ---------------------------------------------------------------------------
float playhead(float t) { return mixf(X0 + 0.30, X1 - 0.40, seq(t, 6.2, 33.2)); }

float dimx(float x)
{
    return 0.42 + 0.58 * (1.0 - sstep(g_px - 0.05, g_px + 0.55, x));
}

float segFill(float p, float f0, float f1)
{
    if (f1 <= f0) return p >= f1 ? 1.0 : 0.0;
    return clamp01((p - f0) / (f1 - f0));
}

void grid_and_ruler(float a)
{
    for (int i = 0; i <= 17; ++i)
    {
        float x = X0 + float(i);
        float ga = ((i % 4) == 0) ? 0.060 : 0.026;
        line3(Vec3(x, 0.05, 0), Vec3(x, 5.12, 0), 0.006, steel(), ga * a);
        if ((i % 2) == 0) line3(Vec3(x, 5.25, 0), Vec3(x, 5.10, 0), 0.014, steel(), 0.34 * a);
    }
    line3(Vec3(X0, 5.25, 0), Vec3(X1, 5.25, 0), 0.012, steel(), 0.26 * a);
    label(Vec3(X0 + 0.55, 5.58, 0), L_TIME, 0.40, steel(), 0.80 * a);
}

void lanes(float a)
{
    line3(Vec3(X0, Y_CLK, 0), Vec3(X1, Y_CLK, 0), 0.010, steel(), 0.18 * a);
    line3(Vec3(X0, Y_CMD, 0), Vec3(X1, Y_CMD, 0), 0.010, steel(), 0.18 * a);
    line3(Vec3(X0, Y_DQ, 0),  Vec3(X1, Y_DQ, 0),  0.010, steel(), 0.18 * a);

    label(Vec3(X0 - 1.05, Y_CLK, 0), L_CLK, 0.55, cyan(), 0.90 * a);
    label(Vec3(X0 - 1.05, Y_CMD, 0), L_CMD, 0.55, cyan(), 0.90 * a);
    label(Vec3(X0 - 1.05, Y_DQ, 0),  L_DQ,  0.55, cyan(), 0.90 * a);
}

void clock_wave(float a)
{
    float amp = 0.40;
    float period = 1.0;
    float prevX = X0;
    float prevY = Y_CLK - amp;

    for (float x = X0; x < X1 - 0.01; x += period)
    {
        float hiY = Y_CLK + amp;
        float loY = Y_CLK - amp;
        bool high = fmod_p((x - X0) / period, 2.0) < 1.0;
        float y2 = high ? hiY : loY;

        line3(Vec3(prevX, prevY, 0), Vec3(x, prevY, 0), 0.022, cyan(), 0.90 * a * dimx(prevX));
        line3(Vec3(x, prevY, 0), Vec3(x, y2, 0), 0.038, cyan(), 0.95 * a * dimx(x));

        float xe = x + period * 0.5;
        if (xe > X1) xe = X1;
        line3(Vec3(x, y2, 0), Vec3(xe, y2, 0), 0.022, cyan(), 0.90 * a * dimx(x));

        prevX = xe;
        prevY = y2;
    }
}

void cmd_pulse(float x, float w, float h, Vec3 col, int row, float a)
{
    float x1 = x + w;
    float d = dimx(x + w * 0.5);

    box(Vec3((x + x1) * 0.5, Y_CMD + h * 0.5, 0), w * 0.5, h * 0.5, 0.004, col, 0.48 * a * d);
    line3(Vec3(x, Y_CMD, 0), Vec3(x, Y_CMD + h, 0), 0.022, col, 1.0 * a * d);
    line3(Vec3(x, Y_CMD + h, 0), Vec3(x1, Y_CMD + h, 0), 0.030, col, 1.0 * a * d);
    line3(Vec3(x1, Y_CMD + h, 0), Vec3(x1, Y_CMD, 0), 0.022, col, 1.0 * a * d);

    label(Vec3((x + x1) * 0.5, Y_CMD + h * 0.5, 0), row, 0.28, white(), 0.95 * a * d);
}

void data_beats(float a)
{
    for (int b = 0; b < 4; ++b)
    {
        float x = X_DATA + float(b) * 0.72;
        float x1 = x + 0.50;
        float d = dimx(x + 0.25);
        float ba = a * d * (1.0 - 0.18 * float(b));

        box(Vec3((x + x1) * 0.5, Y_DQ + DQ_H * 0.5, 0), (x1 - x) * 0.5, DQ_H * 0.5, 0.004, violet(), 0.30 * ba);
        line3(Vec3(x, Y_DQ, 0), Vec3(x, Y_DQ + DQ_H, 0), 0.016, violet(), 0.9 * ba);
        line3(Vec3(x, Y_DQ + DQ_H, 0), Vec3(x1, Y_DQ + DQ_H, 0), 0.022, violet(), 0.9 * ba);
        line3(Vec3(x1, Y_DQ + DQ_H, 0), Vec3(x1, Y_DQ, 0), 0.016, violet(), 0.9 * ba);
    }
    float dBurst = dimx(X_DATA + 1.4);
    label(Vec3(X_DATA + 1.36, Y_DQ + DQ_H + 0.30, 0), L_BURST, 0.34, violet(), 0.85 * a * dBurst);
}

void bracket(float y, float x0, float x1, Vec3 col, int row, float a, float k)
{
    float d = dimx(x1);
    float kk = clamp01(k);
    float xk = x0 + (x1 - x0) * kk;

    // ghost of the full span, so the target is always legible
    line3(Vec3(x0, y, 0), Vec3(x1, y, 0), 0.010, col, 0.16 * a * d);

    // the time accumulated so far
    line3(Vec3(x0, y, 0), Vec3(xk, y, 0), 0.020, col, 0.95 * a * d);
    line3(Vec3(x0, y, 0), Vec3(x0, y + 0.16, 0), 0.018, col, 0.95 * a * d);
    line3(Vec3(x0, y + 0.16, 0), Vec3(xk, y + 0.16, 0), 0.010, col, 0.45 * a * d);
    line3(Vec3(xk, y, 0), Vec3(xk, y + 0.16, 0), 0.022, white(), 0.85 * a * d);

    if (kk > 0.72)
    {
        float la = (kk - 0.72) / 0.28;
        label(Vec3((x0 + x1) * 0.5, y + 0.26, 0), row, 0.38, col, 0.92 * a * d * la);
    }
}
void row_open_marker(float a)
{
    float x0 = X_ACT + 0.35;
    float x1 = X_PRE + 0.35;
    float d = dimx(x0 + 0.9);

    line3(Vec3(x0, 2.16, 0), Vec3(x1, 2.16, 0), 0.085, amber(), 0.32 * a * d);
    line3(Vec3(x0, 0.35, 0), Vec3(x0, 5.02, 0), 0.010, amber(), 0.16 * a);
    line3(Vec3(x1, 0.35, 0), Vec3(x1, 5.02, 0), 0.010, amber(), 0.16 * a);

    label(Vec3((x0 + x1) * 0.5, 2.52, 0), L_ROWOPEN, 0.34, amber(), 0.70 * a * d);
}

void budget_seg(float x0, float w, float fill, float y, float h, Vec3 col, int row, float a)
{
    float wf = w * fill;
    if (wf > 0.001)
    {
        box(Vec3(x0 + wf * 0.5, y + h * 0.5, 0), wf * 0.5, h * 0.5, 0.004, col, 0.22 * a);
        line3(Vec3(x0, y + h, 0), Vec3(x0 + wf, y + h, 0), 0.018, col, 0.90 * a);
        line3(Vec3(x0, y, 0), Vec3(x0 + wf, y, 0), 0.014, col, 0.45 * a);
        line3(Vec3(x0 + wf, y, 0), Vec3(x0 + wf, y + h, 0), 0.016, white(), 0.55 * a);
    }
    label(Vec3(x0 + w * 0.5, y - 0.36, 0), row, 0.34, col, 0.85 * a);
}

void budget(float t)
{
    float a = sstep(35.0, 35.8, t) * (1.0 - sstep(39.9, 40.6, t));
    if (a <= 0.01) return;

    float x0 = -3.05;
    float total = 6.10;
    float y = Y_BUDGET;
    float h = 0.70;

    float wACT = 0.34;
    float wRCD = total * 0.44;
    float wCL = total * 0.20;
    float wBURST = total * 0.36;

    float p = seq(t, 35.0, 39.8);
    float xEnd = x0 + wACT + wRCD + wCL + wBURST;

    budget_seg(x0, wACT, segFill(p, 0.00, 0.08), y, h, amber(), L_ACT, a);
    budget_seg(x0 + wACT, wRCD, segFill(p, 0.08, 0.62), y, h, mix3(white(), cyan(), 0.35), L_TRCD_S, a);
    budget_seg(x0 + wACT + wRCD, wCL, segFill(p, 0.62, 0.82), y, h, cyan(), L_CL_S, a);
    budget_seg(x0 + wACT + wRCD + wCL, wBURST, segFill(p, 0.82, 1.00), y, h, violet(), L_BURST, a);

    // frame
    float barA = 0.55 * a;
    line3(Vec3(x0, y, 0), Vec3(xEnd, y, 0), 0.014, steel(), barA);
    line3(Vec3(x0, y + h, 0), Vec3(xEnd, y + h, 0), 0.012, steel(), barA);
    line3(Vec3(x0, y, 0), Vec3(x0, y + h, 0), 0.016, steel(), barA);
    line3(Vec3(xEnd, y + h, 0), Vec3(xEnd, y, 0), 0.016, steel(), barA);

    // total
    float totalA = sstep(0.80, 0.95, p) * a;
    if (totalA > 0.01)
    {
        line3(Vec3(x0, y - 0.58, 0), Vec3(xEnd, y - 0.58, 0), 0.010, white(), 0.45 * totalA);
        line3(Vec3(x0, y - 0.58, 0), Vec3(x0, y - 0.46, 0), 0.012, white(), 0.55 * totalA);
        line3(Vec3(xEnd, y - 0.58, 0), Vec3(xEnd, y - 0.46, 0), 0.012, white(), 0.55 * totalA);
        label(Vec3(xEnd + 1.15, y + h * 0.5 - 0.16, 0), L_TOTAL, 0.46, white(), 0.95 * totalA);
    }
}
void update_scene(Scene@ scene, float time, float dt)
{
    begin_frame();

    g_px = playhead(time);
    float a = 1.0;
    a -= 0.62 * sstep(35.0, 36.3, time) * (1.0 - sstep(40.0, 40.8, time));
    a -= 0.93 * sstep(40.0, 41.2, time);
    if (a < 0.07) a = 0.07;

    grid_and_ruler(a);
    row_open_marker(a);
    lanes(a);
    clock_wave(a);

    // command pulses: ACT, RD, PRE
    cmd_pulse(X_ACT, PULSE_W, CMD_H, amber(), L_ACT, a);
    cmd_pulse(X_RD,  PULSE_W, CMD_H, cyan(),  L_RD,  a);
    cmd_pulse(X_PRE, PULSE_W, CMD_H, rose(),  L_PRE, a);

    // brackets
    bracket(3.65, X_ACT + 0.35, X_RD + 0.35, white(), L_TRCD_S, a, seq(time, 15.2, 20.6));
    bracket(3.65, X_RD + 0.35, X_DATA, white(), L_CL_S, a, seq(time, 24.6, 28.8));
    bracket(3.65, X_PRE + 0.35, X1 - 0.15, white(), L_TRP_S, a, seq(time, 32.4, 34.8));

    data_beats(a);

    // data draining off the bus at the end of the burst
    if (time > 25.2 && time < 29.4)
    {
        g_flow_a.set_vec3("u_a", X_DATA + 2.6, Y_DQ + 0.2, 0);
        g_flow_a.set_vec3("u_b", X1 - 0.2, Y_DQ + 0.2, 0);
        g_flow_a.set_float("u_progress", sstep(25.2, 27.6, time));
        g_flow_a.set_vec3("u_color", 0.72, 0.62, 1.0);
        g_flow_a.set_float("u_alpha", 0.9 * (1.0 - sstep(28.4, 29.4, time)));
        g_flow_a.set_float("u_speed", 0.55);
        g_flow_a.set_float("u_spread", 0.05);
    }
    else g_flow_a.set_float("u_alpha", 0.0);

    // playhead
    float playA = sstep(6.0, 6.6, time) * (1.0 - sstep(33.0, 34.0, time));
    if (playA > 0.01)
    {
        line3(Vec3(g_px, 0.05, 0), Vec3(g_px, 5.10, 0), 0.018, white(), 0.55 * playA);
        glow(Vec3(g_px, 2.60, 0), 0.62, cyan(), 0.07 * playA);
        box(Vec3(g_px, 2.55, 0), 0.42, 2.30, 0.002, cyan(), 0.05 * playA);
        glow(Vec3(g_px, 5.10, 0), 0.16, white(), 0.25 * playA);
    }

    budget(time);

    cam_track(time, CK_T, CK_AZ, CK_EL, CK_D, CK_TG, CK_FOV);
    camera_set_position(camera_x() + 0.07 * sin(time * 0.71),
                        camera_y() + 0.05 * sin(time * 0.93 + 1.3),
                        camera_z() + 0.07 * cos(time * 0.61));
    end_frame();

    // ---- typography
    float a0 = card_alpha(time, 0.9, 5.4, 0.7, 0.5);
    float a1 = card_alpha(time, 6.2, 13.2, 0.5, 0.5);
    float a2 = card_alpha(time, 13.6, 20.6, 0.5, 0.5);
    float a3 = card_alpha(time, 21.2, 28.6, 0.5, 0.5);
    float a4 = card_alpha(time, 29.2, 35.2, 0.5, 0.5);
    float a5 = card_alpha(time, 36.0, 40.0, 0.5, 0.5);
    float a6 = card_alpha(time, 40.6, 43.6, 0.6, 0.6);

    if (a0 > 0.001) show_card(0, a0, (1.0 - a0) * 0.012);
    else if (a1 > 0.001) show_card(1, a1, (1.0 - a1) * 0.012);
    else if (a2 > 0.001) show_card(2, a2, (1.0 - a2) * 0.012);
    else if (a3 > 0.001) show_card(3, a3, (1.0 - a3) * 0.012);
    else if (a4 > 0.001) show_card(4, a4, (1.0 - a4) * 0.012);
    else if (a5 > 0.001) show_card(5, a5, (1.0 - a5) * 0.012);
    else show_card(6, a6, (1.0 - a6) * 0.012);

    float exp = sstep(0.0, 0.9, time) * (1.0 - 0.6 * sstep(43.0, 44.0, time));
    exp *= 1.0 - 0.13 * pulse(time, 14.0, 0.10);
    exp *= 1.0 - 0.13 * pulse(time, 22.0, 0.10);
    exp *= 1.0 - 0.13 * pulse(time, 30.0, 0.10);
    exp *= 1.0 - 0.13 * pulse(time, 36.0, 0.12);
    g_final_pass.set_float("u_exposure", exp * 0.95);
}












