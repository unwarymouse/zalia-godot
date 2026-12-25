repeat (1)
{
    show_debug_message("");
}
show_debug_message("obj_start_Create() START");
repeat (1)
{
    show_debug_message("");
}
var _START_TIME = current_time;
room_speed = 60;
global.delta_target = 1 / room_speed;
global.delta_actual = 0;
global.delta_multiplier = 0;
global.DB0 = 0;
global.App_frame_count = -1;
global.App_frame_count_can_draw = 0;
global.App_frame_count_unpaused = -1;
global.App_frame_count_unpaused_can_draw = 0;
global.Room_frame_count = -1;
global.Room_frame_count_can_draw = 0;
global.use_pal_swap = 1;
global.randomized = 0;
if (global.randomized)
{
    randomize();
}
else
{
    random_set_seed(0);
}
DURATION1 = 7;
counter = 0;
COLOR1 = 7631988;
var _version = -1;
var _dk_APP_VERSION = "app_version";
var _date = -1;
var _dk_SESSION_DATE = "session_date";
var _FILE_NAME0 = "AppData01.txt";
var _dm = -1;
if (file_exists(_FILE_NAME0))
{
    _file = file_text_open_read(working_directory + _FILE_NAME0);
    _file_data = file_text_read_string(_file);
    file_text_close(_file);
    _dm = json_decode(_file_data);
    if (_dm != -1)
    {
        _version = val(ds_map_find_value(_dm, _dk_APP_VERSION), _version);
        _date = val(ds_map_find_value(_dm, _dk_SESSION_DATE), _date);
    }
}
global.LAST_APP_SESSION_APP_VER = _version;
global.LAST_APP_SESSION_DATE = _date;
if (_dm == -1)
{
    _dm = ds_map_create();
}
ds_map_set(_dm, _dk_APP_VERSION, "1.7.12.0");
ds_map_set(_dm, _dk_SESSION_DATE, date_current_datetime());
var _file_data = json_encode(_dm);
var _file = file_text_open_write(working_directory + _FILE_NAME0);
file_text_write_string(_file, _file_data);
file_text_close(_file);
ds_map_destroy(_dm);
_dm = undefined;
instance_create(0, 0, Input);
instance_create(0, 0, g);
instance_create(0, 0, p);
instance_create(0, 0, Audio);
instance_create(0, 0, PauseMenu);
instance_create(0, 0, LevelUpMenu);
instance_create(0, 0, DialogueWindow);
instance_create(0, 0, OptionsMenu);
instance_create(0, 0, QuitAppMenu);
instance_create(0, 0, Surface);
instance_create(0, 0, f);
instance_create(0, 0, Overworld);
instance_create(0, 0, RoomData);
instance_create(0, 0, GameObjectData);
instance_create(0, 0, GameObjectMgr);
instance_create(0, 0, BurnableMgr);
PC_create(21, 0, 0);
init_save_files();
load_game_pref();
window_set_scale(g.WindowScale_scale);
instance_create(0, 0, FileSelect);
instance_create(0, 0, Dev_RmWarper);
instance_create(0, 0, Dev_StabToCheat);
g.surf.draw_clear_color = COLOR1;
var _DURATION = current_time - _START_TIME;
repeat (1)
{
    show_debug_message("");
}
show_debug_message("obj_start_Create() END. " + string(_DURATION));
repeat (1)
{
    show_debug_message("");
}
