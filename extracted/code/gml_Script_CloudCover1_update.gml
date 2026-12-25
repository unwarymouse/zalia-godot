for (var _i = 0; _i < CloudLayers_COUNT; _i++)
{
    var _x0 = ds_grid_get(dg_CloudLayers, _i, 0);
    var _x = ds_grid_get(dg_CloudLayers, _i, 2);
    var _dir = ds_grid_get(dg_CloudLayers, _i, 4);
    var _speed0 = ds_grid_get(dg_CloudLayers, _i, 5);
    var _speed = ds_grid_get(dg_CloudLayers, _i, 6);
    _speed += _speed0;
    _x += ((_speed >> 4) * _dir);
    _speed &= 15;
    var _dist = abs(_x0 - _x) % CloudSpr1_W;
    _x = _x0 + (_dist * _dir);
    ds_grid_set(dg_CloudLayers, _i, 2, _x);
    ds_grid_set(dg_CloudLayers, _i, 6, _speed);
}
