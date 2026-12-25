if (is_undefined(pal_rm_def))
{
    exit;
}
if (pal_rm_new == pal_rm_curr)
{
    if (!global.palette_image_IS_SURFACE || surface_exists(global.palette_image))
    {
        exit;
    }
}
if (is_undefined(pal_rm_new) || pal_rm_new == "")
{
    pal_rm_new = pal_rm_DEFAULT;
}
pal_rm_curr = pal_rm_new;
var _W = string_length(pal_rm_curr) div global.PAL_CHAR_PER_PAL;
var _SURF = surface_create(_W, global.COLORS_PER_PALETTE);
surface_set_target(_SURF);
draw_clear_alpha(c_black, 0);
for (var _i = 0; _i < _W; _i++)
{
    for (var _j = 0; _j < global.COLORS_PER_PALETTE; _j++)
    {
        var _idx = global.COLORS_PER_PALETTE * _i;
        _idx += _j;
        _idx *= global.PAL_CHAR_PER_COLOR;
        var _val = string_copy(pal_rm_curr, _idx + 1, global.PAL_CHAR_PER_COLOR);
        _val = str_hex(_val);
        var _color = _val;
        draw_point_colour(_i, _j, _color);
    }
}
if (global.palette_image_IS_SURFACE)
{
    if (surface_exists(global.palette_image))
    {
        surface_free(global.palette_image);
    }
    global.palette_image = surface_create(_W, global.COLORS_PER_PALETTE);
    surface_copy(global.palette_image, 0, 0, _SURF);
    global.palette_image_w = surface_get_width(global.palette_image);
    global.palette_image_h = surface_get_height(global.palette_image);
}
else
{
    if (sprite_exists(global.palette_image))
    {
        sprite_delete(global.palette_image);
    }
    global.palette_image = sprite_create_from_surface(_SURF, 0, 0, _W, global.COLORS_PER_PALETTE, false, false, 0, 0);
    global.palette_image_w = sprite_get_width(global.palette_image);
    global.palette_image_h = sprite_get_height(global.palette_image);
}
surface_reset_target();
surface_free(_SURF);
