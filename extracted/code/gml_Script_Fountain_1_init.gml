scr_draw = 1341;
Water_SPR1 = 569;
Water_SPR2 = 570;
GO_sprite_init(Water_SPR1);
ANIM_SPEED = 8;
var _TSRC1 = 243;
var _DEPTH_ADD = 3;
var _DEPTH = tile_find_depth_by_tsrc((xl >> 3) + 1, yt >> 3, 7, _TSRC1);
if (_DEPTH == -1)
{
    _DEPTH = 176;
}
GO_depth_init(_DEPTH + _DEPTH_ADD);
var _pi_base = global.PI_BGR3;
var _pi_permut = 0;
if (!is_undefined(dk_spawn))
{
    if (val(ds_map_find_value(g.dm_rm, dk_spawn + "_pal_idx")))
    {
        _pi_base = ds_map_find_value(g.dm_rm, dk_spawn + "_pal_idx");
    }
    if (!is_undefined(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "01")))
    {
        _pi_permut = ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "01");
    }
    if (!is_undefined(ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "02")))
    {
        depth = ds_map_find_value(g.dm_rm, dk_spawn + "_Data" + "02");
        GO_depth_init(depth + _DEPTH_ADD);
    }
}
switch (_pi_permut)
{
    default:
        PALIDX = _pi_base;
        break;
    case 1:
        PALIDX = add_pi_permut(_pi_base, "WBRGYKMC", "Fountain");
        break;
    case 2:
        PALIDX = add_pi_permut(_pi_base, "RWBGMYKC", "Fountain");
        break;
    case 3:
        PALIDX = add_pi_permut(_pi_base, "RBWGMKYC", "Fountain");
        break;
    case 4:
        PALIDX = add_pi_permut(_pi_base, "BWRGKYMC", "Fountain");
        break;
    case 5:
        PALIDX = add_pi_permut(_pi_base, "BRWGKMYC", "Fountain");
        break;
}
GO_init_palidx(_pi_base);
palidx_permut = _pi_permut;
can_draw_self = 1;
if (g.town_name == "_Nabooru" && !quest_is_complete("_Nabooru_Spell"))
{
    can_draw_self = 0;
}
