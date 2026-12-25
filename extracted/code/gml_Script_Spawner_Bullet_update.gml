if (ocs || g.counter1 & 31 || !is_facing_pc(id) || abs(global.pc.x - x) > 224 || avail_uidx_goc(32) == -1)
{
    exit;
}
var _DIR = sign_(global.pc.x - x);
var _IDX = goDist1();
if (_IDX & 128)
{
    _IDX ^= 255;
}
_IDX = (_IDX + 235 + (_DIR >= facing_dir)) & 255;
_IDX = _IDX >> 4;
if (_IDX & 8)
{
    exit;
}
var _XL = xl + 4;
var _YT = yt + 5;
with (GOC1_create(_XL, _YT, _DIR, projectile, projectile_ver, id, global.PI_MOB_BLU))
{
    is_from_spawner = 1;
    if (facing_dir)
    {
        hspd = ds_grid_get(other.dg_SPEEDS, _IDX, 0);
    }
    else
    {
        hspd = ds_grid_get(other.dg_SPEEDS, _IDX, 0) ^ 255;
    }
    vspd = ds_grid_get(other.dg_SPEEDS, _IDX, 1);
}
