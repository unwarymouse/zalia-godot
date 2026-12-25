var _OBJ_NAME = object_get_name(object_index);
TYPE = string_char_at(_OBJ_NAME, string_length(_OBJ_NAME));
can_draw_self_exception = 1;
exit_dirs = 0;
BODY_SPR = 545;
BODY_SPR_YOFF = ((sprite_get_height(spr_Placement_16x32) + 16) >> 1) - 4;
CHAIN_SPR = 547;
CHAIN_CNT = ((sprite_get_height(spr_Placement_16x32) + 16) >> 3) - 1;
chain_yoff_1 = 0;
chain_yoff_2 = 0;
CHAIN_TIMING = 2;
GEAR_SPR = 548;
HSPD = 24;
VSPD = 24;
hspd1 = HSPD;
vspd1 = VSPD;
pc_xoff = 0;
var _LOCK_BITS1 = 194;
switch (TYPE)
{
    case "A":
        pc_lock_bits = _LOCK_BITS1;
        break;
    case "B":
        pc_lock_bits = _LOCK_BITS1 | 1;
        break;
}
