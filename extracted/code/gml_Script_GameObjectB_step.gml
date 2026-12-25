if (!state)
{
    exit;
}
SwordHB_collidable = 0;
pc_sword_collided_solid_body = 0;
GO_update_cam_vars();
switch (state)
{
    case state_NORMAL:
        if (!is_undefined(scr_update))
        {
            script_execute(scr_update);
        }
        break;
    case state_EXPLODE:
        state_EXPLODE_step(id);
        break;
    case state_DROP:
        if (is_ancestor(object_index, 215))
        {
            state = 0;
            break;
        }
        state_DROP_step(id);
        if (timer)
        {
            exit;
        }
        var _IS_BOSS = is_ancestor(object_index, 25);
        if (drop_item_obj || _IS_BOSS)
        {
            var _item = -4;
            if (_IS_BOSS)
            {
                if (g.mod_NoBossKeyDrop)
                {
                    if (!instance_exists(ArenaGate))
                    {
                        g.view_lock &= ~g.view_lock_boss;
                        g.view_lock |= g.view_lock_rm;
                        g.view_lock_boss = 0;
                        Audio.can_play_mus_rm_body = 1;
                        if (is_ancestor(object_index, 34))
                        {
                            ViewCatchUp_init();
                        }
                    }
                }
                else
                {
                    _item = GameObject_create(xl, yt, 189, 1);
                    with (_item)
                    {
                        vspd = 12;
                        set_xy(id, x, y + 1);
                        IS_DROP = 1;
                        aud_play_sound(get_audio_theme_track("_ItemDrop"));
                    }
                }
                if (!_item && object_index == Carock01 && ver == 2 && Item_OBJ)
                {
                    _item = GameObject_create(x - 4, y - 16, Item_OBJ, Item_VER);
                    with (_item)
                    {
                        vspd = 0;
                        dk_spawn = other.Item_SPAWN_DATAKEY;
                        ITEM_ID = other.Item_ITEM_ID;
                        IS_DROP = 1;
                        aud_play_sound(get_audio_theme_track("_ItemDrop"));
                    }
                }
            }
            else
            {
                _item = GameObject_create(xl, yt, drop_item_obj, drop_item_ver);
                with (_item)
                {
                    vspd = 0;
                    var _y = yb - 1;
                    if ((ds_grid_get(global.dg_solid, x >> 3, _y >> 3) & 255) == 1)
                    {
                        _y = ((_y >> 3) - 1) << 3;
                        _y = get_ground_y(x, yb, -1, _y);
                        set_xy(id, x, _y - hh_);
                    }
                    IS_DROP = 1;
                    aud_play_sound(get_audio_theme_track("_ItemDrop"));
                }
            }
        }
        if (respawn_type == 1 || respawn_type == 4)
        {
            GOB_despawn(id);
        }
        if (is_ancestor(object_index, 24))
        {
            GOB_update_data_defeated(id);
        }
        state = 0;
        break;
}
if (g.mod_destroy_go_on_death && !state)
{
    GO_destroy_1a();
}
