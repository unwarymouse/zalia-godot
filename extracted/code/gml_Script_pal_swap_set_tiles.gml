if (!global.use_pal_swap || !argument[1] || argument[1] >= global.palette_image_w)
{
    exit;
}
if (global.palette_image_IS_SURFACE)
{
    if (!surface_exists(argument[0]))
    {
        exit;
    }
}
else if (!sprite_exists(argument[0]))
{
    exit;
}
var _PALETTE_IMAGE = argument[0];
var _PALETTE_INDEX = argument[1];
argument[2]++;
argument[3]--;
var _LOW = max(argument[2], argument[3]);
var _HIGH = min(argument[2], argument[3]);
var _start_exists = 0;
with (TileSwapperStart)
{
    if (depth == _LOW)
    {
        _start_exists = 1;
        active = 1;
        pal_sprite = _PALETTE_IMAGE;
        pal_index = _PALETTE_INDEX;
        pal_is_surface = global.palette_image_IS_SURFACE;
    }
}
if (!_start_exists)
{
    with (instance_create(0, 0, TileSwapperStart))
    {
        active = 1;
        depth = _LOW;
        pal_sprite = _PALETTE_IMAGE;
        pal_index = _PALETTE_INDEX;
        pal_is_surface = global.palette_image_IS_SURFACE;
    }
}
var _end_exists = 0;
with (TileSwapperEnd)
{
    if (depth == _HIGH)
    {
        _end_exists = 1;
        active = 1;
    }
}
if (!_end_exists)
{
    with (instance_create(0, 0, TileSwapperEnd))
    {
        active = 1;
        depth = _HIGH;
    }
}
