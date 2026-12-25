if (timer0)
{
    timer0--;
}
state_dir += -sign(state_dir);
state &= 51;
switch (g.menu_state)
{
    case 1:
        if (timer0)
        {
            break;
        }
        g._074F = 192;
        LifeDolls_count = get_life_doll_count();
        ContainerPiece_count_hp = cont_piece_cnt_hp();
        ContainerPiece_count_mp = cont_piece_cnt_mp();
        if (f.quest_num == 1)
        {
            ds_grid_set(dg_items, ITM_NOTE_IDX, 1, 20);
            ds_grid_set(dg_items, ITM_MIRR_IDX, 1, 36);
            ds_grid_set(dg_items, ITM_TRPH_IDX, 1, 56);
            ds_grid_set(dg_items, ITM_MEDI_IDX, 1, 76);
            ds_grid_set(dg_items, ITM_CHLD_IDX, 1, 93);
        }
        else
        {
            ds_grid_set(dg_items, ITM_NOTE_IDX, 1, 17);
            ds_grid_set(dg_items, ITM_MIRR_IDX, 1, 31);
            ds_grid_set(dg_items, ITM_TRPH_IDX, 1, 48);
            ds_grid_set(dg_items, ITM_MEDI_IDX, 1, 65);
            ds_grid_set(dg_items, ITM_CHLD_IDX, 1, 81);
            if (POSITIONING_VER != 3)
            {
                ds_grid_set(dg_items, ITM_BTL1_IDX, 1, 96);
            }
            if (val(ds_map_find_value(f.dm_quests, "_Bottle01_State")))
            {
                ds_grid_set(dg_items, ITM_BTL1_IDX, 3, ITM_BTL1_SPR2);
            }
            else
            {
                ds_grid_set(dg_items, ITM_BTL1_IDX, 3, ITM_BTL1_SPR1);
            }
        }
        ds_grid_set(dg_icons1, 0, 1, g.CHAR_TIMES + string(lives));
        ds_grid_set(dg_icons1, 2, 1, g.CHAR_TIMES + string(f.kakusu_count));
        var _text = g.CHAR_TIMES;
        if (f.items & 4194304)
        {
            _text += "A";
        }
        else
        {
            var _DUNGEON_NUM = val(ds_map_find_value(f.dm_rando, g.rm_name + "_Dungeon" + "_Num"), g.dungeon_num);
            _text += string(get_key_count(_DUNGEON_NUM));
        }
        ds_grid_set(dg_icons1, 1, 1, _text);
        if (g.town_name == "_Bulblin" && !global.pc.Disguise_enabled)
        {
            MapAreaName = "???";
        }
        else if (g.encounter_type)
        {
            MapAreaName = ds_grid_get(global.OVERWORLD.dg_AreaNames, (global.OVERWORLD.pcrc >> 0) & 255, (global.OVERWORLD.pcrc >> 8) & 255);
        }
        else
        {
            MapAreaName = val(ds_map_find_value(g.dm_rm, g.rm_name + "_Map_Area_Name"), "???");
            MapAreaName = val(ds_map_find_value(f.dm_rando, g.rm_name + "_Map_Area_Name"), MapAreaName);
        }
        PauseMenu_udp();
        aud_play_sound(get_audio_theme_track("_OpenGUI"));
        timer0 = 0;
        g.menu_state++;
        break;
    case 2:
        if (timer0)
        {
            break;
        }
        PauseMenu_udp();
        timer0 = 0;
        g.menu_state++;
        break;
    case 3:
        if (timer0)
        {
            break;
        }
        state &= 3;
        if (!state)
        {
            state = state_SPELL;
        }
        rm_pal_on_open = p.pal_rm_curr;
        change_pal(strReplaceAt(rm_pal_on_open, p.PAL_POS_MOB1, string_length(PAL_MOBS), PAL_MOBS));
        PauseMenu_udp();
        timer0 = 0;
        g.menu_state++;
        break;
    case 4:
        if (timer0)
        {
            break;
        }
        PauseMenu_update_1a();
        var _count = ANIM_FRAMES_DEF;
        if ((state & 3) == state_MAP)
        {
            _count = ANIM_FRAMES_MAP;
        }
        var _C1 = 1;
        if (_C1)
        {
            g.menu_built_count += (g.menu_built_count < _count);
            g.menu_built_count -= (g.menu_built_count > _count);
        }
        PauseMenu_udp();
        if (_C1 && g.menu_built_count == _count)
        {
            timer0 = 0;
            g.menu_state++;
        }
        break;
    case 5:
        if (timer0)
        {
            break;
        }
        PauseMenu_update_2a();
        break;
    case 6:
        if (timer0)
        {
            break;
        }
        if (g.menu_built_count > ANIM_FRAMES_DEF || (state & 3) == state_MAP)
        {
            state = (state << 4) | (state >> 4);
            g.menu_built_count--;
        }
        PauseMenu_udp();
        timer0 = 0;
        g.menu_state++;
        break;
    case 7:
        if (timer0)
        {
            break;
        }
        g.menu_built_count--;
        if (g.menu_built_count < 0)
        {
            change_pal(rm_pal_on_open);
            timer0 = 0;
            g.menu_state++;
        }
        else
        {
            PauseMenu_udp();
        }
        break;
    case 8:
        if (timer0)
        {
            break;
        }
        timer0 = 0;
        g.gui_state = g.gui_state_NONE;
        g.menu_state = 0;
        g.menu_built_count = 0;
        break;
}
state &= 51;
