var _arg = 0;
var _XL = argument[_arg++];
var _YT = argument[_arg++];
var _VER = argument[_arg++];
var _INIT = argument[_arg++];
var _inst = -4;
var _i = ds_list_size(g.dl_niao) - 1;
while (_i >= 0)
{
    if (!is_undefined(ds_list_find_value(g.dl_niao, _i)))
    {
        if (ds_list_find_value(g.dl_niao, _i) == -4 || (ds_list_find_value(g.dl_niao, _i) && instance_exists(ds_list_find_value(g.dl_niao, _i)) && ds_list_find_value(g.dl_niao, _i).state == 0))
        {
            _inst = NIAO_create(_XL, _YT, _VER, _INIT);
            if (ds_list_find_value(g.dl_niao, _i) != -4)
            {
                instance_destroy(ds_list_find_value(g.dl_niao, _i));
            }
            ds_list_set(g.dl_niao, _i, _inst);
            break;
        }
    }
    _i--;
}
return _inst;
