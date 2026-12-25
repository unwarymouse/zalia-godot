SPR_BALL = 364;
SPR_FLAM = 365;
GO_sprite_init(SPR_BALL);
HostileFire_init_1(global.PI_MOB_RED);
despawn_offscreen_hor = 0;
vspd_adj = 1;
has_landed = 0;
VSPD_BOUNCE = 240;
BOUNCE_REQ = 32;
FADE_CUE = 32;
HSPD1 = (16 * facing_dir) & 255;
VSPD1 = 224;
Launch_timer = 0;
switch (ver)
{
    case 1:
        will_slide = 0;
        Launch_timer = 0;
        break;
    case 2:
        will_slide = !irandom(9);
        Launch_timer = 16;
        HSPD1 = (14 * facing_dir) & 255;
        VSPD1 = 212;
        hspd = 0;
        vspd = 0;
        vspd_adj = 0;
        break;
}
