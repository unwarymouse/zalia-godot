switch (argument0)
{
    case menu_state_MAIN:
        switch (argument1)
        {
            default:
                return 0;
                break;
            case MainOption_SND_VOL:
                return 1;
                break;
            case MainOption_MUS_VOL:
                return 1;
                break;
            case MainOption_MUSIC_SET:
                return 1;
                break;
            case MainOption_PC_SPRITES:
                return 1;
                break;
            case MainOption_INPUT_CONFIG:
                return 1;
                break;
            case MainOption_FULLSCREEN:
                return 1;
                break;
            case MainOption_APP_SCALE:
                return 1;
                break;
            case MainOption_DEV_TOOLS:
                return 1;
                break;
            case MainOption_OTHER:
                return 1;
                break;
            case MainOption_RANDO:
                return 1;
                break;
            case MainOption_FORCE_GAMEOVER:
                return 1;
                break;
            case MainOption_CLOSE:
                return 1;
                break;
        }
        break;
    case menu_state_DEV_TOOLS:
        switch (argument1)
        {
            default:
                return 0;
                break;
            case 0:
                return 1;
                break;
            case 1:
                return 1;
                break;
            case 2:
                return 1;
                break;
            case 3:
                return 1;
                break;
            case 4:
                return 1;
                break;
            case 5:
                return 1;
                break;
            case 6:
                return 1;
                break;
            case 7:
                return 1;
                break;
            case 8:
                return 1;
                break;
            case 9:
                return 1;
                break;
            case 10:
                return 1;
                break;
            case 11:
                return 1;
                break;
            case 12:
                return 1;
                break;
            case 13:
                return 1;
                break;
            case 14:
                return 1;
                break;
            case 15:
                return 1;
                break;
            case 16:
                return 1;
                break;
            case 17:
                return 1;
                break;
            case 18:
                return 1;
                break;
        }
        break;
    case menu_state_RANDO:
        switch (argument1)
        {
            default:
                return 0;
                break;
            case Rando_MARK_ACQUIRED:
                return val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_PBAG_Locations")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Key_Locations"));
                break;
            case Rando_HINTS:
                return val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations"));
                break;
            case Rando_MAPS_SHOW_KEYS:
                return val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Key_Locations"));
                break;
            case Rando_ENEMY_RANDO:
                return val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Method")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Spawner")) || val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_ENIGMA"));
                break;
            case Rando_DUNGEON_TILESETS:
                return 1;
                break;
            case Rando_OW_BIOMES:
                return ds_map_size(global.OVERWORLD.dm_Rando_TSRC) > 0;
                break;
            case Rando_SCENES:
                return 1;
                break;
            case Rando_PALETTE:
                return 1;
                break;
            case Rando_DUNGEONS_REQUIREMENT:
                return global.RandoDungeonRequirement_ADJUST_IN_GAME;
                break;
            case Rando_BACK:
                return 1;
                break;
        }
        break;
    case menu_state_OTHER:
        switch (argument1)
        {
            default:
                return 0;
                break;
            case Other_FLASHING:
                return 1;
                break;
            case Other_DIALOGUE_SPEED:
                return 1;
                break;
            case Other_GAME_FONT:
                return 1;
                break;
            case Other_HIDDEN_OW_EXITS:
                return 1;
                break;
            case Other_HUD:
                return 1;
                break;
            case Other_QUEST_TIMER:
                return 1;
                break;
            case Other_TORCH_LIGHTING:
                return 1;
                break;
            case Other_BLACK_BGR:
                return 1;
                break;
            case Other_SCREEN_SHAKE:
                return 1;
                break;
            case Other_STAB_FRENZY:
                return 1;
                break;
            case Other_ANARKHYA_OW:
                return 1;
                break;
            case Other_HALLOWEEN1:
                return 1;
                break;
            case Other_DOUBLE_JUMP:
                return f.items & 134217728;
                break;
            case Other_GEE:
                return 1;
                break;
            case Other_BACK:
                return 1;
                break;
        }
        break;
}
return 0;
