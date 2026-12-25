DRAW_YOFF = 0;
GO_depth_init(129);
GO_init_palidx(global.PI_BGR4);
var _a = 1;
sub_state_IDLE1 = _a++;
sub_state_IDLE2 = _a++;
sub_state_ACTIVATING = _a++;
sub_state_REMOVING = _a++;
sub_state = sub_state_IDLE1;
Barrier1_SCENE_NAME = val(ds_map_find_value(g.dm_rm, "TriforceBarrier1_SceneName"), "undefined");
Blocks_SPR = 555;
Blocks_CLMS = 7;
Blocks_ROWS = 3;
Blocks_COUNT = Blocks_CLMS * Blocks_ROWS;
Blocks_W = Blocks_CLMS << 4;
Blocks_XC = spawn_xl;
Blocks_XL = Blocks_XC - (Blocks_W >> 1);
Blocks_YT = spawn_yt;
Blocks_DUR1 = 37;
Blocks_CUE1 = 24;
Blocks_DUR2 = 8;
Blocks_CUE2 = Blocks_DUR1 - 8;
Activate_SOUND_THEME = "_Fanfare";
Activate_SOUND = get_audio_theme_track(Activate_SOUND_THEME);
Activate_DIST = 24 + (Blocks_W >> 1);
PC_HOLD_BEHAVIOR = global.pc.behavior_HOLD_ITEM1;
Triforce_PI1 = global.PI_MOB_ORG;
Triforce_PI2 = add_pi_permut(Triforce_PI1, "RWBGMYKC", "triforce flash");
Triforce_pi = Triforce_PI1;
TriforceSymbol_SPR = 551;
TriforceSymbol_XC = Blocks_XC;
TriforceSymbol_YC = Blocks_YT - 16;
TriforceSymbol_YC -= 1;
dg_Blocks = ds_grid_create(Blocks_COUNT, 6);
if (val(ds_map_find_value(f.dm_quests, Barrier1_SCENE_NAME + "_Barrier" + "_State")))
{
    sub_state = sub_state_IDLE2;
}
else
{
    var _CLM = Blocks_XL >> 3;
    var _ROW = Blocks_YT >> 3;
    var _clms = Blocks_CLMS << 1;
    var _rows = Blocks_ROWS << 1;
    var _i = (_clms * _rows) - 1;
    while (_i >= 0)
    {
        var _clm = _CLM + (_i % _clms);
        var _row = _ROW + (_i div _clms);
        ds_grid_set(global.dg_solid, _clm, _row, 1);
        _i--;
    }
    for (_i = 0; _i < Blocks_COUNT; _i++)
    {
        ds_grid_set(dg_Blocks, _i, 0, 1);
        ds_grid_set(dg_Blocks, _i, 1, 0);
        ds_grid_set(dg_Blocks, _i, 2, Blocks_XL);
        ds_grid_set(dg_Blocks, _i, 2, ds_grid_get(dg_Blocks, _i, 2) + ((_i % Blocks_CLMS) << 4));
        ds_grid_set(dg_Blocks, _i, 2, ds_grid_get(dg_Blocks, _i, 2) + 8);
        ds_grid_set(dg_Blocks, _i, 3, Blocks_YT);
        ds_grid_set(dg_Blocks, _i, 3, ds_grid_get(dg_Blocks, _i, 3) + ((_i div Blocks_CLMS) << 4));
        ds_grid_set(dg_Blocks, _i, 3, ds_grid_get(dg_Blocks, _i, 3) + 8);
    }
}
