if (isVal(g.area_name, "_PalcC_", "_PalcD_", "_PalcF_"))
{
    ds_list_set(dl_sprites, 3, 241);
    ds_list_set(dl_sprites, 2, 240);
    ds_list_set(dl_sprites, 1, 239);
    ds_list_set(dl_sprites, 0, 238);
}
else
{
    ds_list_set(dl_sprites, 3, 254);
    ds_list_set(dl_sprites, 2, 253);
    ds_list_set(dl_sprites, 1, 252);
    ds_list_set(dl_sprites, 0, 251);
}
dl_legs_sprites = ds_list_create();
ds_list_add(dl_legs_sprites, 255);
ds_list_add(dl_legs_sprites, 256);
ds_list_add(dl_legs_sprites, 257);
ds_list_add(dl_legs_sprites, 258);
Legs_sprite = ds_list_find_value(dl_legs_sprites, 0);
Arm_sprite = 0;
Arm_xoff = 16;
Arm_yoff = 0;
VSPD_GRAV = 2;
vspd_grav = VSPD_GRAV;
hasDroppedFromSpawn = 0;
if (g.mod_STALFOS_CHAIN)
{
    can_draw_chain = 1;
    var _val = (spawn_yt >> 8) << 5;
    CEILING_Y = find_row_solid(3, x >> 3, spawn_yt >> 3, -1, 0, _val);
    CEILING_Y += (CEILING_Y != _val);
    CEILING_Y = CEILING_Y << 3;
    CHAIN_SPR = 572;
    CHAIN_SPR_H = sprite_get_height(CHAIN_SPR);
    var _val1 = spawn_yt - CEILING_Y;
    var _val2 = CHAIN_SPR_H + 1;
    CHAIN_COUNT = _val1 div _val2;
    CHAIN_COUNT++;
    spawn_yt = CEILING_Y + (_val2 * (CHAIN_COUNT - 1)) + 3;
}
ShieldHB_IDX_LOW = 1;
ShieldHB_IDX_HGH = 2;
ShieldHB_IDX = ShieldHB_IDX_HGH;
ShieldHB_idx = ShieldHB_IDX;
SwordHB_XOFF = 16 + g.HB_ADJ_X;
SwordHB_YOFF = 9 + g.HB_ADJ_Y;
SwordHB_W = 14 + g.HB_ADJ_W;
SwordHB_H = 1 + g.HB_ADJ_H;
SwordHB_xoff = SwordHB_XOFF * facing_dir;
SwordHB_yoff = SwordHB_YOFF;
SwordHB_w = SwordHB_W;
SwordHB_h = SwordHB_H;
