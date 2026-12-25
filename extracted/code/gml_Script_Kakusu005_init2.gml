var _a = 1;
SUB_STATE_CHLG_1A = _a++;
SUB_STATE_CHLG_1B = _a++;
SUB_STATE_ACTV = _a++;
sub_state = SUB_STATE_CHLG_1A;
sub_state_timer = 0;
body_type = 1;
eyes_type = 2;
abilities |= 2;
abilities |= 8;
abilities |= 4;
abilities |= 32;
hspd_jump = HSPD_JUMP_2;
vspd_jump = VSPD_JUMP_HGH2;
VSPD_REVEAL = vspd_jump;
jump_chance = JUMP_CHANCE2;
projectile_OBJ = 239;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
var _CLM = g.rm_clms >> 1;
var _ROW = g.rm_rows >> 1;
GROUND_ROW = find_row_solid(1, _CLM, _ROW, 1, g.rm_rows, g.rm_rows - 4);
GROUND_CLM = find_clm_solid(0, 0, _ROW, 1, g.rm_clms, 8);
BreakTile_DEPTH = ds_list_find_value(g.dl_TILE_DEPTHS, ds_grid_get(g.dg_RmTile_Break, 8, g.rm_rows - 4) >> 8);
var _i = g.rm_clms - 3;
while (_i >= 0)
{
    var _j = g.rm_rows - 1;
    while (_j >= 0)
    {
        if (ds_grid_get(g.dg_RmTile_Break, _i, _j))
        {
            BreakTile_DEPTH = ds_list_find_value(g.dl_TILE_DEPTHS, ds_grid_get(g.dg_RmTile_Break, _i, _j) >> 8);
            _i = -1;
            break;
        }
        _j--;
    }
    _i--;
}
Kakusu_init2();
