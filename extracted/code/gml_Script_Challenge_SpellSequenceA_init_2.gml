switch (ver)
{
    case 1:
        if (val(ds_map_find_value(f.dm_challenges, challenge_id + "_Complete")))
        {
            instance_destroy();
        }
        else
        {
            for (var _i = 0; _i < 4; _i++)
            {
                var _x = xl + ((_i & 1) << 3);
                var _y = yt + ((_i > 1) << 3);
                tile_change_1a(0, _x, _y, -1, 0, 1);
            }
        }
        break;
    case 2:
        break;
}
