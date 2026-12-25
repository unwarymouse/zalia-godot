var i = ds_grid_width(dg_doors) - 1;
while (i >= 0)
{
    var _x = ds_grid_get(dg_doors, i, 1) - (DOOR_BGR_W >> 1);
    var _y = ds_grid_get(dg_doors, i, 2) - DOOR_BGR_H;
    draw_sprite_(525, 0, _x, _y, -1, DOOR_BGR_W, DOOR_BGR_H, p.C_BLK1);
    _x = ds_grid_get(dg_doors, i, 1);
    _y = ds_grid_get(dg_doors, i, 2) - (DOOR_SPR_H >> 1);
    draw_sprite_(door_spr, 0, _x, _y, palidx);
    var _idx = (g.counter1 >> 4) & 3;
    if (!path_dir)
    {
        _idx ^= 3;
    }
    var _spr;
    if (_idx == i)
    {
        _spr = ARROW_SPR2;
    }
    else
    {
        _spr = ARROW_SPR1;
    }
    var _rot = (i ^ 3) + !!path_dir;
    _rot &= 3;
    _rot *= 90;
    _y = ds_grid_get(dg_doors, i, 2) - DOOR_SPR_H - 3;
    draw_sprite_(_spr, 0, _x, _y, arrow_pi, 1, 1, 16777215, 1, _rot);
    i--;
}
