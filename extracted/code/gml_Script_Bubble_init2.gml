VER_BIT_FAST = 2;
VER_BIT_STAB = 4;
VER_BIT_GIAN = 8;
VER_BIT_DORM = 16;
VER_BIT_CLNG = 32;
is_dormant = (ver & VER_BIT_DORM) != 0;
SPR_SKUL_1 = 7;
SPR_SKUL_2 = 8;
if (is_dormant)
{
    spr_skul = SPR_SKUL_2;
}
else
{
    spr_skul = SPR_SKUL_1;
}
SPR_AURA_1A = 4;
SPR_AURA_1B = 5;
if (is_dormant)
{
    spr_aura = 0;
}
else
{
    spr_aura = SPR_AURA_1A;
}
SPR_GIAN_A = 136;
SPR_GIAN_B = 137;
DRAW_YOFF = 0;
var _spawn_datakey = dk_spawn;
if (!is_undefined(dk_spawn))
{
    _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
}
if (!is_undefined(_spawn_datakey) && !is_undefined(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_pal_idx")))
{
    GO_init_palidx(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_pal_idx"));
}
else
{
    GO_init_palidx(global.PI_MOB_BLU);
}
var _DIR_DATA = 10;
if (!is_undefined(_spawn_datakey))
{
    _DIR_DATA = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Direction"), _DIR_DATA);
}
hspd_dir_spawn = bit_dir(_DIR_DATA & 3);
hspd_dir = hspd_dir_spawn;
vspd_dir_spawn = bit_dir(_DIR_DATA & 12);
vspd_dir = vspd_dir_spawn;
mp_drain_counter = 0;
stab_changed_dir = 0;
SPEED1 = 16;
SPEED2 = 32;
if (ver & VER_BIT_FAST)
{
    spdBase = SPEED2;
}
else
{
    spdBase = SPEED1;
}
if (is_dormant)
{
    hspd = 0;
    vspd = 0;
}
else
{
    hspd = (spdBase * hspd_dir) & 255;
    vspd = (spdBase * vspd_dir) & 255;
}
if (ver & VER_BIT_CLNG)
{
    Bubble_cling_init(_DIR_DATA);
}
if (g.area_name == "_PalcG_")
{
    if (ver == 1 || ver == 2 || ver == 4 || ver == 6 || ver == 16 || ver == 18 || ver == 32 || ver == 34)
    {
        GO_init_palidx(global.PI_MOB_BLU);
        HP_IDX = 31;
        hp = ds_list_find_value(g.dl_HP, HP_IDX);
        ATTACK_LEVEL = 4;
        attack_level = ATTACK_LEVEL;
    }
}
CS_OFF_IDX_DORM = 12;
if (is_dormant)
{
    cs_off_idx = CS_OFF_IDX_DORM;
    react_sword = 0;
    react_proj = 0;
    react_thunder = 0;
    xp_drain = 0;
    vspd_grav = 1;
}
