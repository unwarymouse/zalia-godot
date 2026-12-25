DRAW_YOFF = 0;
switch (1)
{
    case 1:
        SPR_A = 575;
        SPR_B = SPR_A;
        SPR_C = SPR_A;
        break;
    case 2:
        SPR_A = 577;
        SPR_B = 578;
        SPR_C = 579;
        break;
    case 3:
        SPR_A = 573;
        SPR_B = 573;
        SPR_C = 574;
        break;
    case 4:
        SPR_A = 575;
        SPR_B = 575;
        SPR_C = 576;
        break;
}
if (!is_undefined(dk_spawn))
{
    var _DATAKEY = "_Skull";
    for (var _i = 1; _i < 16; _i++)
    {
        var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i));
        if (!is_undefined(_val) && is_string(_val) && string_pos(_DATAKEY, _val))
        {
            SPR_A = 585;
            SPR_B = SPR_A;
            SPR_C = SPR_A;
            break;
        }
    }
}
ds_list_add(dl_sprites, SPR_B);
ds_list_add(dl_sprites, SPR_C);
GO_init_palidx(global.PI_MOB_BLU);
facing_dir = 1;
switch (g.area_name)
{
    case "_PalcF_":
        ATTACK_LEVEL = 6;
        attack_level = ATTACK_LEVEL;
        break;
    case "_PalcG_":
        ATTACK_LEVEL = 6;
        attack_level = ATTACK_LEVEL;
        break;
}
Idle_DURATION1 = 64;
if (!is_undefined(dk_spawn))
{
    Idle_DURATION1 = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Duration"), Idle_DURATION1);
}
Idle_DURATION1 = max(Idle_DURATION1, 1);
Idle_timer = Idle_DURATION1;
var _DIRECTION = 4;
if (!is_undefined(dk_spawn))
{
    _DIRECTION = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Direction"), _DIRECTION);
}
_DIRECTION = clamp(_DIRECTION, 1, 12);
if ((_DIRECTION & 3) == 3 || (_DIRECTION & 12) == 12)
{
    if (_DIRECTION & 3)
    {
        _DIRECTION = 1 << (x > global.pc.x);
    }
    else
    {
        _DIRECTION = 4 << (y > global.pc.y);
    }
}
SPEED1 = 32;
if (!is_undefined(dk_spawn))
{
    SPEED1 = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Speed"), SPEED1);
}
SPEED1 = clamp(SPEED1, 1, 127);
speed1 = (SPEED1 * sign_(_DIRECTION & 5)) & 255;
hspd = 0;
vspd = 0;
if (_DIRECTION & 3)
{
    hspd = speed1;
}
else
{
    vspd = speed1;
}
