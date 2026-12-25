var _direction = 0;
if (is_exiting_rm())
{
    _direction = g.exit_leave.exit_type & g.FallScene_BITS;
}
else if (is_exiting_ow())
{
    _direction = val(ds_map_find_value(global.OVERWORLD.dm, hex_str(global.OVERWORLD.exit_owrc) + "_CutScene"));
}
if (is_string(_direction))
{
    _direction = val(ds_map_find_value(g.dm_cut_scene, _direction + "_ID"));
}
_direction = (_direction >> g.FallScene_BITS_SHIFT) & 255;
return bit1st(_direction & 12) | bit1st(_direction & 3);
