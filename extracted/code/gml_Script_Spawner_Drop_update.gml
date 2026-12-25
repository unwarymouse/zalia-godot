update_EF11();
if (!active)
{
    active = qual_spawn_3a(spawn_xl, ww_, spawn_yt, hh_);
}
if (!active)
{
    exit;
}
counter = (counter + 1) & 255;
if (counter & (TIMING - 1))
{
    exit;
}
var _UIDX = avail_uidx_goc(32);
if (_UIDX == -1)
{
    exit;
}
var _RAND = rand();
var _CHANCE = (8 >> luck) - 1;
if (!(_RAND & (_CHANCE << 1)))
{
    counter = (counter + (TIMING >> luck)) & 255;
}
var _XX = xl + 4;
var _YY = yt + DROP_YOFF + ((_XX & 255) < 4);
if (ver == 3)
{
    if (!irandom(1))
    {
        projectile = 238;
        projectile_ver = 1;
    }
    else
    {
        projectile = 235;
        projectile_ver = 1;
    }
}
g.go_mgr.uIdxSwap_goc = _UIDX;
with (GOC1_create(_XX, _YY, facing_dir, projectile, projectile_ver))
{
    is_from_spawner = 1;
    GO_depth_init(other.Projectile_DEPTH);
    hspd = 0;
    vspd = 0;
    if (is_ancestor(object_index, 235))
    {
        control = _RAND & _CHANCE;
    }
}
