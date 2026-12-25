switch (sub_state)
{
    case sub_state_IDLE:
        if (ITEM_BIT == 256)
        {
            vspd = 0;
            vspd_grav = 0;
            if (!greeting_played && ocsHV4(id))
            {
                greeting_played = 1;
                aud_play_sound(get_audio_theme_track("_Fairy_Greeting"));
            }
        }
        GO_update_cs();
        GOB_update_2();
        if (IS_HOLD_ITEM && cs & 16 && !global.pc.ogr && !global.pc.HoldItem_timer)
        {
            Item_update_1();
            global.pc.HoldItem_timer = global.pc.HoldItem_DURATION;
            global.pc.vspd = 0;
            global.pc.HoldItem_inst = id;
            global.pc.HoldItem_object = object_index;
            if (object_index == ItmB1)
            {
                GO_sprite_init(ds_list_find_value(g.dl_cont_spr_mp, 0));
            }
            sub_state = sub_state_HELD;
            exit;
        }
        if (!IS_HOLD_ITEM && !stun_timer)
        {
            if (cs & 32 || (global.pc.SwordHB2_colliding == id && isVal(ITEM_TYPE, "_KEY", "_JAR", "_PBAG")))
            {
                Item_update_1();
                stun_timer = STUN_DURATION1;
                aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
                if (ITEM_TYPE == "_PBAG")
                {
                    state = state_DROP;
                }
                else
                {
                    state = 0;
                }
                exit;
            }
        }
        Item_update_vertical();
        break;
    case sub_state_HELD:
        if (global.pc.HoldItem_timer)
        {
            var _X = global.pc.x;
            if (ww < 16)
            {
                if (pc_is_cucco())
                {
                    _X += (ww_ * -global.pc.xScale);
                }
                else
                {
                    _X -= ww_;
                }
            }
            var _Y = global.pc.yt - hh_;
            _Y -= sign(pc_is_cucco());
            set_xy(id, _X, _Y);
            update_EF11();
        }
        else
        {
            global.pc.HoldItem_inst = -4;
            state = 0;
            exit;
        }
        break;
    case sub_state_NONI:
        update_EF11();
        break;
}
