show_debug_message("Overworld_init_data()");
if (OVERWORLD_INIT_METHOD == 1)
{
    Overworld_init_data_1();
}
else
{
    var _REINITIALIZING = 0;
    if (_REINITIALIZING)
    {
        Overworld_init_data_1();
    }
    else
    {
        Overworld_init_data_2();
        if (g.anarkhyaOverworld_MAIN)
        {
            Overworld_init_data_anarkhya();
        }
    }
}
with (g)
{
    var _DEFAULT = val(ds_map_find_value(other.dm, "_OWRC_North_Palace01"), 32896);
    OWRC_TOWN_RAUR1 = val(ds_map_find_value(other.dm, "_OWRC_Rauru01"), _DEFAULT);
    OWRC_TOWN_RUTO1 = val(ds_map_find_value(other.dm, "_OWRC_Ruto01"), _DEFAULT);
    OWRC_TOWN_SARI1 = val(ds_map_find_value(other.dm, "_OWRC_Saria01"), _DEFAULT);
    OWRC_TOWN_SARI2 = val(ds_map_find_value(other.dm, "_OWRC_Saria02"), _DEFAULT);
    OWRC_TOWN_MIDO1 = val(ds_map_find_value(other.dm, "_OWRC_Mido01"), _DEFAULT);
    OWRC_TOWN_NABO1 = val(ds_map_find_value(other.dm, "_OWRC_Nabooru01"), _DEFAULT);
    OWRC_TOWN_DARU1 = val(ds_map_find_value(other.dm, "_OWRC_Darunia01"), _DEFAULT);
    OWRC_TOWN_NEWK1 = val(ds_map_find_value(other.dm, "_OWRC_New_Kasuto01"), _DEFAULT);
    OWRC_TOWN_OLDK1 = val(ds_map_find_value(other.dm, "_OWRC_Old_Kasuto01"), _DEFAULT);
    OWRC_TOWN_BULB1 = val(ds_map_find_value(other.dm, "_OWRC_Bulblin01"), _DEFAULT);
    OWRC_DNGN_PRPA1 = val(ds_map_find_value(other.dm, "_OWRC_Parapa_Palace01"), _DEFAULT);
    OWRC_DNGN_MDRO1 = val(ds_map_find_value(other.dm, "_OWRC_Midoro_Palace01"), _DEFAULT);
    OWRC_DNGN_ISLD1 = val(ds_map_find_value(other.dm, "_OWRC_Island_Palace01"), _DEFAULT);
    OWRC_DNGN_MAZE1 = val(ds_map_find_value(other.dm, "_OWRC_Maze_Island_Palace01"), _DEFAULT);
    OWRC_DNGN_POTS1 = val(ds_map_find_value(other.dm, "_OWRC_Palace_On_The_Sea01"), _DEFAULT);
    OWRC_DNGN_THRE1 = val(ds_map_find_value(other.dm, "_OWRC_Three_Eye_Rock_Palace01"), _DEFAULT);
    OWRC_DNGN_GRET1 = val(ds_map_find_value(other.dm, "_OWRC_Great_Palace01"), _DEFAULT);
    OWRC_DNGN_DRAG1 = val(ds_map_find_value(other.dm, "_OWRC_Dragmire_Tower01"), _DEFAULT);
    ds_map_set(dm_dungeon, "_Dungeon01_OWRC", OWRC_DNGN_PRPA1);
    ds_map_set(dm_dungeon, "_Dungeon02_OWRC", OWRC_DNGN_MDRO1);
    ds_map_set(dm_dungeon, "_Dungeon03_OWRC", OWRC_DNGN_ISLD1);
    ds_map_set(dm_dungeon, "_Dungeon04_OWRC", OWRC_DNGN_MAZE1);
    ds_map_set(dm_dungeon, "_Dungeon05_OWRC", OWRC_DNGN_POTS1);
    ds_map_set(dm_dungeon, "_Dungeon06_OWRC", OWRC_DNGN_THRE1);
    ds_map_set(dm_dungeon, "_Dungeon07_OWRC", OWRC_DNGN_GRET1);
    OWRC_NO_EXIT_DATA = _DEFAULT + 16;
}
