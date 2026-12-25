GOB_update_sword_offsets();
GOB_update_sword_hb_1a();
SwordHB_can_draw = SwordHB_collidable;
if (SwordHB_collidable && collide_pc_shield(SwordHB_x, SwordHB_y, SwordHB_w, SwordHB_h))
{
    pushback_pc_and_go(id);
    aud_play_sound(get_audio_theme_track("_StrikeSolid"));
    return 1;
}
return 0;
