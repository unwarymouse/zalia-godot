if (collided_shield)
{
    exit;
}
if (!react_body && !(react_shield & 255))
{
    exit;
}
if (!GO_can_collide_this_frame(update_idx))
{
    exit;
}
update_body_hb_1a();
if (react_shield & 255 && collide_pc_shield(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
{
    var _REFLECT_ACTIVE = g.spells_active & 32;
    var _LV2_SHIELD = f.items & 4096;
    var _RVS = 4;
    var _BNC = 2;
    var _DSN = 1;
    var _S1 = react_shield & 255;
    var _S2 = (react_shield >> 8) & 255;
    _S2 &= _S1;
    _S1 ^= _S2;
    var _C1 = _S1 & _RVS || (_S2 & _RVS && _REFLECT_ACTIVE);
    var _C2 = _S1 & _BNC || (_S2 & _BNC && (_REFLECT_ACTIVE || _LV2_SHIELD));
    var _C3 = _S1 & _DSN || (_S2 & _DSN && (_REFLECT_ACTIVE || _LV2_SHIELD));
    if (_C1 || _C2 || _C3)
    {
        collided_shield = 1;
        if (_C1)
        {
            reflected = 1;
            if (g.mod_REFLECT_more_obj)
            {
                facing_dir = -facing_dir;
                vspd = 0;
                vspd_adj = 0;
            }
            hspd = max(abs8b(hspd), 32);
            hspd = byte(hspd * sign_(x >= global.pc.x));
            if (is_ancestor(object_index, 246))
            {
                vspd = 0;
                vspd_adj = 0;
                counter = 0;
            }
        }
        else if (_C2)
        {
            hspd = (8 * -facing_dir) & 255;
            vspd = 248;
        }
        else
        {
            set_xy(id, x, y - 2);
            disintegrate_counter = 242;
            state = state_EXPLODE;
        }
        if (((react_shield >> 16) & 255) == 2)
        {
            aud_play_sound(get_audio_theme_track("_StrikeSolid"));
        }
        else
        {
            aud_play_sound(get_audio_theme_track("_HitShield"));
        }
        exit;
    }
}
if (react_body && !collided_shield && collide_pc_body(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, BodyHB_r))
{
    enemy_collide_pc_body();
    if ((react_body & 255) != 1)
    {
        state = 0;
    }
}
