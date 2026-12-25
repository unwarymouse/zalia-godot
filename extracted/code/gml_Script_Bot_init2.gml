init_vars_Bot();
SPR_NORM = 105;
SPR_SQSH = 106;
SPR_BALL = 107;
SPR_EYE1 = 114;
SPR_EYE2 = 115;
spr_eyes = 0;
eyes_yoff = 0;
mouth_state = 0;
mouth_yoff = 0;
mouth_color = 0;
GROUND_Y = ((spawn_yt + hh) >> 3) << 3;
GROUND_Y = get_ground_y(x, spawn_yt, 1, GROUND_Y, 3);
switch (ver)
{
    case 1:
        GO_init_palidx(global.PI_MOB_BLU);
        abilities |= 2;
        abilities |= 8;
        break;
    case 2:
        GO_init_palidx(global.PI_MOB_RED);
        abilities |= 2;
        abilities |= 4;
        break;
    case 3:
        break;
    case 4:
        GO_init_palidx(global.PI_MOB_PUR);
        abilities |= 2;
        abilities |= 4;
        break;
}
if (object_index == Bot_A && ver == 2)
{
    ver2_inst = 0;
    var _dl_uIdx = ds_list_create();
    with (Bot_A)
    {
        if (ver == 2 && state)
        {
            ds_list_add(_dl_uIdx, update_idx);
        }
    }
    ds_list_sort(_dl_uIdx, 1);
    ver2_inst = ds_list_find_index(_dl_uIdx, update_idx);
    ds_list_destroy(_dl_uIdx);
    _dl_uIdx = undefined;
}
switch (ver)
{
    case 1:
        switch (g.area_name)
        {
            case "_WestA_":
                ATTACK_LEVEL = 1;
                attack_level = ATTACK_LEVEL;
                break;
            case "_PalcG_":
                ATTACK_LEVEL = 4;
                attack_level = ATTACK_LEVEL;
                break;
            case "_TownA_":
                ATTACK_LEVEL = 1;
                attack_level = ATTACK_LEVEL;
                break;
        }
        switch (g.area_name)
        {
            case "_WestA_":
                HP_IDX = 3;
                hp = ds_list_find_value(g.dl_HP, HP_IDX);
                break;
            case "_PalcG_":
                HP_IDX = 17;
                hp = ds_list_find_value(g.dl_HP, HP_IDX);
                break;
            case "_TownA_":
                HP_IDX = 3;
                hp = ds_list_find_value(g.dl_HP, HP_IDX);
                break;
        }
        switch (g.area_name)
        {
            case "_PalcG_":
                XP_IDX = 10;
                xp = ds_list_find_value(g.dl_XP, XP_IDX);
                break;
        }
        switch (g.area_name)
        {
            case "_TownA_":
                DROP_BITS = 0;
                drop_bits = DROP_BITS;
                break;
        }
        break;
    case 2:
        switch (g.area_name)
        {
            case "_EastA_":
                HP_IDX = 4;
                hp = ds_list_find_value(g.dl_HP, HP_IDX);
                break;
        }
        break;
}
