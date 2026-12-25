var _pi = global.PI_PC1;
if (g.game_end_state)
{
    if (pc_is_cucco())
    {
        _pi = global.PI_CUCCO1;
    }
    else
    {
        _pi = global.PI_PC1;
    }
}
else if (g.FallScene_timer)
{
    if (pc_is_cucco())
    {
        _pi = global.PI_CUCCO1;
    }
    else
    {
        _pi = global.PI_PC1;
    }
    _pi += (sign(f.items & 8192) + sign(g.spells_active & 1));
    if (!(g.FallScene_timer & 7))
    {
        sdm("update_Pallete_1a(). g.FallScene_timer=$" + hex_str(g.FallScene_timer) + ", _pi==global.PI_PC1 = " + string(_pi == global.PI_PC1));
    }
}
else if (SpellFlash_PC_timer)
{
    var _idx = (SpellFlash_PC_timer - 1) & 3;
    if (pc_is_cucco())
    {
        _pi = ds_grid_get(dg_PI_SEQ, 5, _idx);
    }
    else
    {
        _pi = ds_grid_get(dg_PI_SEQ, 4, _idx);
    }
}
else if (global.pc.Disguise_enabled)
{
    if (pc_is_cucco())
    {
        _pi = global.PI_DISGUISE_CUCCO;
    }
    else
    {
        _pi = global.PI_DISGUISE_PC;
    }
}
else
{
    if (pc_is_cucco())
    {
        _pi = global.PI_CUCCO1;
    }
    else
    {
        _pi = global.PI_PC1;
    }
    _pi += (sign(f.items & 8192) + sign(g.spells_active & 1));
}
ds_grid_set(dg_PI_SEQ, 0, 0, _pi);
var _color = global.BackgroundColor_scene;
if (g.all_bg_black_only)
{
    _color = p.C_BLK1;
}
else if (Flash_Bgr_timer || Flash_Bgr_timer2)
{
    if (Flash_Bgr_timer2)
    {
        _color = C_RED3;
    }
    else if (BackgroundFlash_setting == 1)
    {
        _color = ds_grid_get(dg_color_seq, 0, (Flash_Bgr_timer - 1) & 3);
    }
    else if (BackgroundFlash_setting)
    {
        _color = ds_list_find_value(dl_BackgroundFlash_COLORS, BackgroundFlash_setting);
    }
}
set_background_color(_color);
if (Flash_Pal_timer)
{
    Flash_Pal_timer--;
}
if (Flash_Bgr_timer)
{
    Flash_Bgr_timer--;
}
if (Flash_Bgr_timer2)
{
    Flash_Bgr_timer2--;
}
if (SpellFlash_PC_timer)
{
    SpellFlash_PC_timer--;
}
if (SpellFlash_GOB_timer)
{
    SpellFlash_GOB_timer--;
}
if (SpellReady_flash_timer)
{
    SpellReady_flash_timer--;
}
update_rm_brightness();
