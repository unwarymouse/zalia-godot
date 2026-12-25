arena_x = g.rm_w_;
if (!is_undefined(dk_spawn))
{
    arena_x = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Arena" + "_x"), arena_x);
}
switch (object_index)
{
    default:
        var _default = g.rm_rows - 2;
        var _row = find_row_solid(1, arena_x >> 3, viewYC() >> 3, -1, 0, _default) + 1;
        if (_row >= _default)
        {
            _row = max(0, viewYT() >> 3);
        }
        _default = (viewXR() >> 3) - 2;
        arena_xl = find_clm_solid(1, arena_x >> 3, _row, -1, 0, _default);
        if (arena_xl >= _default)
        {
            arena_xl = arena_x - viewW_();
        }
        else
        {
            arena_xl = (arena_xl + 1) << 3;
        }
        arena_xl = clamp(arena_xl, arena_x - viewW_(), arena_x - 8);
        arena_w = min((arena_x - arena_xl) << 1, viewW());
        arena_xl = arena_x - (arena_w >> 1);
        arena_xr = arena_xl + arena_w;
        break;
    case Ganon2:
        arena_xl = find_clm_solid(0, 0, g.rm_row0 + 8, 1, 0, 5);
        arena_xl = arena_xl << 3;
        arena_xr = g.rm_w;
        arena_w = arena_xr - arena_xl;
        break;
}
Boss_init_2a();
HPBar_XOFF = max(0, (viewW() - arena_w) >> 1);
HPBar_XOFF += HPBar_XPAD;
HPBar_XOFF = clamp(HPBar_XOFF, HPBar_XPAD, viewW_() - 4);
if (!is_ancestor_(object_index, 34, 35, 36))
{
    with (GameObject_create(arena_xl - 8, y, 221, 1))
    {
        boss = other.id;
    }
    with (GameObject_create(arena_xr, y, 221, 1))
    {
        boss = other.id;
    }
}
