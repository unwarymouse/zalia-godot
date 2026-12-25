var _ALLKEY_RATING1 = 1;
var _ALLKEY_RATING2 = 2;
var _ALLKEY_RATING3 = 3;
var _ALLKEY_RATING4 = 4;
var _ALLKEY_RATING5 = 5;
var _loc_num = Rando_add_location("_EastA_4A", 1, LocCatID_SCon01, 3, "PBag: Kakusu Reward Area; Cave", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
var _a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<SWAMP CAVE.");
_loc_num = Rando_add_location("_EastA_48", 1, LocCatID_SCon01, 3, "Kakusu Reward Area; SWORD Location", "_SWORD", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS ON A<PEDASTAL.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<SWORD.");
_loc_num = Rando_add_location("_EastA_12", 1, LocCatID_Nabo01, 0, "Nabooru Bay Cave Container Piece location", "_HEART", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SEASIDE<CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<WATERY<CAVE.");
_loc_num = Rando_add_location("_EastA_07", 1, LocCatID_Nabo01, 0, "P5 Sea Container Piece location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS OUT IN<THE OCEAN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS CLOSE<TO A<PALACE.");
_loc_num = Rando_add_location("_EastA_21", 1, LocCatID_Nabo01, 0, "PBag: Secret desert tile S of P5", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR<THE SEA<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS WHERE<LEEVERS<DANCE.");
_loc_num = Rando_add_location("_EastA_26", 1, LocCatID_Nabo01, 0, "PBag: Forest tile W of Nabooru", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<NABOORU<FIELD.");
if (!TownLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS WEST OF<NABOORU.");
}
if (!TownLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS NEAR<NABOORU.");
}
_loc_num = Rando_add_location("_EastA_0A", 1, LocCatID_Nabo01, 0, "PBag: Cave S of Nabooru", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR<NABOORU<FIELD.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR<A RIVER<MONSTER.");
if (!TownLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS NEAR<NABOORU.");
}
_loc_num = Rando_add_location("_EastA_53", 1, LocCatID_Nabo01, 1, "PBag: Nabooru quest cave system 2 (above last big vertical drop)", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN AN<OLD WELL.");
if (!TownLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS UNDER<NABOORU.");
}
_loc_num = Rando_add_location("_EastA_5C", 1, LocCatID_Nabo01, 0, "PBag: Nabooru quest cave system 1 (right of well bottom)", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN AN<OLD WELL.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS AT THE<BOTTOM OF<A WELL.");
_loc_num = Rando_add_location("_EastA_11", 1, LocCatID_Daru01, 0, "PBag: Sea cave N of Darunia", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SEASIDE<CAVE.");
_loc_num = Rando_add_location("_EastA_1C", 1, LocCatID_Daru01, 0, "PBag: Secret field tile E Darunia Field", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<FIELD.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<MOUNTAIN<SIDE FIELD");
_loc_num = Rando_add_location("_EastA_3A", 1, LocCatID_Daru01, 0, "PBag: Nabooru Bay secret just S of Maze Isl Bridge", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS ON A<SANDY<SHORE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR A<BROKEN<BRIDGE.");
_loc_num = Rando_add_location("_EastA_6B", 1, LocCatID_Daru01, 0, "Pendant Isl Container Piece location", "_MAGIC", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS A<SECRET TO<EVERYBODY.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS HIDDEN<IN A<FOREST.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HOUSE IN<THE WOODS.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOUSE.");
_loc_num = Rando_add_location("_EastA_51", 1, LocCatID_Daru01, 2, "Carock 2 location (PENDANT)", "_PENDANT", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS HELD<BY A DARK<WIZARD.");
_loc_num = Rando_add_location("_MazIs_0A", 1, LocCatID_Maze01, 0, "Shoals above P4", "_1UP", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS NEAR A<MAZE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR<THE MAZE<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS CLOSE<TO A<PALACE.");
_loc_num = Rando_add_location("_MazIs_04", 1, LocCatID_Maze01, 0, "CHILD location", "_CHILD", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR<THE MAZE<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS HIDDEN<IN A MAZE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS CLOSE<TO A<PALACE.");
_loc_num = Rando_add_location("_MazIs_03", 1, LocCatID_Maze01, 0, "Maze Isl Hole Container Piece location", "_MAGIC", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR<THE MAZE<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "FALL DOWN<A HOLE FOR<THE<&.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS HIDDEN<IN A MAZE.");
_loc_num = Rando_add_location("_EastA_3F", 1, LocCatID_VOD01, 0, "PBag: Secret tile in VOD", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<LIES ON<HEATED<ROCK.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<SITS NEXT<TO LAVA.");
_loc_num = Rando_add_location("_EastA_1F", 1, LocCatID_VOD01, 0, "VOD Container Piece location", "_HEART", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOT CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<LIES ON<HEATED<ROCK.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<SITS NEXT<TO LAVA.");
if (INCLUDE_BOTTLE_LOCATION && QUEST_NUM == 2)
{
    _loc_num = Rando_add_location("_WestA_00", 1, LocCatID_West01, 0, "BOTTLE item. North Castle Zelda room", "_BOTTLE", 1);
}
_loc_num = Rando_add_location("_WestA_0D", 1, LocCatID_West02, 0, "PBag: Cave N of Midoro Swamp", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<FIELD CAVE");
_loc_num = Rando_add_location("_WestA_11", 1, LocCatID_West02, 0, "Midoro Field Cave Container Piece location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<FIELD CAVE");
_loc_num = Rando_add_location("_WestA_1A", 1, LocCatID_West01, 0, "PBag: North Castle Lake west exit", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS NEXT TO<A LAKE.");
_loc_num = Rando_add_location("_WestA_1F", 1, LocCatID_West02, 0, "PBag: Secret tile SW of Royal Cemetery", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS NEAR A<CEMETERY.");
_loc_num = Rando_add_location("_WestA_20", 1, LocCatID_West02, 0, "Saria Bay Container Piece location", "_MAGIC", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CROSS A<BRIDGE TO<GET THE<&.");
_loc_num = Rando_add_location("_WestA_26", 1, LocCatID_West01, 0, "South Parapa Container Piece location", "_HEART", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<LIES IN<SOME OLD<RUINS.");
_loc_num = Rando_add_location("_WestA_29", 1, LocCatID_West01, 0, "North Castle Field Container Piece location", "_HEART", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS NEXT TO<A LAKE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<LIES IN<SOME OLD<RUINS.");
_loc_num = Rando_add_location("_WestA_29", 2, LocCatID_West01, 0, "PBag: Secret tile above North Castle", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<ROYAL<CASTLE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PLACE OF<ROYALTY.");
_loc_num = Rando_add_location("_WestA_2B", 1, LocCatID_West01, 0, "PBag: Forest tile S of Tantari Desert", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEXT TO<A TREE<OF BATS.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR<NORTH<CASTLE.");
_loc_num = Rando_add_location("_WestA_2C", 1, LocCatID_West01, 0, "Tantari Desert Container Piece location", "_MAGIC", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<DESERT.");
_loc_num = Rando_add_location("_WestA_2D", 1, LocCatID_West01, 0, "North Castle Cave Container Piece location", "_MAGIC", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<CAVE NEAR<A LAKE.");
_loc_num = Rando_add_location("_WestA_2E", 1, LocCatID_West02, 0, "PBag: Forest tile E of Saria", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
if (!TownLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS NEAR<SARIA.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR<SARIA<RIVER.");
_loc_num = Rando_add_location("_WestA_33", 1, LocCatID_West02, 0, "Moruge Swamp Container Piece location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<MORUGE<SWAMP.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<SWAMP.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS RIGHT<NEXT TO A<BOULDER.");
_loc_num = Rando_add_location("_WestA_34", 1, LocCatID_West02, 0, "Midoro Swamp Container Piece location", "_MAGIC", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<MIDORO<SWAMP.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<SWAMP.");
_loc_num = Rando_add_location("_WestA_36", 1, LocCatID_West01, 0, "TROPHY location", "_TROPHY", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<TANTARI<DESERT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<CAVE.");
_loc_num = Rando_add_location("_WestA_37", 1, LocCatID_DMtn01, 0, "MIRROR location", "_MIRROR", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<CEMETERY.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS WHERE<A HERO<RESTS.");
_loc_num = Rando_add_location("_WestA_38", 1, LocCatID_West02, 0, "Royal Cemetery Container Piece location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<CEMETERY.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PLACE OF<ROYALTY.");
_loc_num = Rando_add_location("_WestA_3C", 1, LocCatID_West01, 0, "PBag: Upper North Castle Hallway", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS AT<NORTH<CASTLE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PLACE OF<ROYALTY.");
_loc_num = Rando_add_location("_WestA_3F", 1, LocCatID_West01, 0, "Parapa Shore Container Piece location", "_MAGIC", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<DESERT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS CLOSE<TO A<PALACE.");
_loc_num = Rando_add_location("_WestA_42", 1, LocCatID_West01, 0, "PBag: North Castle vertical climb challenge", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS AT<NORTH<CASTLE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PLACE OF<ROYALTY.");
_loc_num = Rando_add_location("_WestA_45", 1, LocCatID_DMtn01, 0, "PBag: Island between Death Mtn and Royal Cemetery", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS ON A<SANDY<ISLAND.");
_loc_num = Rando_add_location("_WestA_47", 1, LocCatID_West02, 0, "PBag: Secret tile Midoro Swamp near P2", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<SWAMP.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<LIES IN<SWAMPY<RUINS.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS CLOSE<TO A<PALACE.");
_loc_num = Rando_add_location("_WestA_48", 1, LocCatID_West01, 0, "PBag: Cave ruins under North Castle Lake", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<CAVE BELOW<A LAKE.");
_loc_num = Rando_add_location("_WestA_5A", 1, LocCatID_West02, 0, "FLOWER location", "_FLOWER", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS WHERE<FLOWERS<GROW.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<SWAMP CAVE");
_loc_num = Rando_add_location("_TownA_5F", 1, LocCatID_West02, 0, "Bagu Item location (NOTE)", "_NOTE", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HOUSE IN<THE WOODS.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOUSE.");
_loc_num = Rando_add_location("_WestA_60", 1, LocCatID_West02, 2, "Under Kings Tomb location (SHIELD)", "_SHIELD", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PLACE OF<ROYALTY.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<WAITS<UNDER A<TOMB.");
_loc_num = Rando_add_location("_DthMt_09", 1, LocCatID_DMtn01, 0, "Death Mtn Maze Container Piece location (MAGIC)", "_MAGIC", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<DEATH<MOUNTAIN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<A MAZE OF<CAVES.");
_loc_num = Rando_add_location("_DthMt_11", 1, LocCatID_DMtn01, 0, "Death Mtn Maze Container Piece location (HEART)", "_HEART", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<DEATH<MOUNTAIN.");
_loc_num = Rando_add_location("_DthMt_1A", 1, LocCatID_DMtn01, 0, "Death Mtn Hole Container Piece location", "_MAGIC", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<DEATH<MOUNTAIN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS UNDER<A BOULDER.");
_loc_num = Rando_add_location("_DthMt_15", 1, LocCatID_DMtn01, 0, "HAMMER location", "_HAMMER", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<DEATH<MOUNTAIN.");
_loc_num = Rando_add_location("_DthMt_24", 1, LocCatID_DMtn01, 0, "Death Mtn Shoals Container Piece location", "_MAGIC", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<DEATH<MOUNTAIN.");
_loc_num = Rando_add_location("_DthMt_22", 1, LocCatID_DMtn01, 1, "Death Mtn 1up location", "_1UP", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<DEATH<MOUNTAIN.");
_loc_num = Rando_add_location("_DthMt_30", 1, LocCatID_DMtn01, 2, "Boulder Circle Reward location (RING)", "_RING", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<DEATH<MOUNTAIN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS UNDER A<CIRCLE OF<BOULDERS.");
_loc_num = Rando_add_location("_WestA_4D", 1, LocCatID_Sari01, 1, "PBag: West Saria River Waterfall", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS AT THE<TOP OF A<WATERFALL.");
_loc_num = Rando_add_location("_WestA_54", 1, LocCatID_Sari01, 1, "MEAT location", "_MEAT", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<MIDDLE OF<A LAKE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<LIES ON A<FALLEN<TREE.");
_loc_num = Rando_add_location("_WestA_55", 1, LocCatID_Sari01, 1, "PBag: Forest above Saria Lake", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<WATERY<FOREST.");
_loc_num = Rando_add_location("_WestA_2F", 1, LocCatID_NIsl01, 0, "PBag: Island N of Tantari Desert", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<LIES IN<THE FAR<NORTH.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEXT TO<A TREE<OF BATS.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS ON AN<ISLAND.");
_loc_num = Rando_add_location("_WestA_44", 1, LocCatID_NIsl01, 0, "PBag: Sea Cave N end of Ruto Mtns", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SEASIDE<CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<WATERY<CAVE.");
_loc_num = Rando_add_location("_EastA_20", 1, LocCatID_NIsl01, 0, "North Isl Container Piece location", "_HEART", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<LIES IN<THE FAR<NORTH.");
_loc_num = Rando_add_location("_EastA_63", 1, LocCatID_NIsl01, 1, "Whale Isl Item location (BOOK)", "_BOOK", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<LIES IN<THE FAR<NORTH.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "ANJUS<FRIEND<HOLDS THE<&.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOUSE.");
_loc_num = Rando_add_location("_WestA_FF", 1, LocCatID_RMtn01, 0, "Ruto Mtn Container Piece location", "_MAGIC", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN SOME<MOUNTAIN<RUINS.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<RUTO<MOUNTAINS.");
_loc_num = Rando_add_location("_WestA_F4", 1, LocCatID_RMtn01, 1, "PBag: N Ruto Mtn Ruins Plaforming Challenge", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN SOME<MOUNTAIN<RUINS.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<RUTO<MOUNTAINS.");
_loc_num = Rando_add_location("_WestA_FE", 1, LocCatID_RMtn01, 1, "PBag: N Ruto Mtn Ruins Rocky Alcove", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN SOME<MOUNTAIN<RUINS.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<RUTO<MOUNTAINS.");
_loc_num = Rando_add_location("_WestA_FA", 1, LocCatID_RMtn01, 1, "RescueFairy Location", "_RFAIRY", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN SOME<MOUNTAIN<RUINS.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<RUTO<MOUNTAINS.");
_loc_num = Rando_add_location("_EastA_16", 1, LocCatID_Kasu01, 0, "River Devil Lake Container Piece location", "_MAGIC", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS ON A<LAKE NEAR<A SWAMP.");
_loc_num = Rando_add_location("_EastA_0C", 1, LocCatID_Kasu01, 0, "PBag: Kasuto Swamp cave", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<CAVE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<SWAMP CAVE");
_loc_num = Rando_add_location("_EastA_33", 1, LocCatID_Kasu01, 0, "PBag: Secret tile Kasuto Swamp", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<SWAMP.");
_loc_num = Rando_add_location("_EastA_2C", 1, LocCatID_Kasu01, 0, "PBag: Secret forest tile NE of P6", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN SOME<RUINS IN<A FOREST.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR A<HIDDEN<PALACE.");
_loc_num = Rando_add_location("_EastA_34", 1, LocCatID_Kasu01, 0, "Seashore-Desert Container-Piece location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<DESERT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS NEAR A<HIDDEN<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS CLOSE<TO A<PALACE.");
_loc_num = Rando_add_location("_EastA_15", 1, LocCatID_Kasu01, 0, "Kasuto-Lake shoals", "_MAGIC", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<MIDDLE OF<A LAKE.");
if (QUEST_NUM == 2)
{
    _loc_num = Rando_add_location("_EastA_76", 1, LocCatID_DragMr, 2, "PBag: Raft ride in the sea", "_PBAG", 1);
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
    _a = 0;
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<LIES OVER<A ROUGH<SEA.");
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS OUT IN<THE OCEAN.");
}
if (QUEST_NUM == 2)
{
    _loc_num = Rando_add_location("_EastA_90", 2, LocCatID_DragMr, 3, "PBag: Dragmire shoals location", "_PBAG", 1);
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
    _a = 0;
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS ON THE<DRAGMIRE<SHOALS.");
}
if (QUEST_NUM == 2)
{
    _loc_num = Rando_add_location("_EastA_A8", 1, LocCatID_DragMr, 3, "MASK location", "_MASK", 1);
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
    _a = 0;
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "PUSH SOME<STATUES<TO GET THE<&.");
}
if (QUEST_NUM == 2)
{
    _loc_num = Rando_add_location("_EastA_A8", 2, LocCatID_DragMr, 3, "PBag: MASK room, bag 1", "_PBAG", 1);
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
    _a = 0;
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "PUSH SOME<STATUES<TO GET THE<&.");
}
if (QUEST_NUM == 2)
{
    _loc_num = Rando_add_location("_EastA_A8", 3, LocCatID_DragMr, 3, "PBag: MASK room, bag 2", "_PBAG", 2);
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
    _a = 0;
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "PUSH SOME<STATUES<TO GET THE<&.");
}
_loc_num = Rando_add_location("_TownA_61", 1, LocCatID_Town01, 0, "JUMP spell room", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
if (!TownLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<MOUNTAIN<TOWN.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS WHERE<MAGIC IS<TAUGHT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<BASEMENT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_90", 1, LocCatID_Town01, 0, "Target Minigame location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<RIVER<TOWN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<CAN ONLY<BE WON.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOUSE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_63", 1, LocCatID_Town01, 0, "PBag: FAIRY spell room", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
if (!TownLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<A HARBOR<TOWN.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS WHERE<MAGIC IS<TAUGHT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<BASEMENT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_89", 1, LocCatID_Town01, 0, "Nabooru MAP item location", "_MAP1", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<CAN ONLY<BE BOUGHT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOUSE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_6E", 1, LocCatID_Town01, 0, "PBag: Nabooru Chimney PBag location", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GO DOWN A<CHIMNEY<FOR THE<&.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOUSE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_6F", 1, LocCatID_Town01, 0, "Mido Fairy Container Piece location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
if (!TownLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<A HARBOR<TOWN.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS A<FAIRYS<REWARD.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOUSE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_65", 1, LocCatID_Town01, 1, "PBag: FIRE spell room", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS WHERE<MAGIC IS<TAUGHT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<BASEMENT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_91", 1, LocCatID_Town01, 0, "Darunia Minigame Reward location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<MOUNTAIN<TOWN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<CAN ONLY<BE WON.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOUSE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_6A", 1, LocCatID_Town01, 0, "BRACELET location", "_BRACELET", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<FOREST<TOWN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<BASEMENT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_6A", 2, LocCatID_Town01, 0, "PBag: BRACELET room", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<FOREST<TOWN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<BASEMENT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_68", 1, LocCatID_Town01, 0, "New Kasuto Quest Reward location", "_MAGIC", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<FOREST<TOWN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<BASEMENT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_88", 1, LocCatID_Town01, 0, "New Kasuto MAP item location", "_MAP2", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<FOREST<TOWN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<CAN ONLY<BE BOUGHT.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOUSE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_TownA_5C", 1, LocCatID_Town01, 0, "Old Kasuto magic piece location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<HOUSE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<DEAD TOWN.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<TOWN.");
_loc_num = Rando_add_location("_PalcA_00", 1, LocCatID_Dngn01, 0, "P1 Container Piece location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PARAPA<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<PARAPA<DESERT.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HORSEHEAD<STOLE THE<&.");
}
_loc_num = Rando_add_location("_PalcA_08", 1, LocCatID_Dngn01, 0, "P1 Item location", "_CANDLE", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PARAPA<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<PARAPA<DESERT.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HORSEHEAD<STOLE THE<&.");
}
_loc_num = Rando_add_location("_PalcA_01", 1, LocCatID_Dngn01, 0, "P1 Key 1", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PARAPA<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<PARAPA<DESERT.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HORSEHEAD<STOLE THE<&.");
}
_loc_num = Rando_add_location("_PalcA_02", 1, LocCatID_Dngn01, 0, "P1 Key 2", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PARAPA<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<PARAPA<DESERT.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HORSEHEAD<STOLE THE<&.");
}
_loc_num = Rando_add_location("_PalcA_03", 1, LocCatID_Dngn01, 0, "P1 Key 3", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PARAPA<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<PARAPA<DESERT.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HORSEHEAD<STOLE THE<&.");
}
_loc_num = Rando_add_location("_PalcB_00", 1, LocCatID_Dngn01, 0, "PBag: P2 entrance", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MIDORO<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<WATERY<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SWAMP<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HELMETHEAD<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcB_15", 1, LocCatID_Dngn01, 0, "P2 Container Piece location", "_MAGIC", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MIDORO<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SWAMP<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HELMETHEAD<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcB_06", 1, LocCatID_Dngn01, 0, "P2 Item location", "_GLOVE", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MIDORO<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SWAMP<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HELMETHEAD<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcB_16", 1, LocCatID_Dngn01, 0, "P2 1up location", "_1UP", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MIDORO<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SWAMP<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HELMETHEAD<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcB_03", 1, LocCatID_Dngn01, 0, "P2 Key 1", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MIDORO<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SWAMP<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HELMETHEAD<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcB_09", 1, LocCatID_Dngn01, 0, "P2 Key 2", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MIDORO<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SWAMP<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HELMETHEAD<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcB_0E", 1, LocCatID_Dngn01, 0, "P2 Key 3", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MIDORO<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SWAMP<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HELMETHEAD<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcB_10", 1, LocCatID_Dngn01, 0, "P2 Key 4", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MIDORO<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<SWAMP<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "HELMETHEAD<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcC_13", 1, LocCatID_Dngn01, 0, "P3 Container Piece location", "_HEART", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcC_12", 1, LocCatID_Dngn01, 0, "P3 Item location", "_RAFT", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcC_04", 2, LocCatID_Dngn01, 0, "PBag: P3 under blocks next to key", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcC_07", 2, LocCatID_Dngn01, 0, "PBag: Mau Spawner room", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcC_08", 1, LocCatID_Dngn01, 0, "PBag: Locked by upthrust", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcC_0C", 1, LocCatID_Dngn01, 0, "PBag: On blocks on top of pillar", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcC_0D", 1, LocCatID_Dngn01, 0, "PBag: Room left of Rebonack", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcC_04", 1, LocCatID_Dngn01, 0, "P3 Key 1", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcC_06", 1, LocCatID_Dngn01, 0, "P3 Key 2", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcC_07", 1, LocCatID_Dngn01, 0, "P3 Key 3", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcC_0A", 1, LocCatID_Dngn01, 0, "P3 Key 4", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<ISLAND<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "REBONACK<HOVERS<OVER THE<&.");
}
_loc_num = Rando_add_location("_PalcD_10", 1, LocCatID_Dngn01, 0, "P4 Item location", "_BOOTS", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_09", 1, LocCatID_Dngn01, 0, "P4 Container Piece location", "_MAGIC", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_01", 2, LocCatID_Dngn01, 0, "PBag: 2 Doomknockers and a key", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_04", 1, LocCatID_Dngn01, 0, "PBag: Room with 3 Stalfos and spiketraps", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_0B", 1, LocCatID_Dngn01, 0, "PBag: Room with blocks on top of pillars", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_0F", 1, LocCatID_Dngn01, 0, "PBag: Pit room left of BOOTS", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_01", 1, LocCatID_Dngn01, 0, "P4 Key 1", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_02", 1, LocCatID_Dngn01, 0, "P4 Key 2", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_07", 1, LocCatID_Dngn01, 0, "P4 Key 3", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_0A", 1, LocCatID_Dngn01, 0, "P4 Key 4", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_11", 1, LocCatID_Dngn01, 0, "P4 Key 5", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcD_14", 1, LocCatID_Dngn01, 0, "P4 Key 6", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<MAZE ISL<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE ON<AN ISLAND.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "CAROCK<GUARDS THE<&.");
}
_loc_num = Rando_add_location("_PalcE_0A", 1, LocCatID_Dngn01, 0, "P5 Container Piece location", "_MAGIC", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_1A", 1, LocCatID_Dngn01, 1, "P5 Item location", "_FLUTE", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_00", 1, LocCatID_Dngn01, 0, "PBag: P5 Entrance", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_0B", 1, LocCatID_Dngn01, 0, "PBag: Locked by upthrust and GLOVE 1", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_0C", 1, LocCatID_Dngn01, 0, "PBag: JUMP locked above elevator", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_12", 1, LocCatID_Dngn01, 0, "PBag: JUMP or STABUP locked on top of blocks", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING3);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_13", 2, LocCatID_Dngn01, 0, "PBag: Locked by upthrust and GLOVE 2", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_02", 1, LocCatID_Dngn01, 0, "P5 Key 1", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_08", 1, LocCatID_Dngn01, 0, "P5 Key 2", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_0F", 1, LocCatID_Dngn01, 1, "P5 Key 3", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_13", 1, LocCatID_Dngn01, 0, "P5 Key 4", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcE_1D", 1, LocCatID_Dngn01, 1, "P5 Key 5", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<PALACE ON<THE SEA.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<PALACE IN<THE WATER.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "GOOMA SITS<ON THE<&.");
}
_loc_num = Rando_add_location("_PalcF_08", 1, LocCatID_Dngn01, 0, "P6 Item location", "_CROSS", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_1A", 1, LocCatID_Dngn01, 1, "PBag: P6 Bottom room of pit to boss", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_01", 2, LocCatID_Dngn01, 0, "PBag: GLOVE locked 1", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_02", 1, LocCatID_Dngn01, 0, "PBag: GLOVE and STABUP locked 1", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_06", 1, LocCatID_Dngn01, 0, "PBag: GLOVE locked 2", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_0A", 1, LocCatID_Dngn01, 0, "PBag: Room with Atta", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_0C", 1, LocCatID_Dngn01, 0, "PBag: Endless pit 3", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_12", 1, LocCatID_Dngn01, 0, "P6 Container Piece location", "_MAGIC", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_13", 2, LocCatID_Dngn01, 0, "PBag: Falling key room", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_17", 2, LocCatID_Dngn01, 0, "PBag: Under blocks with Mau Spawner", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING4);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_1C", 1, LocCatID_Dngn01, 0, "PBag: Room below Kakusu room", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_01", 1, LocCatID_Dngn01, 0, "P6 Key 1", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_09", 1, LocCatID_Dngn01, 0, "P6 Key 2", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_0B", 1, LocCatID_Dngn01, 0, "P6 Key 3", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
FallingKey_RM_NAME = "_PalcF_13";
_loc_num = Rando_add_location(FallingKey_RM_NAME, 1, LocCatID_Dngn01, 0, "P6 Key 4 (falling key)", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_17", 1, LocCatID_Dngn01, 0, "P6 Key 5", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcF_1F", 1, LocCatID_Dngn01, 0, "P6 Key 6", "_KEY", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN<3 EYE ROCK<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<DESERT<PALACE.");
}
if (!DungeonLocations_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN A<HIDDEN<PALACE.");
}
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<TOOK THE<PLACE OF A<KEY.");
if (!DungeonBoss_WILL_RANDOMIZE)
{
    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "BARBA<WATCHES<THE<&.");
}
_loc_num = Rando_add_location("_PalcG_3A", 1, LocCatID_Dngn01, 3, "Great Palace Item location (SKELETON KEY)", "_ALLKEY", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
switch (QUEST_NUM)
{
    case 1:
        _loc_num = Rando_add_location("_PalcG_29", 1, LocCatID_Dngn01, 2, "Great Palace 1up location", "_1UP", 1);
        break;
    case 2:
        _loc_num = Rando_add_location("_PalcG_29", 3, LocCatID_Dngn01, 2, "Great Palace 1up location (2ND QUEST PBAG)", "_PBAG", 2);
        break;
}
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
_loc_num = Rando_add_location("_PalcG_29", 2, LocCatID_Dngn01, 3, "PBag: Room with 1up doll", "_PBAG", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
_loc_num = Rando_add_location("_PalcG_04", 1, LocCatID_Dngn01, 1, "PBag: Dead end room right of 1st elevator", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING5);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
_loc_num = Rando_add_location("_PalcG_0B", 1, LocCatID_Dngn01, 1, "PBag: Room with 2 Fokkeru and a pit down under block bridge", "_PBAG", 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING5);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
_loc_num = Rando_add_location("_PalcG_2D", 1, LocCatID_Dngn01, 3, "PBag: L7 room left side", "_PBAG", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
_loc_num = Rando_add_location("_PalcG_2D", 2, LocCatID_Dngn01, 2, "PBag: Pit down room to Thunderbird path 2", "_PBAG", 2);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
_loc_num = Rando_add_location("_PalcG_2F", 1, LocCatID_Dngn01, 2, "PBag: Location right of L7 room", "_PBAG", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
_loc_num = Rando_add_location("_PalcG_30", 1, LocCatID_Dngn01, 2, "PBag: Room below L7 room", "_PBAG", 1, 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
_loc_num = Rando_add_location("_PalcG_3C", 1, LocCatID_Dngn01, 0, "PBag: Next to fast travel", "_PBAG", 1, 1);
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_ALLKEY" + "_Rating", _ALLKEY_RATING5);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
_loc_num = Rando_add_location("_PalcG_42", 1, LocCatID_Dngn01, 3, "PBag: Dead end room below top right falling blocks room", "_PBAG", 1);
_a = 0;
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "&<IS IN THE<GREAT<PALACE.");
ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Hint" + hex_str(++_a), "THE<&<IS IN A<PALACE.");
var _datakey = "_Spell_Location";
_loc_num = Rando_add_location("_TownA_60", 1, LocCatID_Town01, 0, _datakey + "_Rauru", "_Spell", 1);
_loc_num = Rando_add_location("_TownA_61", 1, LocCatID_Town01, 0, _datakey + "_Ruto", "_Spell", 1);
_loc_num = Rando_add_location("_TownA_62", 1, LocCatID_Town01, 0, _datakey + "_Saria", "_Spell", 1);
_loc_num = Rando_add_location("_TownA_63", 1, LocCatID_Town01, 0, _datakey + "_Mido", "_Spell", 1);
_loc_num = Rando_add_location("_TownA_65", 1, LocCatID_Town01, 0, _datakey + "_Nabooru", "_Spell", 1);
_loc_num = Rando_add_location("_TownA_66", 1, LocCatID_Town01, 0, _datakey + "_Darunia", "_Spell", 1);
_loc_num = Rando_add_location("_TownA_69", 1, LocCatID_Town01, 0, _datakey + "_New_Kasuto", "_Spell", 1);
_loc_num = Rando_add_location("_TownA_6B", 1, LocCatID_Town01, 0, _datakey + "_Old_Kasuto", "_Spell", 1);
if (QUEST_NUM == 2)
{
    _loc_num = Rando_add_location("_TownB_60", 1, LocCatID_Town01, 0, _datakey + "_Bulblin", "_Spell", 1);
}
Location_COUNT = val(ds_map_find_value(dm_LOCATIONS, "_Total_Location_Count"));
ds_map_set(dm_save_data, "_Total_Location_Count", Location_COUNT);
ItemLocation_COUNT = val(ds_map_find_value(dm_LOCATIONS, "_Item_Location_Count"));
ds_map_set(dm_save_data, "_Item_Location_Count", ItemLocation_COUNT);
PBagLocation_COUNT = val(ds_map_find_value(dm_LOCATIONS, "_PBAG_Location_Count"));
ds_map_set(dm_save_data, "_PBAG_Location_Count", PBagLocation_COUNT);
SpellLocation_COUNT = val(ds_map_find_value(dm_LOCATIONS, "_Spell_Location_Count"));
ds_map_set(dm_save_data, "_Spell_Location_Count", SpellLocation_COUNT);
KeyLocation_COUNT = val(ds_map_find_value(dm_LOCATIONS, "_Key_Location_Count"));
ds_map_set(dm_save_data, "_Key_Location_Count", KeyLocation_COUNT);
if (DEBUG)
{
    sdm("Location_COUNT $" + hex_str(Location_COUNT) + ", " + "ItemLocation_COUNT $" + hex_str(ItemLocation_COUNT) + ", " + "PBagLocation_COUNT $" + hex_str(PBagLocation_COUNT) + ", " + "SpellLocation_COUNT $" + hex_str(SpellLocation_COUNT) + ", " + "KeyLocation_COUNT $" + hex_str(KeyLocation_COUNT));
    sdm("");
}
var _dl_scenes = ds_list_create();
var _dl_multiple_locations_scenes = ds_list_create();
var _total_location_COUNT = ds_list_size(dl_location_NUMS);
for (var _i = 0; _i < _total_location_COUNT; _i++)
{
    _loc_num = ds_list_find_value(dl_location_NUMS, _i);
    if (ds_list_find_index(dl_spell_location_NUMS, _loc_num) != -1)
    {
        continue;
    }
    var _rm_name = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Name"), "_Location_Num" + hex_str(_loc_num) + "_Rm" + "_Name" + " undefined");
    var _item_type = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Item" + "_Base" + "_Key"), "_Location_Num" + hex_str(_loc_num) + "_Item" + "_Type" + " undefined");
    var _num1 = val(ds_map_find_value(dm_LOCATIONS, hex_str(_loc_num) + "_Rm" + "_Item" + "_Base" + "_Key" + "_Num"));
    if (ds_list_find_index(_dl_scenes, _rm_name) == -1)
    {
        ds_list_add(_dl_scenes, _rm_name);
    }
    else if (ds_list_find_index(_dl_multiple_locations_scenes, _rm_name) == -1)
    {
        ds_list_add(_dl_multiple_locations_scenes, _rm_name);
    }
    var _num = 0;
    var _count = val(ds_map_find_value(g.dm_spawn, get_spawn_datakey(_rm_name, "_PRIO", -1)));
    for (var _j = 0; _j < _count; _j++)
    {
        var _spawn_datakey = get_spawn_datakey(_rm_name, "_PRIO", _j);
        var _obj = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_obj_idx"), -4);
        if (_obj)
        {
            _datakey = ds_map_find_value(g.dm_ITEM, object_get_name(_obj) + "_Item" + "_Type");
            if (!is_undefined(_datakey) && _item_type == _datakey)
            {
                _num++;
                if (_num == _num1)
                {
                    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Spawn" + "_Datakey", _spawn_datakey);
                    var _item_id = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Item" + "_ID"), "undefined.. g.dm_spawn[?_spawn_datakey+STR_Item+STR_ID]");
                    ds_map_set(dm_LOCATIONS, hex_str(_loc_num) + "_Item" + "_ID", _item_id);
                    ds_map_set(dm_LOCATIONS, string(_item_id) + "_Location" + "_Num", _loc_num);
                    if (ds_list_find_index(dl_item_location_NUMS, _loc_num) != -1)
                    {
                        ds_list_add(dl_ITEMS, _item_id);
                    }
                    else if (ds_list_find_index(dl_pbag_location_NUMS, _loc_num) != -1)
                    {
                        ds_list_add(dl_PBAGS, _item_id);
                    }
                    else if (ds_list_find_index(dl_key_location_NUMS, _loc_num) != -1)
                    {
                        ds_list_add(dl_KEYS, _item_id);
                    }
                    break;
                }
            }
        }
    }
}
ds_list_destroy(_dl_multiple_locations_scenes);
_dl_multiple_locations_scenes = undefined;
ds_list_destroy(_dl_scenes);
_dl_scenes = undefined;
