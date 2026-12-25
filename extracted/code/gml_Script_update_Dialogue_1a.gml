switch (g.dialogue_source.object_index)
{
    case NPC_0:
        if (g.dialogue_source.ver == 3)
        {
            break;
        }
        if (g.dialogue_source.ver == 4)
        {
            break;
        }
        if (f.items & 1024 && g.dialogue_source.HylianText_read)
        {
            var _FONT = val(ds_map_find_value(dm_dialogue, g.dialogue_source.dialogue_datakey + "A" + "_Font"), ds_list_find_value(global.dl_game_font, global.game_font_idx));
            if (_FONT == 650)
            {
                dialogue_ver = "B";
            }
        }
        break;
    case NPC_4:
        if (g.gui_state == g.gui_state_DIALOGUE2)
        {
            dialogue_ver = "B";
        }
        else
        {
        }
        break;
    case NPC_5:
        if (is_undefined(g.dialogue_source.dk_spawn))
        {
            break;
        }
        if (quest_is_complete(val(ds_map_find_value(g.dm_spawn, g.dialogue_source.dk_spawn + "_Quest" + "_ID"), "undefined")))
        {
            if (!is_undefined(g.town_name))
            {
                ds_map_set(f.dm_quests, g.town_name + "_Quest" + "_Complete", 1);
            }
            dialogue_ver = "B";
        }
        break;
    case NPC_6:
        switch (g.dialogue_source.ver)
        {
            case 1:
                if (f.skills & 1)
                {
                    dialogue_ver = "B";
                }
                f.skills |= 1;
                break;
            case 2:
                if (f.skills & 2)
                {
                    dialogue_ver = "B";
                }
                f.skills |= 2;
                break;
        }
        break;
    case NPC_7:
        var _BIT = g.dialogue_source.give_spell;
        if (f.spells & _BIT)
        {
            if (_BIT != 256)
            {
                dialogue_ver = "D";
            }
            else
            {
                dialogue_ver = "B";
            }
        }
        else if (g.mod_AcquireSpellRequirement == 1 || get_stat_max("_Magic") >= get_spell_cost(_BIT))
        {
            dialogue_ver = "A";
            f.spells |= _BIT;
            if (!(f.spells & ~_BIT))
            {
                g.spell_selected = _BIT;
            }
        }
        else
        {
            dialogue_ver = "C";
        }
        if (g.mod_PC_CUCCO_1 && g.mod_WISEMEN_CAST_SPELL)
        {
            if (g.dialogue_source.use_cucco_dlg == 2)
            {
                dialogue_ver = "E";
                break;
            }
            if (_BIT == 8)
            {
                if (g.dialogue_source.ver == 2)
                {
                    dialogue_ver = "A";
                }
                if (dialogue_ver == "A")
                {
                    g.dialogue_source.use_cucco_dlg = 1;
                }
            }
        }
        break;
    case NPC_8:
        if (f.items & 256)
        {
            dialogue_ver = "B";
        }
        break;
    case NPC_9:
        switch (g.dialogue_source.ver)
        {
            case 2:
                if (f.items & 65536)
                {
                    var _SCENE = val(ds_map_find_value(g.dm_rm, "_Saria_Bridge_Scene"), "_TownA_06");
                    ds_map_set(f.dm_quests, f.BuildBridge_QUAL_DK + _SCENE, 1);
                    dialogue_ver = "B";
                }
                break;
            case 4:
                if (g.dialogue_source.talked_to_count >= 4)
                {
                    dialogue_ver = "B";
                }
                break;
            case 5:
                if (g.dialogue_source.talked_to_count >= 4)
                {
                    dialogue_ver = "B";
                }
                break;
            case 6:
                if (val(ds_map_find_value(f.dm_quests, "_ErrorFriend")))
                {
                    dialogue_ver = "B";
                }
                break;
            case 7:
                ds_map_set(f.dm_quests, "_ErrorFriend", 1);
                break;
            case 8:
                if (val(ds_map_find_value(f.dm_quests, "_Scroblin_Open_Path")))
                {
                    dialogue_ver = "B";
                }
                break;
            case 10:
                ds_map_set(f.dm_quests, "_Malo_State", 1);
                break;
            case 11:
                if (val(ds_map_find_value(f.dm_quests, "_Malo_State")))
                {
                    if (!val(ds_map_find_value(f.dm_quests, "_Talo_State")))
                    {
                        ds_map_set(f.dm_quests, "_Talo_State", 1);
                    }
                    dialogue_ver = "B";
                }
                break;
            case 12:
                if (!is_undefined(g.dialogue_source.Item_ITEM_ID) && item_acquired(g.dialogue_source.Item_ITEM_ID))
                {
                    ds_map_set(f.dm_quests, "_Talo_State", 2);
                }
                switch (val(ds_map_find_value(f.dm_quests, "_Talo_State")))
                {
                    default:
                        dialogue_ver = "A";
                        break;
                    case 1:
                        dialogue_ver = "B";
                        break;
                    case 2:
                        dialogue_ver = "C";
                        break;
                }
                break;
            case 14:
                break;
            case 15:
                if (g.dialogue_source.talked_to_count >= 4)
                {
                    dialogue_ver = "B";
                    if (g.dialogue_source.talked_to_count >= 7)
                    {
                        dialogue_ver = "C";
                        var _DATAKEY = "_Scroblin_Open_Path";
                        if (!val(ds_map_find_value(f.dm_quests, _DATAKEY)))
                        {
                            ds_map_set(f.dm_quests, _DATAKEY, 1);
                        }
                    }
                }
                break;
        }
        break;
    case NPC_B:
        dialogue_ver = g.dialogue_source.dialogue_ver;
        break;
    case NPC_D:
        dialogue_ver = g.dialogue_source.dialogue_ver;
        if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")) && dialogue_ver == "C")
        {
            dialogue_ver = "G";
        }
        break;
    case Zelda:
        switch (g.dialogue_source.ver)
        {
            case 1:
                dialogue_ver = "A";
                break;
            case 2:
                dialogue_ver = g.dialogue_source.dialogue_ver;
                break;
        }
        break;
    case NPC_C:
        var _FONT = val(ds_map_find_value(dm_dialogue, g.dialogue_source.dialogue_datakey + "A" + "_Font"), ds_list_find_value(global.dl_game_font, global.game_font_idx));
        if ((f.items & 1024 && g.dialogue_source.HylianText_read) || _FONT == ds_list_find_value(global.dl_game_font, global.game_font_idx))
        {
            dialogue_ver = "B";
        }
        else
        {
            dialogue_ver = "A";
        }
        break;
}
