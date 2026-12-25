line_curr = undefined;
line_prev = undefined;
line_num = 0;
var _STR_1A = "rm_data_init_1a(";
var _STR_1B = "data_rm_1a(";
var _STR_2A = "data_exit(";
var _STR_3A = "data_spawn(";
var _STR_3B = "data_spawn_1a(";
var _STR_4A = "data_spawn_Item(";
var _STR_8A = "rm_num  = $";
var _rm_num = -1;
var _rm_name = undefined;
var _area = "area_PH";
strong_encounter_spawns = 0;
var _FILE_NAME = "other/automate_code01.txt";
if (!file_exists(_FILE_NAME))
{
    exit;
}
var _FILE = file_text_open_read(_FILE_NAME);
while (!file_text_eof(_FILE))
{
    if (!is_undefined(line_curr))
    {
        line_prev = line_curr;
    }
    line_curr = file_text_read_string(_FILE);
    file_text_readln(_FILE);
    line_num++;
    if (string_pos("area_", line_curr) && string_pos("=", line_curr))
    {
        var _str = string_copy(line_curr, string_pos("area_", line_curr), 7);
        switch (_str)
        {
            case "area_WA":
                _area = "_WestA_";
                break;
            case "area_EA":
                _area = "_EastA_";
                break;
            case "area_DM":
                _area = "_DthMt_";
                break;
            case "area_MI":
                _area = "_MazIs_";
                break;
            case "area_PA":
                _area = "_PalcA_";
                break;
            case "area_PB":
                _area = "_PalcB_";
                break;
            case "area_PC":
                _area = "_PalcC_";
                break;
            case "area_PD":
                _area = "_PalcD_";
                break;
            case "area_PE":
                _area = "_PalcE_";
                break;
            case "area_PF":
                _area = "_PalcF_";
                break;
            case "area_PG":
                _area = "_PalcG_";
                break;
            case "area_PH":
                _area = "_PalcH_";
                break;
            case "area_TA":
                _area = "_TownA_";
                break;
            case "area_TB":
                _area = "_TownB_";
                break;
        }
    }
    var _line_len = string_length(line_curr);
    if (_line_len)
    {
        if (_line_len == string_count(" ", line_curr))
        {
            line_curr = "";
        }
        else
        {
            var _pos = string_pos(_STR_8A, line_curr);
            if (_pos && _pos == 1)
            {
                if (!string_pos("//", line_curr) || string_pos("//", line_curr) > _pos)
                {
                    var _str = string_copy(line_curr, _pos + string_length(_STR_8A), 2);
                    _rm_num = str_hex(_str);
                    _rm_name = _area + hex_str(_rm_num);
                    strong_encounter_spawns = 0;
                }
            }
            else if (string_pos("STR_Enc_Strong", line_curr))
            {
                strong_encounter_spawns = 1;
                line_curr = "";
            }
            else
            {
                if (string_pos(_STR_1A, line_curr) || string_pos(_STR_1B, line_curr))
                {
                }
                if (string_pos(_STR_2A, line_curr))
                {
                }
                if (string_pos(_STR_3A, line_curr) || string_pos(_STR_3B, line_curr))
                {
                }
                if (string_pos(_STR_4A, line_curr))
                {
                }
                if (string_pos("set_rm_data(", line_curr) || string_pos("g.dm_rm[?rm+MapAreaName_DATAKEY]", line_curr))
                {
                    dev_automateRoomData1_5(line_curr, _rm_name);
                    continue;
                }
            }
        }
    }
    sdm(line_curr);
}
file_text_close(_FILE);
