var _DATAKEY1 = object_get_name(Ganon3) + "_Phase" + "02";
GROUND_Y = get_ground_y(g.rm_w_, (g.rm_row0 << 3) + 128, 1, (g.rm_row0 + 27) << 3);
arena_x = g.rm_w_;
if (!is_undefined(dk_spawn))
{
    arena_x = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Arena" + "_x"), arena_x);
}
arena_xl = find_clm_solid(1, g.rm_w_ >> 3, g.rm_row0 + 4, -1);
arena_xl = (arena_xl + 1) << 3;
arena_xr = find_clm_solid(1, g.rm_w_ >> 3, g.rm_row0 + 4, 1);
arena_xr = arena_xr << 3;
arena_w = arena_xr - arena_xl;
arena_yb = GROUND_Y;
arena_yt = viewYT();
arena_y = arena_yt + ((arena_yb - arena_yt) >> 1);
GO_sprite_init(ds_grid_get(dg_SPRITES, SPRITES_idx, 0));
GO_init_palidx(PALIDX2);
change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(global.PI_MOB_ORG), string_length(p.PAL_MOB_SET3), p.PAL_MOB_SET3));
facing_dir = 1;
xScale = facing_dir;
set_xy(id, x, GROUND_Y - hh_);
var _PHASE = 0;
if (!is_undefined(dk_spawn))
{
    for (var _i = 1; _i <= 15; _i++)
    {
        var _val = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Data" + hex_str(_i)));
        if (is_string(_val))
        {
            var _pos = string_pos("_Phase", _val);
            if (_pos)
            {
                _pos += string_length("_Phase");
                _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                _PHASE = str_hex(_val);
                break;
            }
        }
    }
}
_PHASE = clamp(_PHASE, 0, 4);
switch (_PHASE)
{
    case 0:
        sub_state = sub_state_INTRO1;
        break;
    case 1:
        sub_state = sub_state_PHASE1;
        break;
    case 2:
        sub_state = sub_state_PHASE2;
        break;
    case 3:
        sub_state = sub_state_PHASE3;
        break;
    case 4:
        sub_state = sub_state_PHASE4;
        break;
}
switch (sub_state)
{
    case sub_state_PHASE2:
        arena_xl = -32;
        arena_xr = g.rm_w + (abs(arena_xl) << 1);
        arena_w = arena_xr - arena_xl;
        arena_x = arena_xl + (arena_w >> 1);
        break;
    case sub_state_INTRO1:
        ds_map_set(f.dm_quests, _DATAKEY1, 1);
        break;
}
HP_IDX = 13;
hp = ds_list_find_value(g.dl_HP_DEFAULT, HP_IDX);
Attack_round = 1;
Attack_ROUNDS = 3;
var _PER_ROUND1 = hp div Attack_ROUNDS;
var _PER_ROUND2 = 6;
dg_AttackRounds = ds_grid_create(Attack_ROUNDS, 4);
for (var _i = 0; _i < Attack_ROUNDS; _i++)
{
    if (_i == (Attack_ROUNDS - 1))
    {
        ds_grid_set(dg_AttackRounds, _i, 0, _PER_ROUND1 + (hp % Attack_ROUNDS));
    }
    else
    {
        ds_grid_set(dg_AttackRounds, _i, 0, _PER_ROUND1);
    }
    ds_grid_set(dg_AttackRounds, _i, 1, ds_grid_get(dg_AttackRounds, _i, 0));
    ds_grid_set(dg_AttackRounds, _i, 2, _PER_ROUND2);
    ds_grid_set(dg_AttackRounds, _i, 3, ds_grid_get(dg_AttackRounds, _i, 2) + 2);
}
HPBar_XOFF = max(0, (viewW() - arena_w) >> 1);
HPBar_XOFF += HPBar_XPAD;
HPBar_XOFF = clamp(HPBar_XOFF, HPBar_XPAD, viewW_() - 4);
audio_group_stop_all(1);
Audio.can_play_mus_rm_body = 0;
Audio.can_play_boss_music = 0;
var _a = BodyHB_IDX;
BODY_HB_IDX1 = _a++;
BODY_HB_IDX2 = _a++;
BODY_HB_IDX3 = _a++;
BODY_HB_IDX4 = _a++;
Crystal_x = x;
Crystal_y = y;
Door_xl = arena_xl - 16;
Door_yt = (GROUND_Y >> 3) - 4;
Door_yt = find_row_solid(1, (Door_xl >> 3) + 1, (GROUND_Y >> 3) - 1, -1, 255, Door_yt);
Door_yt = (Door_yt + 1) << 3;
DoorBlocks_COUNT = (GROUND_Y - Door_yt) >> 4;
DoorBlocks_count = 0;
timer = 4;
if (!is_undefined(dk_spawn))
{
    if (sub_state == sub_state_PHASE2)
    {
        if (val(ds_map_find_value(f.dm_quests, _DATAKEY1)))
        {
            can_draw_self = 0;
            state = 0;
            sub_state = sub_state_DONE;
            exit;
        }
    }
    else if (val(ds_map_find_value(f.dm_quests, get_defeated_dk() + dk_spawn)))
    {
        sub_state = sub_state_EXIT_RM;
    }
}
