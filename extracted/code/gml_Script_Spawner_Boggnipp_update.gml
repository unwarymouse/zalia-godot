if (g.counter1 & 127)
{
    exit;
}
if (available_update_idx_gob(32) == -1)
{
    exit;
}
var _count = 0;
with (Boggnipp01)
{
    _count += sign(state);
}
if (_count >= 3)
{
    exit;
}
var _DIR;
if (global.pc.x <= viewW_() || global.pc.x >= (g.rm_w - viewW_()))
{
    _DIR = sign_(global.pc.x > g.rm_w_);
}
else
{
    _DIR = sign_(rand() & 1);
}
var _XL = (viewXC() + (viewW_() * -_DIR) + (8 * _DIR)) - 8;
with (GameObject_create(_XL, yt, 49, 1, -1, palidx))
{
    is_from_spawner = 1;
    sub_state = sub_state_CHARGE;
    facing_dir = _DIR;
    if (instance_exists(PlatformRaft) && PlatformRaft.hspd && !(g.view_lock & 3) && viewXL() > 0 && viewXR() < g.rm_w)
    {
        if (facing_dir == PlatformRaft.hspd_dir)
        {
            set_xy(id, PlatformRaft.x + (128 * -facing_dir), y);
        }
    }
}
