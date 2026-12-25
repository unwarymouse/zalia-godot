Boss_init_2();
if (ver == 2)
{
    var _CLMS = 4;
    spawn_xl = (arena_w >> 1 >> 3) - _CLMS - (ww_ >> 3);
    spawn_xl = _CLMS + irandom(spawn_xl);
    spawn_xl = spawn_xl << 3;
    spawn_xl *= sign_(global.pc.x < arena_x);
    spawn_xl = arena_x + spawn_xl;
    spawn_xl -= ww_;
    set_xy(id, spawn_xl + sprite_index_xoff, spawn_yt + sprite_index_yoff);
    NPC_catch_item();
}
GO_init_palidx(global.PI_MOB_RED);
SPRITE_IDLE = 318;
SPRITE_ATTACK = 319;
SPRITE_FORWARD = 321;
GROUND_Y = (((viewYC() >> 8) + 1) << 8) - 24;
GROUND_Y = get_ground_y(arena_xl + 8, GROUND_Y, -1, GROUND_Y);
spawn_yt = GROUND_Y - hh;
set_xy(id, x, spawn_yt + sprite_index_yoff);
Boss_init_2b(-1);
projectile_OBJ = 246;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
Attack2_PROJECTILE = 238;
Attack2_DURATION1 = 255;
Attack2_SPACING = 32;
Attack2_xl = arena_xl;
Attack2_YT = ((g.rm_rows - 32) + 8) << 3;
if (ver == 2)
{
    Attack2_YT = ((viewYT() >> 3) + 3) << 3;
}
Attack2_TIMING = 8;
Attack2_CUE0 = 208;
Attack2_CUE1 = Attack2_CUE0 - 56;
Attack2_CUE2 = Attack2_CUE1 - ((arena_w div Attack2_SPACING) * Attack2_TIMING);
Attack2_CUE3 = Attack2_CUE2 - 24;
Attack2_CUE4 = 0;
Attack2_CUE5 = min(Attack2_CUE1 + 24, Attack2_CUE0);
Attack2_dir = sign_(irandom(1));
Carock_set_Attack2x();
FlameSmall_SPRITE = 592;
FlameSmall_SPRITE_Y = GROUND_Y - (sprite_get_height(FlameSmall_SPRITE) >> 1);
Attack3_PROJECTILE = 238;
Attack3_Y = GROUND_Y - 8;
Attack3_DURATION0 = 256;
Attack3_DURATION1 = 160;
Attack3_DURATION2 = 24;
Attack3_CUE0 = 16;
Attack3_CUE1 = Attack3_DURATION0 - 32;
Attack3_CUE2 = Attack3_CUE0 + Attack3_DURATION2;
Attack3_CUE3 = Attack3_CUE1 - Attack3_DURATION2;
Attack3_CUE4 = Attack3_DURATION0 - 16;
dg_Attack3 = ds_grid_create(0, 3);
var _a = 0;
for (var _i = 0; _i < 7; _i++)
{
    ds_grid_resize(dg_Attack3, ds_grid_width(dg_Attack3) + 2, ds_grid_height(dg_Attack3));
    _a += 5;
    ds_grid_set(dg_Attack3, (_i << 1) + 0, 0, arena_xl + (_a++ << 3) + 4);
    ds_grid_set(dg_Attack3, (_i << 1) + 1, 0, arena_xl + (_a++ << 3) + 4);
}
DURATION1 = 16;
DURATION2 = 32;
DURATION3 = 208;
DURATION4 = 32;
DURATION5 = DURATION4 + DURATION4;
DURATION6 = 5;
DURATION7 = 319;
DURATION8 = 255;
attack_timer = DURATION7 + irandom(DURATION8);
_a = 1;
sub_state_ATTACK_1A = _a++;
sub_state_ATTACK_1B = _a++;
sub_state_ATTACK_1C = _a++;
sub_state_ATTACK_1D = _a++;
sub_state_ATTACK_2A = _a++;
sub_state_ATTACK_2B = _a++;
sub_state_ATTACK_3A = _a++;
sub_state_ATTACK_3B = _a++;
sub_state = sub_state_ATTACK_1A;
sub_state_timer = DURATION1;
BodyHB_color = 65535;
if (f.quest_num > 1)
{
    XP_IDX += 2;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
}
Boss_set_MusicBattle_props("_Boss01");
