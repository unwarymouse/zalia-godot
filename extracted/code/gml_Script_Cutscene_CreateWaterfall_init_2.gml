scr_step = 1294;
depth = Waterfall_DRAW_DEPTH;
spawn_xl = 360;
spawn_yt = ((g.rm_rows - 32) + 16) << 3;
set_xlyt(id, spawn_xl, spawn_yt);
if (quest_is_complete("_Nabooru_Spell"))
{
    tile_layer_delete(Block_DEPTH);
    tile_layer_show(Waterfall_DEPTH);
    tile_layer_shift(AquiferWater_DEPTH, 0, -AquiferWater_yoff_MAX);
    g.pc_lock = 0;
    instance_destroy();
    exit;
}
else
{
    GameObject_create(LockedDoor_XL, LockedDoor_YT, 198, 3);
}
