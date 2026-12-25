var _arg = 0;
ds_grid_resize(dg_menu, ++dg_menu_idx + 1, ds_grid_height(dg_menu));
if (argument_count > _arg)
{
    ds_grid_set(dg_menu, dg_menu_idx, 0, argument[_arg++]);
}
if (argument_count > _arg)
{
    ds_grid_set(dg_menu, dg_menu_idx, 1, argument[_arg++]);
}
if (argument_count > _arg)
{
    ds_grid_set(dg_menu, dg_menu_idx, 2, argument[_arg++]);
}
else
{
    ds_grid_set(dg_menu, dg_menu_idx, 2, "...");
}
var _VALUE_TYPE = 0;
if (argument_count > _arg)
{
    _VALUE_TYPE = argument[_arg++];
}
if (argument_count > _arg)
{
    ds_grid_set(dg_menu, dg_menu_idx, 5, argument[_arg++]);
}
else
{
    ds_grid_set(dg_menu, dg_menu_idx, 5, 1);
}
if (argument_count > _arg)
{
    ds_grid_set(dg_menu, dg_menu_idx, 6, argument[_arg++]);
}
else
{
    ds_grid_set(dg_menu, dg_menu_idx, 6, min(0, ds_grid_get(dg_menu, dg_menu_idx, 5)));
}
if (argument_count > _arg)
{
    ds_grid_set(dg_menu, dg_menu_idx, 7, argument[_arg++]);
}
else
{
    ds_grid_set(dg_menu, dg_menu_idx, 7, max(ds_grid_get(dg_menu, dg_menu_idx, 5), 1));
}
ds_grid_set(dg_menu, dg_menu_idx, 8, ds_grid_get(dg_menu, dg_menu_idx, 5));
if (argument_count > _arg)
{
    ds_grid_set(dg_menu, dg_menu_idx, 4, argument[_arg++] > 0);
}
else
{
    ds_grid_set(dg_menu, dg_menu_idx, 4, 1);
}
if (argument_count > _arg)
{
    ds_grid_set(dg_menu, dg_menu_idx, 3, argument[_arg++]);
}
else
{
    ds_grid_set(dg_menu, dg_menu_idx, 3, Font1_SPRITE);
}
switch (_VALUE_TYPE)
{
    default:
        ds_grid_set(dg_menu, dg_menu_idx, 10, -1);
        break;
    case 1:
        ds_grid_set(dg_menu, dg_menu_idx, 10, string_repeat("YES", ds_grid_get(dg_menu, dg_menu_idx, 5) > 0) + string_repeat("NO", ds_grid_get(dg_menu, dg_menu_idx, 5) <= 0));
        break;
    case 2:
        ds_grid_set(dg_menu, dg_menu_idx, 10, string_format(ds_grid_get(dg_menu, dg_menu_idx, 5), 1, 4));
        break;
}
ds_grid_set(dg_menu, dg_menu_idx, 11, PI_MENU1);
