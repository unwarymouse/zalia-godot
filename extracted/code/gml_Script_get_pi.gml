var _palette_idx = argument[0];
if (argument_count > 1 && argument[1] % 6)
{
    _palette_idx = p.PI_PERMUT_BASE + (_palette_idx * 6);
    _palette_idx += (argument[1] % 6);
}
return min(_palette_idx, global.palette_image_w - 1);
