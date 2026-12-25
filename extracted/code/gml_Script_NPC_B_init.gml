GO_sprite_init(NPC_get_init_sprite(id));
update_body_hb_1a();
var _a = 1;
sub_state_IDLE = _a++;
sub_state_OFFER = _a++;
sub_state_LOWP = _a++;
sub_state_UNLOCK = _a++;
sub_state_WALK_PC = _a++;
sub_state_PRE_GAME1 = _a++;
sub_state_PRE_GAME2 = _a++;
sub_state_GAME = _a++;
sub_state_POST_GAME1 = _a++;
sub_state_POST_GAME2 = _a++;
sub_state_POST_GAME3 = _a++;
sub_state_POST_GAME4 = _a++;
sub_state_RESULT = _a++;
sub_state_DONE = _a++;
sub_state = sub_state_IDLE;
hspd = 0;
dialogue_ver = "A";
game_requested = 0;
COST = 0;
Minigame_timer = 0;
Minigame_DUR1 = 3600;
Minigame_display_timer_can_draw = 0;
MINIGAME_OBJ = -4;
MINIGAME_VER = 1;
minigame_inst = 0;
MINIGAME_X = 0;
PRIZE_AREA_CLMS = 6;
PRIZE_AREAS_PAD = 5;
PRIZE_1_OBJ = -4;
PRIZE_1_VER = 1;
prize_1_inst = -4;
PRIZE_1_CLM = 5;
PRIZE_2_OBJ = -4;
PRIZE_2_VER = 1;
prize_2_inst = -4;
PRIZE_2_CLM = PRIZE_1_CLM + PRIZE_AREA_CLMS + PRIZE_AREAS_PAD;
PRIZE_3_OBJ = -4;
PRIZE_3_VER = 1;
prize_3_inst = -4;
PRIZE_3_CLM = PRIZE_2_CLM + PRIZE_AREA_CLMS + PRIZE_AREAS_PAD;
prize_obj = 0;
prize_ver = 0;
prize_num = 0;
POINTS_PRIZE_1 = 0;
POINTS_PRIZE_2 = 0;
POINTS_PRIZE_3 = 0;
switch (ver)
{
    case 1:
        MINIGAME_OBJ = 268;
        MINIGAME_VER = 1;
        minigame_inst = 0;
        MINIGAME_X = 512;
        POINTS_PRIZE_1 = 0;
        POINTS_PRIZE_2 = POINTS_PRIZE_1 + 2;
        POINTS_PRIZE_3 = max(POINTS_PRIZE_1 + 4, POINTS_PRIZE_2 + 2);
        var _Y = (g.rm_row0 + 8) << 3;
        var _w = PRIZE_AREA_CLMS << 3;
        var _x = PRIZE_1_CLM << 3;
        PRIZE_1_OBJ = 191;
        PRIZE_1_VER = 3;
        with (Item)
        {
            if (wINw(xc, 1, _x, _w))
            {
                other.PRIZE_1_OBJ = object_index;
                other.PRIZE_1_VER = ver;
                other.prize_1_inst = id;
                break;
            }
        }
        _w = val(ds_map_find_value(g.dm_go_prop, object_get_name(PRIZE_1_OBJ) + "_Placement_spr"), 529);
        _w = sprite_get_width(_w);
        _x = ((PRIZE_1_CLM << 3) + ((PRIZE_AREA_CLMS << 3) >> 1)) - (_w >> 1);
        if (prize_1_inst)
        {
            set_xlyt(prize_1_inst, _x, _Y);
        }
        else
        {
            prize_1_inst = GameObject_create(_x, _Y, PRIZE_1_OBJ, PRIZE_1_VER);
        }
        PRIZE_2_OBJ = 191;
        PRIZE_2_VER = 2;
        _w = val(ds_map_find_value(g.dm_go_prop, object_get_name(PRIZE_2_OBJ) + "_Placement_spr"), 529);
        _w = sprite_get_width(_w);
        _x = ((PRIZE_2_CLM << 3) + ((PRIZE_AREA_CLMS << 3) >> 1)) - (_w >> 1);
        prize_2_inst = GameObject_create(_x, _Y, PRIZE_2_OBJ, PRIZE_2_VER);
        PRIZE_3_OBJ = 191;
        PRIZE_3_VER = 1;
        _w = val(ds_map_find_value(g.dm_go_prop, object_get_name(PRIZE_3_OBJ) + "_Placement_spr"), 529);
        _w = sprite_get_width(_w);
        _x = ((PRIZE_3_CLM << 3) + ((PRIZE_AREA_CLMS << 3) >> 1)) - (_w >> 1);
        prize_3_inst = GameObject_create(_x, _Y, PRIZE_3_OBJ, PRIZE_3_VER);
        COST = 60;
        change_pal(strReplaceAt(p.pal_rm_new, get_pal_col_pos(palidx, "B"), global.PAL_CHAR_PER_COLOR, color_str(p.C_YLW4)));
        change_pal(strReplaceAt(p.pal_rm_new, get_pal_col_pos(palidx, "K"), global.PAL_CHAR_PER_COLOR, color_str(p.C_YLW4)));
        break;
    case 2:
        MINIGAME_OBJ = 268;
        MINIGAME_VER = 2;
        minigame_inst = 0;
        MINIGAME_X = 512;
        POINTS_PRIZE_1 = 0;
        POINTS_PRIZE_2 = 4;
        PRIZE_1_OBJ = 181;
        PRIZE_1_VER = 1;
        COST = 20;
        COST = 0;
        break;
    case 3:
        scr_draw = 886;
        PRIZE_1_OBJ = 191;
        PRIZE_1_VER = 5;
        if (!instance_exists(Item))
        {
            GameObject_create(440, 112, PRIZE_1_OBJ, PRIZE_1_VER);
        }
        COST = 80;
        var _x = 224;
        var _y = ((g.rm_rows - 32) + 18) << 3;
        MINIGAME_X = 288;
        Goal_XL = 392;
        Goal_YB = 128;
        Minigame_DUR1 = 3600;
        SND_GAME_START = get_audio_theme_track("_Encounter_Enter");
        SND_GAME_DONE = get_audio_theme_track("_Encounter_Leave");
        MUS_GAME_THEME = "_Minigame01";
        MUS_GAME_ACTIVE = get_audio_theme_track(MUS_GAME_THEME);
        change_pal(strReplaceAt(p.pal_rm_new, get_pal_col_pos(palidx, "B"), global.PAL_CHAR_PER_COLOR, color_str(p.C_YLW4)));
        change_pal(strReplaceAt(p.pal_rm_new, get_pal_col_pos(palidx, "K"), global.PAL_CHAR_PER_COLOR, color_str(p.C_YLW4)));
        break;
    case 4:
        break;
}
