Boss_init_2();
GO_init_palidx(global.PI_MOB_ORG);
Head_SPRITE1 = 329;
Head_SPRITE2 = 330;
Head_SPRITE3 = 331;
Head_sprite = Head_SPRITE1;
Segment_SPRITE = 332;
var _a = 0;
sub_state_HIDE = _a++;
sub_state_RISE = _a++;
sub_state_ATTACK = _a++;
sub_state_ATTACK3 = _a++;
sub_state_DECEND = _a++;
sub_state = sub_state_HIDE;
YT_HIDE = viewYB() + 8;
set_xlyt(id, xl, YT_HIDE);
projectile_OBJ = 237;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
Attacks_VER = 3;
Attack1_DURATION1 = 16;
Attack1_DURATION2 = Attack1_DURATION1 << 2;
Attack1_CUE1 = Attack1_DURATION2;
Attack1_DURATION2 += Attack1_DURATION2;
Attack1_DURATION2 += 16;
Attack1_DURATION2 += Attack1_DURATION1;
Attack1_DURATION3 = 96;
Attack1_Y = ((viewYC() >> 8) << 8) + 144;
Attack1_Tokens_BASE = 4;
Attack1_Tokens_VARIENCE = 2;
Attack1_Tokens = 0;
Barba_refresh_Attack1_tokens();
Attack3_is_live = 1;
Attack3_tokens = 0;
Attack3_timer = 0;
BounceAttack_y_dir = 1;
Segment_COUNT = 8;
dl_xoff = ds_list_create();
var _i = Segment_COUNT - 1;
while (_i >= 0)
{
    ds_list_set(dl_xoff, _i, 0);
    _i--;
}
var _data = "";
var _clm1 = (arena_xl >> 3) - 1;
var _clm2 = _clm1;
var _ROW = ((((viewYC() >> 8) + 1) << 8) - 24) >> 3;
var _count = arena_w >> 3;
for (_i = 0; _i < _count; _i++)
{
    _clm1 = find_clm_solid(0, _clm2, _ROW, 1, 0, _clm2);
    if (_clm1 <= _clm2)
    {
        break;
    }
    _data += hex_str(_clm1);
    _clm2 = find_clm_solid(1, _clm1, _ROW, 1, 0, _clm1 + 1);
    _data += hex_str(_clm2 - _clm1);
}
Pit_idx = 0;
Pit_COUNT = string_length(_data) >> 2;
dg_PITS = ds_grid_create(Pit_COUNT, 3);
for (_i = 0; _i < Pit_COUNT; _i++)
{
    ds_grid_set(dg_PITS, _i, 1, str_hex(_data, _i << 1));
    ds_grid_set(dg_PITS, _i, 1, ds_grid_get(dg_PITS, _i, 1) << 3);
    ds_grid_set(dg_PITS, _i, 2, str_hex(_data, (_i << 1) + 1));
    ds_grid_set(dg_PITS, _i, 2, ds_grid_get(dg_PITS, _i, 2) << 3);
}
var _CLM = arena_x >> 3;
var _row = viewYB() >> 3;
Liquid_YT = (_row - 1) << 3;
for (_i = 0; _i < 16; _i++)
{
    if ((ds_grid_get(g.dg_RmTile_Liquid, _CLM, _row) & 255) != 172)
    {
        Liquid_YT = (_row + 1) << 3;
        break;
    }
    else
    {
        _row--;
    }
}
var _HSPD, _VSPD;
if (g.mod_Barba_Aim)
{
    _HSPD = "06090C0F11121313";
    _HSPD += "14151617";
    _VSPD = "12110F0D0B0A0907";
    _VSPD += "06060504";
}
else
{
    _HSPD = "060A0D0F11121313";
    _HSPD += "15161718";
    _VSPD = "161413110F0E0D0B";
    _VSPD += "0B0A0A09";
}
_count = string_length(_HSPD) >> 1;
dg_PROJ_SPEED = ds_grid_create(_count, 2);
for (_i = 0; _i < _count; _i++)
{
    ds_grid_set(dg_PROJ_SPEED, _i, 0, str_hex(_HSPD, _i));
    ds_grid_set(dg_PROJ_SPEED, _i, 1, str_hex(_VSPD, _i));
}
BodyHB_color = 65535;
ShieldHB_color = 16777215;
if (f.quest_num > 1)
{
    HP_IDX += 2;
    hp = ds_list_find_value(g.dl_HP, HP_IDX);
    XP_IDX += 2;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
}
HP = hp;
Boss_set_MusicBattle_props("_Boss01");
