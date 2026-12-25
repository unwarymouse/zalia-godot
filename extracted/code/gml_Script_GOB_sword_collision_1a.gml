GOB_update_sword_offsets();
GOB_update_sword_hb_1a();
SwordHB_can_draw = SwordHB_collidable;
if (SwordHB_collidable && collide_pc_body(SwordHB_x, SwordHB_y, SwordHB_w, SwordHB_h))
{
    var _invulnerable_timer = global.pc.iframes_timer;
    enemy_collide_pc_body();
    if (is_ancestor(object_index, 25) && !_invulnerable_timer)
    {
        if (!g.DevTools_state || (g.dev_invState & 3) != 2)
        {
            global.pc.vspd = (global.pc.vspd << 1) & 255;
            facing_dir = dir_to_pc(id);
            global.pc.hspd = (24 * facing_dir) & 255;
        }
    }
}
