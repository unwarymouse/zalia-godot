var _ROWS = global.dg_solid_h;
var _arg = 0;
var _search_CLM = clamp(argument[_arg++] >> 3, 0, max(0, global.dg_solid_w - 1));
var _search_row = clamp(argument[_arg++] >> 3, 0, max(0, _ROWS - 1));
var _SEARCH_DIR = sign_(argument[_arg++]);
var _DEFAULT = (viewYC() >> 3) << 3;
if (argument_count > _arg)
{
    _DEFAULT = clamp(argument[_arg++] >> 3, 0, max(0, _ROWS - 1)) << 3;
}
if (!_ROWS)
{
    return _DEFAULT;
}
var _SOLID_BITS = 1;
if (argument_count > _arg && argument[_arg++])
{
    _SOLID_BITS = max(1, argument[_arg - 1]);
}
var _is_in_solid = (ds_grid_get(global.dg_solid, _search_CLM, _search_row) & 255) != 0;
for (var _i = 0; _i < _ROWS; _i++)
{
    _search_row += _SEARCH_DIR;
    if (_search_row < 0 || _search_row >= _ROWS)
    {
        return _DEFAULT;
    }
    _val = ds_grid_get(global.dg_solid, _search_CLM, _search_row) & 255;
    _val &= _SOLID_BITS;
    if ((_val && !_is_in_solid) || (!_val && _is_in_solid))
    {
        if ((_SEARCH_DIR && !_is_in_solid) || (!_SEARCH_DIR && _is_in_solid))
        {
            return (_search_row + !_SEARCH_DIR) << 3;
        }
        else
        {
            _is_in_solid = _val != 0;
            _i = 0;
            continue;
        }
    }
}
return _DEFAULT;
