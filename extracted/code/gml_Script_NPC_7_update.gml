if (NPC_update_1())
{
    exit;
}
update_EF11();
facing_dir = dir_to_pc(id);
if (talked_to_count)
{
    if (object_index != NPC_7 || give_spell != 8)
    {
        NPC_update_2();
    }
}
else
{
    var _EXTRA = 16;
    var _Y = yt - _EXTRA;
    if (!global.pc.ogr && hINh(_Y, abs((GROUND_Y + _EXTRA) - _Y), global.pc.yt, global.pc.hh) && abs(x - global.pc.x) < 32)
    {
        NPC_activate_dialogue();
        exit;
    }
}
if (g.mod_PC_CUCCO_1 && g.mod_WISEMEN_CAST_SPELL && object_index == NPC_7 && use_cucco_dlg && g.gui_state == g.gui_state_NONE)
{
    switch (use_cucco_dlg)
    {
        case 1:
            NPC_activate_dialogue();
            talked_to_count--;
            timer_a1 = 24;
            use_cucco_dlg = 2;
            break;
        case 2:
            if (timer_a1)
            {
                timer_a1--;
                break;
            }
            CastSpellSprite_timer = CastSpellSprite_DURATION;
            aud_play_sound(get_audio_theme_track("_Cast_Spell"));
            use_cucco_dlg = 3;
            break;
        case 3:
            if (timer_a1)
            {
                timer_a1--;
                break;
            }
            if (CastSpellSprite_timer)
            {
                can_draw_self = CastSpellSprite_timer & 1;
                break;
            }
            GOB_despawn(id);
            ds_map_set(g.dm_spawn, dk_spawn + "_Spawn_Permission", -1);
            break;
    }
}
