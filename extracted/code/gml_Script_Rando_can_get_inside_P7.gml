if (Rando_is_qual_location(val(ds_map_find_value(dm_save_data, "_Dungeon_Rando_Great_PalaceA"), "_Great_Palace")))
{
    if (Rando_can_reach_CrystalHolder("_Parapa_Palace") && Rando_can_reach_CrystalHolder("_Midoro_Palace") && Rando_can_reach_CrystalHolder("_Island_Palace") && Rando_can_reach_CrystalHolder("_Maze_Island_Palace") && Rando_can_reach_CrystalHolder("_Palace_On_The_Sea") && Rando_can_reach_CrystalHolder("_Three_Eye_Rock_Palace"))
    {
        return 1;
    }
}
return 0;
