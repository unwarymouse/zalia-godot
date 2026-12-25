Bubble_cling_update_2a();
var _I2 = ds_grid_width(dg_cling) - 4;
var _I3 = ds_grid_height(dg_cling) - 2;
ds_grid_set(dg_cling, 0, 1, ds_grid_get(dg_cling, 0, 0));
var _MOVE_DIR = byte_bit_dir(hspd, vspd);
var _IDX = bitNum(_MOVE_DIR) - 1;
if (ds_grid_get(dg_cling, _I2 + _IDX, 0))
{
    var _idx3 = 0;
    if (_IDX < 2)
    {
        _idx3 = 2;
    }
    _idx3 += _I2;
    var _NEW_DIR = -sign_(ds_grid_get(dg_cling, _idx3, 0));
    if (!ds_grid_get(dg_cling, _idx3, 0) && !ds_grid_get(dg_cling, _idx3 + 1, 0))
    {
        _NEW_DIR = sign_(irandom(1));
    }
    _idx3 = 1 + sign(_MOVE_DIR & 12);
    var _OFF = -(ds_grid_get(dg_cling, _I2 + _IDX, _idx3) & 7);
    if (_MOVE_DIR & 10)
    {
        _OFF = 7 + _OFF;
    }
    var _X_OFF = _OFF;
    var _Y_OFF = _OFF;
    if (_MOVE_DIR & 12)
    {
        _X_OFF = abs(_OFF) * _NEW_DIR;
    }
    else
    {
        _Y_OFF = abs(_OFF) * _NEW_DIR;
    }
    set_xy(id, x + _X_OFF, y + _Y_OFF);
    hspd = 0;
    vspd = 0;
    if (!(_MOVE_DIR & 3))
    {
        hspd = (spdBase * _NEW_DIR) & 255;
    }
    else
    {
        vspd = (spdBase * _NEW_DIR) & 255;
    }
    ds_grid_set(dg_cling, 0, 0, _MOVE_DIR);
    Bubble_cling_update_3a();
}
else if (ds_grid_get(dg_cling, 0, 0))
{
    var _IDX2 = bitNum(ds_grid_get(dg_cling, 0, 0)) - 1;
    _IDX2 += _I2;
    var _IDX1 = ds_grid_get(dg_cling, _IDX2, _I3 + -bit_dir(_MOVE_DIR));
    if (!ds_grid_get(dg_cling, _IDX2, 0) && !ds_grid_get(dg_cling, _IDX1, 0))
    {
        var _NEW_DIR = bit_dir(ds_grid_get(dg_cling, 0, 0));
        var _x, _y, _X_OFF, _Y_OFF;
        switch (_MOVE_DIR)
        {
            case 1:
                _X_OFF = -((ds_grid_get(dg_cling, _IDX1, 1) & 7) + 1);
                _Y_OFF = abs(_X_OFF) * _NEW_DIR;
                _x = ds_grid_get(dg_cling, _IDX1, 1) + _X_OFF;
                _y = ds_grid_get(dg_cling, _IDX1, 2) + (4 * _NEW_DIR);
                break;
            case 2:
                _X_OFF = (7 - (ds_grid_get(dg_cling, _IDX1, 1) & 7)) + 1;
                _Y_OFF = abs(_X_OFF) * _NEW_DIR;
                _x = ds_grid_get(dg_cling, _IDX1, 1) + _X_OFF;
                _y = ds_grid_get(dg_cling, _IDX1, 2) + (4 * _NEW_DIR);
                break;
            case 4:
                _Y_OFF = -((ds_grid_get(dg_cling, _IDX1, 2) & 7) + 1);
                _X_OFF = abs(_Y_OFF) * _NEW_DIR;
                _x = ds_grid_get(dg_cling, _IDX1, 1) + (4 * _NEW_DIR);
                _y = ds_grid_get(dg_cling, _IDX1, 2) + _Y_OFF;
                break;
            case 8:
                _Y_OFF = (7 - (ds_grid_get(dg_cling, _IDX1, 2) & 7)) + 1;
                _X_OFF = abs(_Y_OFF) * _NEW_DIR;
                _x = ds_grid_get(dg_cling, _IDX1, 1) + (4 * _NEW_DIR);
                _y = ds_grid_get(dg_cling, _IDX1, 2) + _Y_OFF;
                break;
        }
        if (collide_solid_grid(_x, _y) & 1)
        {
            set_xy(id, x + _X_OFF, y + _Y_OFF);
            hspd = 0;
            vspd = 0;
            if (!(_MOVE_DIR & 3))
            {
                hspd = (spdBase * _NEW_DIR) & 255;
            }
            else
            {
                vspd = (spdBase * _NEW_DIR) & 255;
            }
            if (_MOVE_DIR & 3)
            {
                ds_grid_set(dg_cling, 0, 0, _MOVE_DIR ^ 3);
            }
            else
            {
                ds_grid_set(dg_cling, 0, 0, _MOVE_DIR ^ 12);
            }
            Bubble_cling_update_3a();
        }
        else if (!ds_grid_get(dg_cling, 0, 4))
        {
            ds_grid_set(dg_cling, 0, 0, 0);
            Bubble_cling_update_4a();
        }
    }
}
