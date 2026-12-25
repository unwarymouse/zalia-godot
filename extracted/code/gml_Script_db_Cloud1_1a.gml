var _idx = argument0;
var _x = argument1;
var _y = argument2;
var _str = "cloud" + string(_idx + 1) + ":  ";
_str += "_x ";
if (abs(_x) < 256)
{
    _str += "  ";
}
if (_x < 0)
{
    _str += "-";
}
else
{
    _str += " ";
}
_str += "$";
_str += (hex_str(abs(_x)) + ", ");
_str += "  ";
_str += "dg_cloud[#_j,0] ";
if (abs(ds_grid_get(dg_cloud, _idx, 0)) < 256)
{
    _str += "  ";
}
if (ds_grid_get(dg_cloud, _idx, 0) < 0)
{
    _str += "-";
}
else
{
    _str += " ";
}
_str += "$";
_str += (hex_str(abs(ds_grid_get(dg_cloud, _idx, 0))) + ", ");
_str += "  ";
_str += "dg_cloud[#_j,7]  ";
if (abs(ds_grid_get(dg_cloud, _idx, 7)) < 256)
{
    _str += "  ";
}
_str += " ";
_str += "$";
_str += (hex_str(ds_grid_get(dg_cloud, _idx, 7)) + ", ");
_str += "  ";
_str += ("_y  $" + hex_str(_y));
sdm(_str);
