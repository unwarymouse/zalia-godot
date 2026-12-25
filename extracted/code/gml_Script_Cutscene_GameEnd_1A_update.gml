if (g.cutscene != g.CUTSCENE_GAME_END_1A || g.ChangeRoom_timer > 0)
{
    exit;
}
with (global.pc)
{
    g.pc_lock = 16777215;
    xScale = 1;
    PC_set_behavior(behavior_HOLD_ITEM5);
}
triforce_pal_update();
with (Zelda)
{
    xScale = 1;
}
var IDX_X = 1;
var IDX_Y = IDX_X + 1;
if (!g.cutscene_part)
{
    var _X = global.pc.spawn_xl + global.pc.ww_;
    var _Y = global.pc.spawn_yt - 8;
    var _i = ds_grid_width(dg_triforce) - 1;
    while (_i >= 0)
    {
        ds_grid_set(dg_triforce, _i, 0, TRIFORCE_SPR);
        ds_grid_set(dg_triforce, _i, IDX_X, _X);
        ds_grid_set(dg_triforce, _i, IDX_Y, _Y);
        _i--;
    }
    audio_stop_sound(Audio.mus_rm_inst);
    Audio.mus_rm_intr = 0;
    Audio.mus_rm_body = 0;
    g.cutscene_timer = DUR1;
    g.cutscene_part = 1;
}
switch (g.cutscene_part)
{
    case 1:
        if (g.cutscene_timer)
        {
            break;
        }
        var _THEME;
        if (f.quest_num >= 2)
        {
            _THEME = "_WakeZelda02";
        }
        else
        {
            _THEME = "_WakeZelda";
        }
        Audio.mus_rm_body = get_audio_theme_track(_THEME);
        aud_play_sound(Audio.mus_rm_body, Audio.PRIORITY_TOP, 1, -1, _THEME);
        g.cutscene_timer = DUR1;
        g.cutscene_part++;
        break;
    case 2:
        if (g.cutscene_timer)
        {
            break;
        }
        if (g.counter1 & 7)
        {
            break;
        }
        var _C1 = !(g.counter1 & 31) && ds_grid_get(dg_triforce, 1, IDX_Y) > (global.pc.yt - 24 - 4);
        for (var _i = 2; _i >= 0; _i--)
        {
            if (_i)
            {
                ds_grid_set(dg_triforce, _i, IDX_X, ds_grid_get(dg_triforce, _i, IDX_X) + sign_(_i & 1));
            }
            else
            {
                ds_grid_set_post(dg_triforce, _i, IDX_Y, ds_grid_get(dg_triforce, _i, IDX_Y) - 1);
            }
            if (_C1)
            {
                ds_grid_set_post(dg_triforce, _i, IDX_Y, ds_grid_get(dg_triforce, _i, IDX_Y) - 1);
            }
        }
        if (abs(global.pc.x - ds_grid_get(dg_triforce, 1, IDX_X)) >= 76)
        {
            g.cutscene_timer = DUR1;
            g.cutscene_part++;
        }
        break;
    case 3:
        if (g.cutscene_timer)
        {
            break;
        }
        var _DURATION = 96;
        p.Flash_Pal_timer = _DURATION;
        p.Flash_Bgr_timer = _DURATION;
        p.SpellFlash_PC_timer = _DURATION;
        aud_play_sound(get_audio_theme_track("_Cast_Spell"));
        g.cutscene_part++;
        break;
    case 4:
        if (p.Flash_Bgr_timer)
        {
            break;
        }
        if (g.cutscene_timer)
        {
            break;
        }
        g.cutscene_timer = DUR1;
        g.cutscene_part++;
        break;
    case 5:
        if (g.cutscene_timer)
        {
            break;
        }
        with (Zelda)
        {
            sub_state = SUB_STATE_WAKE;
        }
        g.cutscene_timer = DUR1;
        g.cutscene_part++;
        break;
    case 6:
        if (g.cutscene_timer)
        {
            break;
        }
        g.cutscene_timer = DUR1;
        g.cutscene_part++;
        break;
    case 7:
        if (g.cutscene_timer)
        {
            break;
        }
        with (Exit)
        {
            if (exitNum != 1)
            {
                continue;
            }
            g.exit_leave = id;
            sdm("exit door");
            global.pc.HoldItem_timer = 0;
            g.cutscene_part = 0;
            g.cutscene = 1;
            exit;
        }
        break;
}
