var _CLM = argument0;
var _ROW = argument1;
if (!is_in_grid(_CLM, _ROW, g.rm_clms, g.rm_rows))
{
    exit;
}
var _DEPTH = ds_list_find_value(g.dl_TILE_DEPTHS, ds_grid_get(g.dg_RmTile_Break, _CLM, _ROW) >> 8);
var _i = ds_grid_width(g.dg_tile_anim) - 1;
while (_i >= 0)
{
    if (isVal(ds_grid_get(g.dg_tile_anim, _i, 0), 160, 168) && !ds_grid_get(g.dg_tile_anim, _i, 1))
    {
        ds_grid_set(g.dg_tile_anim, _i, 0, ds_grid_get(g.dg_RmTile_Break, _CLM, _ROW) & 255);
        ds_grid_set(g.dg_tile_anim, _i, 1, 1);
        ds_grid_set(g.dg_tile_anim, _i, 3, 1);
        ds_grid_set(g.dg_tile_anim, _i, 5, (_ROW << 8) | _CLM);
        ds_grid_set(g.dg_tile_anim, _i, 6, _DEPTH);
        for (var _j = 0; _j < 4; _j++)
        {
            var _clm = _CLM + (_j & 1);
            var _row = _ROW + (_j > 1);
            ds_grid_set(global.dg_solid, _clm, _row, 0);
            ds_grid_set(g.dg_RmTile_Break, _clm, _row, 0);
        }
        break;
    }
    _i--;
}
aud_play_sound(get_audio_theme_track("_BlockBreak"));
