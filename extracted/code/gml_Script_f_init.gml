var _START_TIME = current_time;
show_debug_message("");
show_debug_message("f_init() START");
depth = -279;
SDNAME_saveCreated = "save_created";
SDNAME_save_name = "save_name";
SDNAME_questNum = "quest_num";
SDNAME_deathCount = "death_count";
SDNAME_level_atk = "level_atk";
SDNAME_level_mag = "level_mag";
SDNAME_level_lif = "level_lif";
SDNAME_cont_pieces_hp = "cont_pieces_hp";
SDNAME_cont_pieces_mp = "cont_pieces_mp";
SDNAME_spells = "spells";
SDNAME_items = "items";
SDNAME_skills = "skills";
SDNAME_crystals = "crystals";
SDNAME_kakusu = "kakusu";
SDNAME_takenKeys = "keys";
SDNAME_openedLocks = "locks";
SDNAME_takenPBags = "pbags";
SDNAME_linkDolls = "link_dolls";
SDNAME_quests = "quests";
SDNAME_exploredRooms = "visited_rooms";
SDNAME_fastTravel = "fast_travel";
SDNAME_volume_sound = "_volume_sound";
SDNAME_volume_music = "_volume_music";
dl_FILE_NAME_PREFIX = ds_list_create();
dl_file_names = ds_list_create();
for (var _i = 0; _i < 3; _i++)
{
    ds_list_add(dl_FILE_NAME_PREFIX, "SaveFile_" + string(_i + 1));
    ds_list_add(dl_file_names, ds_list_find_value(dl_FILE_NAME_PREFIX, _i) + ".txt");
}
global.dm_save_file = ds_map_create();
global.dm_save_file_data = ds_map_create();
for (var _i = 0; _i < 3; _i++)
{
    var _file_data = "";
    var _file_name = ds_list_find_value(dl_file_names, _i);
    if (file_exists(_file_name))
    {
        var _file = file_text_open_read(working_directory + _file_name);
        _file_data = file_text_read_string(_file);
        file_text_close(_file);
        ds_map_set(global.dm_save_file_data, "_Save_File" + hex_str(_i + 1) + "_Encoded", _file_data);
    }
}
global.dm_save_file_settings = ds_map_create();
dl_save_names = ds_list_create();
for (var _i = 0; _i < 3; _i++)
{
    ds_list_add(dl_save_names, get_saved_value(_i + 1, SDNAME_save_name, string_repeat(" ", 8)));
}
file_num = -1;
quest_num = 1;
game_completed_count = 0;
death_count = 0;
level_atk = 1;
level_mag = 1;
level_lif = 1;
CONT_MIN = 3;
CONT_MAX = 9;
CONT_PIECE_PER = 3;
CONT_PIECE_MAX = CONT_MAX * CONT_PIECE_PER;
CONT_MIN_HP = CONT_MIN;
CONT_MAX_HP = CONT_MAX;
CONT_PIECE_PER_HP = CONT_PIECE_PER;
CONT_PIECE_MIN_HP = CONT_MIN_HP * CONT_PIECE_PER_HP;
CONT_PIECE_MAX_HP = CONT_MAX_HP * CONT_PIECE_PER_HP;
CONT_MIN_MP = CONT_MIN;
CONT_MAX_MP = CONT_MAX;
CONT_PIECE_PER_MP = CONT_PIECE_PER;
CONT_PIECE_MIN_MP = CONT_MIN_MP * CONT_PIECE_PER_MP;
CONT_PIECE_MAX_MP = CONT_MAX_MP * CONT_PIECE_PER_MP;
HP_MAX = CONT_MAX_HP * 32;
MP_MAX = CONT_MAX_MP * 32;
CONT_PIECES_HP_DEF = "";
for (var _i = 1; _i <= CONT_MIN_HP; _i++)
{
    for (var _j = 1; _j <= CONT_PIECE_PER_HP; _j++)
    {
        CONT_PIECES_HP_DEF += (hex_str(_i) + hex_str(_j));
    }
}
cont_pieces_hp = CONT_PIECES_HP_DEF;
CONT_PIECES_MP_DEF = "";
for (var _i = 1; _i <= CONT_MIN_MP; _i++)
{
    for (var _j = 1; _j <= CONT_PIECE_PER_MP; _j++)
    {
        CONT_PIECES_MP_DEF += (hex_str(_i) + hex_str(_j));
    }
}
cont_pieces_mp = CONT_PIECES_MP_DEF;
CONT_PIECES_HP_DEF = cont_pieces_hp;
CONT_PIECES_MP_DEF = cont_pieces_mp;
hp = get_stat_max("_Heart");
mp = get_stat_max("_Magic");
spells = 0;
items = 0;
skills = 0;
_a = 1;
CuccoSkill_THRUST_D = _a;
_a = _a << 1;
CuccoSkill_THRUST_U = _a;
_a = _a << 1;
CuccoSkill_BREAK1 = _a;
_a = _a << 1;
CuccoSkill_PROJ1 = _a;
_a = _a << 1;
CuccoSkill_PROJ2 = _a;
_a = _a << 1;
Cucco_skills = 0;
dm_jars_DEFAULT = ds_map_create();
dm_jars = ds_map_create();
dm_1up_doll_DEFAULT = ds_map_create();
dm_1up_doll = ds_map_create();
dm_PBags_DEFAULT = ds_map_create();
dm_PBags = ds_map_create();
dm_keys_DEFAULT = ds_map_create();
dm_keys = ds_map_create();
key_count = 0;
dm_openedLocks = ds_map_create();
dm_kakusu = ds_map_create();
kakusu_count = 0;
dm_explored = ds_map_create();
dm_quests = ds_map_create();
dm_challenges = ds_map_create();
dm_rando_full = ds_map_create();
dm_rando = ds_map_create();
dm_rando_dungeon_tileset = ds_map_create();
init_save_data1();
BuildBridge_QUAL_DK = "_Bridge_Qualified";
quests = "";
crystals = 0;
LIVES_MAX = 99;
lives = g.STARTING_LIVES;
xp = 0;
xpPending = 0;
xpNext = 0;
xpDrain = 0;
dg_xp_next = ds_grid_create(3, 10);
ds_grid_set(dg_xp_next, 0, 0, 100);
ds_grid_set(dg_xp_next, 0, 1, 200);
ds_grid_set(dg_xp_next, 0, 2, 500);
ds_grid_set(dg_xp_next, 0, 3, 1000);
ds_grid_set(dg_xp_next, 0, 4, 2000);
ds_grid_set(dg_xp_next, 0, 5, 3000);
ds_grid_set(dg_xp_next, 0, 6, 5000);
ds_grid_set(dg_xp_next, 0, 7, 8000);
ds_grid_set(dg_xp_next, 0, 8, 9900);
ds_grid_set(dg_xp_next, 0, 9, 9999);
ds_grid_set(dg_xp_next, 1, 0, 70);
ds_grid_set(dg_xp_next, 1, 1, 100);
ds_grid_set(dg_xp_next, 1, 2, 300);
ds_grid_set(dg_xp_next, 1, 3, 700);
ds_grid_set(dg_xp_next, 1, 4, 1200);
ds_grid_set(dg_xp_next, 1, 5, 2200);
ds_grid_set(dg_xp_next, 1, 6, 3500);
ds_grid_set(dg_xp_next, 1, 7, 6000);
ds_grid_set(dg_xp_next, 1, 8, 9500);
ds_grid_set(dg_xp_next, 1, 9, 9999);
ds_grid_set(dg_xp_next, 2, 0, 30);
ds_grid_set(dg_xp_next, 2, 1, 50);
ds_grid_set(dg_xp_next, 2, 2, 150);
ds_grid_set(dg_xp_next, 2, 3, 400);
ds_grid_set(dg_xp_next, 2, 4, 800);
ds_grid_set(dg_xp_next, 2, 5, 1500);
ds_grid_set(dg_xp_next, 2, 6, 2500);
ds_grid_set(dg_xp_next, 2, 7, 4000);
ds_grid_set(dg_xp_next, 2, 8, 9000);
ds_grid_set(dg_xp_next, 2, 9, 9999);
dg_xp_next_DEFAULT = ds_grid_create(0, 0);
ds_grid_copy(dg_xp_next_DEFAULT, dg_xp_next);
cont_run_dngn_num = 0;
cont_run_town_num = 0;
REEN_NEW_FILE = "_WestA_0000";
reen_new_run = REEN_NEW_FILE;
reen = reen_new_run;
show_debug_message("f_init() END. " + string(current_time - _START_TIME));
show_debug_message("");
