can_draw_self = 1;
xScale_L = facing_dir;
xScale_R = facing_dir;
palIdx_L = palidx_def;
palIdx_R = palidx_def;
if (isProjSprAdjFrame())
{
    xScale_L *= -1;
    palIdx_L = global.PI_PC1;
}
spr_L = ds_list_find_value(dl_sprites, facing_dir == 1);
spr_R = ds_list_find_value(dl_sprites, facing_dir != 1);
