var _OBJ = argument0;
var _VER = argument1;
var _C1 = object_index == SpGrA;
var _X = viewXC();
if (_C1)
{
    _X += (viewW_() * sign_(rand() & 1));
}
else
{
    _X += (88 * sign_(rand() & 1));
}
_X -= 8;
_X += _C1;
var _Y = viewYT() - 16;
with (GameObject_create(_X, _Y, _OBJ, _VER))
{
    HP_IDX = 3;
    hp = ds_list_find_value(g.dl_HP, HP_IDX);
    hspd = 0;
    vspd = 32;
    facing_dir = dir_to_pc(id);
    return id;
}
