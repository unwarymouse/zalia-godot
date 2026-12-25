can_draw_self = 0;
can_draw_self_exception = 1;
DEPTH1 = -26;
DEPTH2 = 241;
GO_depth_init(DEPTH1);
DRAW_YOFF = 16;
ds_list_set(dl_sprites, 1, 561);
ds_list_set(dl_sprites, 0, 560);
dg_PI_SEQ_IDX = 8;
GO_init_palidx(ds_grid_get(p.dg_PI_SEQ, dg_PI_SEQ_IDX, 0));
ds_grid_set(p.dg_PI_SEQ, dg_PI_SEQ_IDX, 2, add_pi_permut(ds_grid_get(p.dg_PI_SEQ, dg_PI_SEQ_IDX, 0), "WBRGYKMC", "Barrier"));
Anim_VER = 1;
Anim_yoff = 0;
facing_dir = -1;
CLMS_DEF = 12;
clms = CLMS_DEF;
ROWS_DEF = 14;
GROUND_Y = get_ground_y(xl - 16, yt + 16, 1, yt + (ROWS_DEF << 3));
ROWS_DEF = (GROUND_Y - yt) >> 3;
rows = ROWS_DEF;
draw_rows = rows;
draw_clms = clms;
sub_state = 0;
counter = 0;
var _PAL = color_str(p.C_RED3) + color_str(p.C_VLT2);
var _LEN = string_length(_PAL);
var _pos = palidx_def * global.PAL_CHAR_PER_PAL;
_pos += (global.PAL_CHAR_PER_PAL - _LEN);
_pos++;
change_pal(strReplaceAt(p.pal_rm_new, _pos, _LEN, _PAL));
if (g.mod_BARRIER_LOOK == 1)
{
    DRAW_YOFF = 0;
    set_xlyt(id, spawn_xl, spawn_yt);
    ROWS_DEF = 12;
    GROUND_Y = get_ground_y(xl - 16, yt + 16, 1, yt + (ROWS_DEF << 3));
    ROWS_DEF = (GROUND_Y - yt) >> 3;
    var _i = 0;
    barrier_state_IDLE = _i++;
    barrier_state_GREETING = _i++;
    barrier_state_RAISING = _i++;
    barrier_state_COMPLETE = _i++;
    BARRIER_COUNT = global.DungeonCrystals_COUNT;
    dg_barrier_W = BARRIER_COUNT;
    dg_barrier_W++;
    dg_barrier = ds_grid_create(dg_barrier_W, 6);
    ds_grid_set(dg_barrier, 0, 0, 0);
    for (_i = 1; _i < dg_barrier_W; _i++)
    {
        ds_grid_set(dg_barrier, _i, 0, val(ds_map_find_value(f.dm_quests, g.rm_name + "_Barrier" + hex_str(_i) + "_State")));
        ds_grid_set(dg_barrier, 0, 0, ds_grid_get(dg_barrier, 0, 0) + (ds_grid_get(dg_barrier, _i, 0) == barrier_state_COMPLETE));
        ds_grid_set(dg_barrier, _i, 2, ROWS_DEF);
        ds_grid_set(dg_barrier, _i, 3, 0);
    }
    if (!global.RandoDungeonRequirement_ADJUST_IN_GAME)
    {
        var _CRYSTALS_REQUIREMENT_COUNT = val(ds_map_find_value(global.dm_save_file_settings, "_Crystal_Required_Count"), global.RandoDungeonRequirement_MAX);
        if (_CRYSTALS_REQUIREMENT_COUNT < global.RandoDungeonRequirement_MAX && _CRYSTALS_REQUIREMENT_COUNT <= bitCount(f.crystals) && ds_grid_get(dg_barrier, 0, 0) && ds_grid_get(dg_barrier, 0, 0) >= bitCount(f.crystals))
        {
            ds_grid_set(dg_barrier, 0, 0, 0);
            for (_i = 1; _i < dg_barrier_W; _i++)
            {
                ds_grid_set_post(dg_barrier, 0, 0, ds_grid_get(dg_barrier, 0, 0) + 1);
                ds_grid_set(dg_barrier, _i, 0, barrier_state_COMPLETE);
                ds_map_set(f.dm_quests, g.rm_name + "_Barrier" + hex_str(_i) + "_State", barrier_state_COMPLETE);
            }
        }
    }
    CRYSTAL_SPR_1A = 549;
    CRYSTAL_SPR_1B = 550;
    CRYSTAL_SPR_W = sprite_get_width(CRYSTAL_SPR_1A);
    SND_CRYSTAL = get_audio_theme_track("_Sword_Beam");
    var _a = 1;
    SUB_STATE_DELAY1 = _a++;
    SUB_STATE_IDLE = _a++;
    SUB_STATE_CRYSTAL_HELLO = _a++;
    SUB_STATE_RAISING = _a++;
    SUB_STATE_COMPLETE = _a++;
    sub_state = SUB_STATE_IDLE;
    BARRIER_W = 16;
    BARRIER_H = ROWS_DEF << 3;
    BARRIER_PAD = 16;
    BARRIER_AREA_W = BARRIER_W * BARRIER_COUNT;
    BARRIER_AREA_W += (BARRIER_PAD * (BARRIER_COUNT - 1));
    BARRIER_AREA_H = BARRIER_H;
    Barrier_update_2a();
}
