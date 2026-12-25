var _collided_src = 0;
if (reflected && !is_undefined(source_inst) && instance_exists(source_inst) && source_inst.hp && source_inst.state == source_inst.state_NORMAL && source_inst.behavior)
{
    update_body_hb_1a();
    with (source_inst)
    {
        update_body_hb_1a();
    }
    if (rectInRect(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h, source_inst.BodyHB_xl, source_inst.BodyHB_yt, source_inst.BodyHB_w, source_inst.BodyHB_h))
    {
        _collided_src = 1;
        disintegrate_counter = 242;
        state = state_EXPLODE;
        with (source_inst)
        {
            var _DAMAGE;
            if (is_ancestor_(object_index, 31, 95))
            {
                _DAMAGE = 2;
            }
            else
            {
                _DAMAGE = ds_grid_get(g.dg_enemy_damage, f.level_lif - 1, other.attack_level);
            }
            damage_gob(id, _DAMAGE, 1);
            if (is_ancestor(object_index, 31))
            {
                Boss_update_5();
            }
        }
    }
}
if (!_collided_src)
{
    Projectile_update_3a(despawn_offscreen_hor);
}
