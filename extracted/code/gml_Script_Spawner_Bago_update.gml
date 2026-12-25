if (g.counter1 & 127)
{
    exit;
}
if (available_update_idx_gob(32) == -1)
{
    exit;
}
var _count = 0;
with (Bago01)
{
    _count += sign(state);
}
if (_count >= 6)
{
    exit;
}
var _DIR = -sign_(rand() & 1);
var _X = (viewXC() + (viewW_() * -_DIR) + (8 * _DIR)) - 8;
var _Y = viewYB() - 24;
var _VER = 1 + (g.area_name == "_PalcG_");
with (GameObject_create(_X, _Y, 46, _VER, -1, palidx))
{
    is_from_spawner = 1;
    facing_dir = _DIR;
    hspd = (HSPD2 * facing_dir) & 255;
    vspd = VSPD1;
    HP_IDX = 3;
    hp = ds_list_find_value(g.dl_HP, HP_IDX);
    if (other.ver == 2)
    {
        GO_depth_init(-26);
    }
    if (instance_exists(PlatformRaft) && PlatformRaft.hspd && !(g.view_lock & 3) && viewXL() > 0 && viewXR() < g.rm_w)
    {
        if (facing_dir == PlatformRaft.hspd_dir)
        {
            set_xy(id, PlatformRaft.x + (128 * -facing_dir), y);
        }
        else
        {
            hspd = (24 * facing_dir) & 255;
        }
    }
}
