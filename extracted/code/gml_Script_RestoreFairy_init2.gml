ds_list_set(dl_sprites, 1, ds_list_find_value(g.dl_Fairy_SPRITES, 1));
ds_list_set(dl_sprites, 0, ds_list_find_value(g.dl_Fairy_SPRITES, 0));
GO_init_palidx(global.PI_MOB_ORG);
facing_dir = 1;
greeting_played = 0;
var _a = 1;
SUB_STATE_IDLE = _a++;
SUB_STATE_RSTR = _a++;
sub_state = SUB_STATE_IDLE;
if (rm_get_encounter_types(g.rm_name) & g.ENC_FARY)
{
    var _Y = (g.rm_rows - 32) << 3;
    spawn_yt = _Y + 224;
    spawn_yt = get_ground_y(x, _Y, 1, spawn_yt);
    spawn_yt -= 80;
    set_xlyt(id, xl, spawn_yt);
}
