GOB_update_shield_offsets();
update_shield_hb();
ShieldHB_can_draw = ShieldHB_idx != 0;
if (rectInView(ShieldHB_x, ShieldHB_y, ShieldHB_w, ShieldHB_h))
{
    var _p = collide_pc_proj(ShieldHB_x, ShieldHB_y, ShieldHB_w, ShieldHB_h, ShieldHB_r);
    if (_p)
    {
        _p.hspd = 0;
        _p.disintegrate_counter = 242;
        _p.state = _p.state_EXPLODE;
        aud_play_sound(get_audio_theme_track("_HitShield"));
    }
    if (collide_pc_sword(ShieldHB_x, ShieldHB_y, ShieldHB_w, ShieldHB_h, ShieldHB_r))
    {
        pc_sword_colliding_solid_body();
        pc_sword_collided_solid_body = 1;
        return 1;
    }
}
return 0;
