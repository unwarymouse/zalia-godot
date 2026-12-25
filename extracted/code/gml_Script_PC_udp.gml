can_draw_self = 1;
Draw_can_rando1 = g._YwY_ || global.SloofLirpa_ENABLED;
Draw_can_rando2 = Draw_can_rando1;
if (Draw_can_rando2)
{
    Draw_behavior = ds_list_find_value(dl_UwU_, behavior);
}
else
{
    Draw_behavior = behavior;
    if (Disguise_enabled && ds_list_find_index(Disguise_dl_behaviors, Draw_behavior) == -1)
    {
        Draw_behavior = behavior_CROUCH;
    }
}
draw_xoff = 0;
if (ogr && Draw_behavior == behavior_CROUCH)
{
    draw_yoff = -4;
}
else
{
    draw_yoff = 0;
}
if (is_cucco)
{
    PC_udp_cucco();
    Cucco_sprite_is_whole = Disguise_enabled || Draw_behavior == behavior_DAMAGE;
    Cucco_legs_draw_first = Cucco_sprite_body == Cucco_SPRITE_BODY4 || Cucco_sprite_body == Cucco_SPRITE_BODY5;
}
else if (is_fairy)
{
    fairy_sprite = ds_list_find_value(g.dl_Fairy_SPRITES, sign(g.counter1 & 4));
}
else
{
    GO_set_sprite(id, 533);
    palidx = palidx_def;
    if (Draw_behavior == behavior_HOLD_ITEM1 || Draw_behavior == behavior_HOLD_ITEM2 || Draw_behavior == behavior_HOLD_ITEM3 || Draw_behavior == behavior_HOLD_ITEM4 || Draw_behavior == behavior_HOLD_ITEM5)
    {
        HoldItem_x_scale = HoldItem_X_SCALE;
    }
}
if (stun_timer)
{
    palidx = ds_grid_get(p.dg_PI_SEQ, is_cucco, (stun_timer >> 1) & 3);
}
else if (is_cucco)
{
    palidx = ds_grid_get(p.dg_PI_SEQ, 0, 0);
}
else if (is_fairy)
{
    palidx = ds_grid_get(p.dg_PI_SEQ, 0, 1);
}
else
{
    palidx = ds_grid_get(p.dg_PI_SEQ, 0, 0);
}
var _c1 = stun_timer || p.SpellFlash_PC_timer;
var _c2 = rm_pal_qual_lit();
var _c3 = _c1 || _c2;
if (!_c3)
{
    palidx += p.PI_DRK1;
}
palidx_permut = 0;
Draw_palidx = palidx;
if (state == state_DROWN)
{
    depth = max(depth, DrownLiquid_depth + 1);
}
else if (pipe_sink_timer)
{
    depth = g.TILE_DEPTH_MAX_BACK + 1;
}
else
{
    depth = depth_def;
}
update_draw_xy();
if (state == state_RESCUE)
{
    RescueFairy_sprite = ds_list_find_value(g.dl_Fairy_SPRITES, sign(g.counter1 & 4));
}
else if (!(f.items & 256) || (state == state_DROWN && !f.hp) || (state != state_DROWN && !iframes_timer))
{
    RescueFairy_sprite = 0;
}
else if (RescueFairy_sprite)
{
    RescueFairy_sprite = ds_list_find_value(g.dl_Fairy_SPRITES, sign(g.counter1 & 4));
}
_c1 = !is_cucco && (is_fairy || (control & control_DRAW1 && hspd));
if (RescueFairy_sprite || _c1)
{
    var _YOFF = get_fairy_yoff(3 + !is_fairy);
    if (_c1)
    {
        draw_yoff = _YOFF;
    }
    if (RescueFairy_sprite)
    {
        RescueFairy_draw_x = drawX;
        RescueFairy_draw_y = drawY - hh_ - (sprite_get_height(RescueFairy_sprite) >> 1);
        RescueFairy_draw_y += (_YOFF + y_change + draw_yoff);
        RescueFairy_draw_y += 8;
    }
}
Shadow_can_draw = 0;
Shadow_xoff = 8;
with (Boss)
{
    if (state == state_EXPLODE && timer < g.BOSS_DEATH_FLASH_CUE)
    {
        facing_dir = dir_to_pc_(id);
        other.Shadow_can_draw = other.can_draw_self && g.counter1 & 1;
        other.Shadow_xoff *= facing_dir;
        break;
    }
}
if (is_fairy)
{
    Draw_surface_w = sprite_get_width(fairy_sprite);
    Draw_surface_h = sprite_get_height(fairy_sprite);
}
else if (is_cucco)
{
    Draw_surface_w = sprite_get_width(Cucco_sprite_body);
    Draw_surface_h = sprite_get_height(Cucco_sprite_body);
}
else
{
    Draw_surface_w = Spritesheet_W;
    Draw_surface_h = Spritesheet_H;
}
Draw_surface_size = max(Draw_surface_w, Draw_surface_h);
if (HoldItem_timer || Draw_behavior == behavior_HOLD_ITEM1 || Draw_behavior == behavior_HOLD_ITEM2 || Draw_behavior == behavior_HOLD_ITEM3 || Draw_behavior == behavior_HOLD_ITEM4 || Draw_behavior == behavior_HOLD_ITEM5)
{
    Draw_xscale1 = HoldItem_x_scale;
}
else
{
    Draw_xscale1 = xScale;
}
Draw_yscale1 = yScale;
if (Draw_can_rando1)
{
    Draw_xscale2 = ds_grid_get(dg_UwU_, Draw_behavior, 0);
    Draw_yscale2 = ds_grid_get(dg_UwU_, Draw_behavior, 1);
}
else
{
    Draw_xscale2 = 1;
    Draw_yscale2 = 1;
}
if (is_cucco)
{
    Draw_rotation1 = PC_draw_get_cucco_rot(Draw_xscale1);
}
else
{
    Draw_rotation1 = 0;
}
if (Draw_can_rando2)
{
    Draw_rotation2 = ds_grid_get(dg_UwU_, Draw_behavior, 4);
}
else
{
    Draw_rotation2 = 0;
}
Draw_surface_xl = drawX - (Draw_surface_size >> 1);
Draw_surface_yt = drawY - (Draw_surface_size >> 1);
if (Draw_can_rando1 || Draw_can_rando2)
{
    var _val = 0;
    if (Draw_can_rando1)
    {
        if (!Draw_xscale2 && !Draw_yscale2)
        {
            _val = 2;
        }
        else if (!Draw_xscale2)
        {
            _val = 3;
        }
        else if (!Draw_yscale2)
        {
            _val = 1;
        }
    }
    if (Draw_can_rando2 && Draw_rotation2)
    {
        _val += (Draw_rotation2 div 90);
        _val = _val % 4;
    }
    switch (_val)
    {
        case 1:
            Draw_surface_yt += Draw_surface_size;
            break;
        case 2:
            Draw_surface_xl += Draw_surface_size;
            Draw_surface_yt += Draw_surface_size;
            break;
        case 3:
            Draw_surface_xl += Draw_surface_size;
            break;
    }
}
var _idx = val(ds_map_find_value(dm_skins, "_Current_Idx"));
var _datakey = val(ds_map_find_value(dm_skins, hex_str(_idx) + "_Datakey"), "undefined");
Skin_image = val(ds_map_find_value(dm_skins, _datakey + "_Sprite"), PCSkin_DEFAULT_SPRITE);
