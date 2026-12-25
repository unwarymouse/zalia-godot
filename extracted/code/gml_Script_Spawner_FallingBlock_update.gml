if (!is_active || !ocsH1(id) || g.counter1 & 15)
{
    exit;
}
var _SPAWNED_MAX = SPAWNED_MAX;
if (ver == 1)
{
    _SPAWNED_MAX = SPAWNED_MAX - instance_number(GameObjectB);
    _SPAWNED_MAX = max(4, _SPAWNED_MAX);
}
else
{
    _SPAWNED_MAX = SPAWNED_MAX - 1;
}
var _count = 0;
with (SPAWN_OBJ)
{
    _count += (state != 0);
}
if (_count >= _SPAWNED_MAX)
{
    exit;
}
var _Y1 = ((viewYT() + 24) >> 4) << 4;
var _Y2 = viewYT() - 16;
for (var _i = 0; _i < _SPAWNED_MAX; _i++)
{
    if (ver == 2 && irandom(15) < 6)
    {
        continue;
    }
    var _x;
    if (ver == 1)
    {
        _x = ds_list_find_value(g.dl_RandomOG, 1 + _i) & 240;
        _x -= (256 - (CLMS << 4));
        if (_x < 0)
        {
            continue;
        }
    }
    else
    {
        _x = irandom(CLMS - 1) << 4;
    }
    if ((_x >> 3) < 0 || (_x >> 3) > (global.dg_solid_w - 1))
    {
        continue;
    }
    _x += GRID_XL;
    var _c1 = ds_grid_get(global.dg_solid, _x >> 3, _Y1 >> 3);
    if (!_c1)
    {
        _c1 = ds_grid_get(global.dg_solid, _x >> 3, (_Y1 >> 3) + 2) && collideRect(_x, _Y2, 16, 48, SPAWN_OBJ);
    }
    if (_c1)
    {
        continue;
    }
    var _y = _Y2;
    with (GameObject_create(_x, _y - 1, SPAWN_OBJ, 1))
    {
        is_from_spawner = 1;
        vspd = 16;
        counter = 0;
    }
    break;
}
