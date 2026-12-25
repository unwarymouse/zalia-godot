if (g.town_num && g.town_name == "_Bulblin" && !global.pc.Disguise_enabled)
{
    state = 0;
    exit;
}
if (dialogue_datakey == val(ds_map_find_value(g.dm_rm, "MidoChurchDoor_DialogueDatakey")) && val(ds_map_find_value(f.dm_quests, "_MidoChurch_Open")))
{
    state = 0;
    exit;
}
if (is_ver(id, 136, 3) && f.items & 131072)
{
    state = 0;
    exit;
}
var _xl = xl;
var _yt = yt;
hspd = 0;
GROUND_Y = (((spawn_yt >> 8) + 1) << 8) - 24;
GROUND_Y = get_ground_y(x, GROUND_Y, -1, GROUND_Y);
var _BAGU = is_ver(id, 145, 1);
var _TALO = is_ver(id, 145, 12);
var _ACHE = is_ver(id, 145, 4);
var _BOT = is_ver(id, 145, 5);
var _MOBLN = is_ver(id, 145, 3);
var _SCROB = is_ver(id, 145, 8);
var _FAIRY = is_ver(id, 144, 1);
var _INVIS = is_ver(id, 136, 1);
var _SIGN = is_ver(id, 136, 2);
var _SPLSQ = object_index == NPC_C;
var _ZELDA = object_index == Zelda;
if (_SIGN)
{
    GO_depth_init(143);
}
else if (!isVal(object_index, 140, 141))
{
    GO_depth_init(-17);
}
_sprite = NPC_get_init_sprite(id);
if (_SIGN)
{
    _sprite = 533;
}
if (_INVIS)
{
    _sprite = 533;
}
if (_SPLSQ)
{
    _sprite = 533;
}
if (_MOBLN)
{
    _sprite = 415;
}
if (_FAIRY)
{
    _sprite = ds_list_find_value(g.dl_Fairy_SPRITES, 0);
}
GO_sprite_init(_sprite);
update_body_hb_1a();
if (_BAGU || _TALO || _FAIRY)
{
    NPC_catch_item();
    if (_TALO && val(ds_map_find_value(f.dm_quests, "_Talo_State")))
    {
        if (!is_undefined(Item_SPAWN_DATAKEY))
        {
            ds_map_set(f.dm_quests, "_Talo_State", 1);
        }
        else
        {
            ds_map_set(f.dm_quests, "_Talo_State", 2);
        }
    }
}
else if (_SIGN)
{
    if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Town_Locations")) && g.town_num && !is_undefined(g.town_name) && val(ds_map_find_value(f.dm_rando, "_Town_Rando" + g.town_name + "A"), g.town_name) != g.town_name && !val(ds_map_find_value(g.dm_rm, g.rm_name + "_Rando" + "_LandLocked")))
    {
        var _datakey = "_Town_Sign_Dialogue_Datakey";
        dialogue_datakey = val(ds_map_find_value(f.dm_rando, _datakey + g.town_name), dialogue_datakey);
        if (dialogue_datakey == ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, _datakey + "_Old_Kasuto"))
        {
            dialogue_datakey = val(ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, _datakey + "_Old_Kasuto" + "B"), dialogue_datakey);
        }
    }
}
else if (_SPLSQ)
{
    HylianText_read = 0;
    var _a = 1;
    SUB_STATE_SEQ = _a++;
    SUB_STATE_CMPL1 = _a++;
    SUB_STATE_CMPL2 = _a++;
    SUB_STATE_CMPL3 = _a++;
    SUB_STATE_DONE = _a++;
    sub_state = SUB_STATE_SEQ;
    var _datakey = dialogue_datakey + "_Spell" + "_Sequence";
    var _val = hex_str(128);
    _val += hex_str(128);
    _val += hex_str(128);
    _val += hex_str(128);
    _val = val(ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, _datakey), _val);
    SPELL_SEQ = _val;
    SpellHist_COUNT1 = ds_list_size(g.dl_spell_history);
    SpellSeq_COUNT = string_length(SPELL_SEQ) >> 1;
    if (ver == 3)
    {
        var _i = ds_grid_width(g.dg_spawn_prio) - 1;
        while (_i >= 0)
        {
            if (is_ancestor(ds_grid_get(g.dg_spawn_prio, _i, 1), 98))
            {
                if (ds_grid_get(g.dg_spawn_prio, _i, 13))
                {
                    sub_state = SUB_STATE_DONE;
                }
                break;
            }
            _i--;
        }
    }
    else
    {
        Block_XL = xl;
        Block_YT = yt + hh;
        if (!is_undefined(dk_spawn) && !val(ds_map_find_value(f.dm_quests, dk_spawn + "_Complete")))
        {
            for (var _i = 0; _i < 4; _i++)
            {
                var _x = Block_XL + ((_i & 1) << 3);
                var _y = Block_YT + ((_i > 1) << 3);
                tile_change_1a(0, _x, _y, -1, 0, 1);
            }
        }
        else
        {
            sub_state = SUB_STATE_DONE;
        }
    }
}
else if (object_index == NPC_3)
{
    var _PC_X = val(ds_map_find_value(g.dm_rm, f.reen + "_Spawn_x")) << 3;
    _PC_X += (sprite_get_width(spr_Placement_16x32) >> 1);
    if (abs(_PC_X - x) >= 208)
    {
        facing_dir = sign_(x < _PC_X);
    }
    else
    {
        facing_dir = sign_(x < g.rm_w_);
    }
    if (!(ver & 1))
    {
        hspd = 12;
    }
    else
    {
        hspd = 8 << (ver == 1);
    }
    hspd = (hspd * facing_dir) & 255;
    var _Y = yt;
    _Y = get_ground_y(x, _Y, 1, _Y, 3);
    _Y -= hh;
    if (isVal(sprite_datakey, "_Moa", "_Girubokku"))
    {
        _Y -= hh;
    }
    _yt = _Y;
}
else if (isVal(object_index, 140, 141))
{
    DOOR_XL = xl - (DOOR_W - ww);
    DOOR_XR = DOOR_XL + DOOR_W;
    DOOR_XC = DOOR_XL + (DOOR_W >> 1);
    DOOR_YT = GROUND_Y - 8 - DOOR_H;
    DOOR_YB = DOOR_YT + DOOR_H;
    DOOR_YC = DOOR_YT + (DOOR_H >> 1);
    door_draw_x = DOOR_XC;
    door_draw_y = DOOR_YC;
    var _TSRC1 = 216;
    var _TSRC2 = _TSRC1 + 1;
    var _DEPTH = tile_find_depth_by_tsrc((DOOR_XC >> 3) - 1, DOOR_YC >> 3, 7, _TSRC1, _TSRC2);
    var _IDX = ds_list_find_index(g.dl_TILE_DEPTHS, _DEPTH);
    if (_IDX + 1 && _IDX < ds_grid_width(p.dg_depth_pi))
    {
        DOOR_PI = ds_grid_get(p.dg_depth_pi, _IDX, 1);
        DOOR_PI_PERMUT = ds_grid_get(p.dg_depth_pi, _IDX, 3);
    }
    else
    {
        DOOR_PI = global.PI_BGR2;
        DOOR_PI_PERMUT = 0;
    }
    DoorHB_XL = DOOR_XC - (DOOR_W >> 1);
    DoorHB_YT = (GROUND_Y + 8) - DOOR_H;
    if (object_index == NPC_5)
    {
        door_exit_inst = collideRect(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, 294);
        if (door_exit_inst == -4)
        {
            door_exit_inst = 0;
        }
        spawn_xl = xl;
        spawn_yt = yt - 8;
        _xl = spawn_xl;
        _yt = spawn_yt;
        counter = 128;
        timer_a1 = 144;
    }
}
else if (object_index == NPC_6)
{
    GO_init_palidx(global.PI_MOB_PUR);
    change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(palidx), string_length(p.PAL_NPC_PUR4), p.PAL_NPC_PUR4));
}
else if (object_index == NPC_7)
{
    if (!is_undefined(dk_spawn))
    {
        give_spell = val(ds_map_find_value(g.dm_spawn, "_Spell_Bit" + dk_spawn));
    }
    else
    {
        give_spell = 256;
    }
    give_spell_name = val(ds_map_find_value(g.dm_Spell, hex_str(give_spell) + "_Name"), "_SUMMON");
    dialogue_datakey = val(ds_map_find_value(g.dm_spawn, "_Spell_Dialogue_Datakey" + give_spell_name), dialogue_datakey);
    use_cucco_dlg = 0;
    if (g.mod_PC_CUCCO_1 && give_spell == 8)
    {
        switch (ver)
        {
            case 1:
                if (f.spells & give_spell)
                {
                    state = 0;
                    exit;
                }
                break;
            case 2:
                if (!(f.spells & give_spell) || g.CuccoSpell2_Acquired)
                {
                    state = 0;
                    exit;
                }
                else
                {
                    dialogue_datakey = val(ds_map_find_value(g.dm_spawn, "_Spell_Dialogue_Datakey_Cucco"), dialogue_datakey);
                }
                break;
        }
    }
}
else if (_BOT)
{
    Bot_init2();
    is_idle = 1;
    abilities = 0;
}
else if (_SCROB)
{
    if (val(ds_map_find_value(f.dm_quests, "_Scroblin_Open_Path")) >= 2)
    {
        with (Exit)
        {
            if (exitName == (g.rm_name + "00"))
            {
                open = 1;
                doorway_spr = g.Doorway1_SPR;
                break;
            }
        }
    }
}
else if (is_ver(id, 146, 1))
{
    SPR_IDLE = 404;
    SPR_MOVE = 405;
    GO_sprite_init(SPR_IDLE);
    tri_can_draw = 0;
    TRI_SPR = 479;
    tri_xOff = 0;
    tri_yOff = 0;
    arena_x = g.rm_w_;
    with (Boss)
    {
        other.arena_x = arena_x;
    }
    GROUND_Y = (((spawn_yt >> 8) + 1) << 8) - 24;
    GROUND_Y = get_ground_y(arena_x, GROUND_Y, -1, GROUND_Y);
    if (f.quest_num > 1)
    {
        _xl = xl - 16;
        _yt = yt;
    }
    sub_state = 0;
}
if (sprite_datakey == "_Girubokku" && isVal(object_index, 138, 139) && hspd)
{
    hspd = (16 * facing_dir) & 255;
}
if (!is_undefined(dialogue_datakey) && !is_undefined(ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, dialogue_datakey + "A")))
{
    var _DIALOGUE = ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, dialogue_datakey + "A");
    if (string_pos("WITH BOOTS", _DIALOGUE) && !irandom(7))
    {
        GO_depth_init(275);
    }
}
if (global.RandoHints_enabled && val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
{
    if (is_ancestor(object_index, 150))
    {
        if (!is_undefined(ds_map_find_value(f.dm_rando, "_Zelda_Hint_Dialogue")))
        {
        }
    }
    else
    {
        RandoHint_hint_num = val(ds_map_find_value(f.dm_rando, "_Rando_Hint" + dialogue_datakey + "_Hint" + "_Num"));
        if (!is_undefined(ds_map_find_value(g.dm_RandoHintsRecorder, "_Hint" + hex_str(RandoHint_hint_num) + "_Dialogue")))
        {
            RandoHint_hint_num = 0;
        }
    }
}
set_xlyt(id, _xl, _yt);
if (1 && object_index != NPC_2)
{
    db_NPC_create_1a(id);
}
