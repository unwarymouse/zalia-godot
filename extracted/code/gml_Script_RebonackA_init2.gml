Boss_init_2();
GO_init_palidx(global.PI_MOB_BLU);
if (ver == 2)
{
    GO_init_palidx(global.PI_MOB_PUR);
    var _PAL = build_pal(p.C_WHT1, p.C_BLK1, p.C_VLT4, p.C_BLK1, -2, -2, -2, -2);
    change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(palidx_def), string_length(_PAL), _PAL));
}
phase = 1;
reboB = 0;
Turn_DURATION = 32;
Turn_timer = 0;
Explode_DURATION = 32;
Explode_counter = 0;
if (f.quest_num > 1)
{
    HP_IDX += 4;
}
HP_IDX = clamp(HP_IDX, 0, ds_list_size(g.dl_HP) - 1);
hp = ds_list_find_value(g.dl_HP, HP_IDX);
HP_CUE = ds_list_find_value(g.dl_HP, HP_IDX) >> 1;
if (f.quest_num > 1 && ver == 1)
{
    XP_IDX += 2;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
}
hspd_SWAY = 4;
hspd_MAX = 48 + ((ver == 2) << 3);
Front_SPRITE = 314;
Front_xoff = 0;
Back_SPRITE1 = 315;
Back_SPRITE2 = 316;
Back_sprite = Back_SPRITE1;
Back_xoff = 0;
XOFF_DATA = "00FEFCFAF8FAFCFE0002040608060402";
Rider_SPRITE = 317;
Rider_sprite = 0;
Rider_yoff = 0;
var _DIST = 40 * sign_(arena_w == 256);
_DIST = (arena_w >> 1) + _DIST;
Boss_init_2b(_DIST);
facing_dir = -sign_(x - arena_x);
set_xy(id, x, y - 2);
target_side = facing_dir;
BodyHB_color = 16711680;
BodyHB_IDX_LFT = 13;
BodyHB_IDX_RGT = 2;
BodyHB_idx = BodyHB_IDX_LFT;
ShieldHB_color = 16777215;
ShieldHB_IDX = 5;
ShieldHB_idx = ShieldHB_IDX;
SwordHB_W = 14 + g.HB_ADJ_W;
SwordHB_H = 1 + g.HB_ADJ_H;
SwordHB_w = SwordHB_W;
SwordHB_h = SwordHB_H;
Proj_USE = f.quest_num > 1;
if (Proj_USE)
{
    Proj_OBJ = 239;
    Proj_DEPTH = 145;
    Proj_tokens = 1;
    Proj_DIST1 = arena_x - (arena_xl + 8);
    Proj_YT = (g.rm_row0 + 13) << 3;
    with (ArenaGate)
    {
        other.Proj_YT = DOOR_Y - 32;
        break;
    }
}
