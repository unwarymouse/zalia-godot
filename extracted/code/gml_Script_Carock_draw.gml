if (can_draw_self)
{
    GO_draw_sprite(sprite, palidx);
}
if (ver == 2 && g.mod_CAROCK_ATK_3)
{
    if (sub_state != sub_state_ATTACK_3A || sub_state_timer <= Attack3_CUE4)
    {
        var _i = ds_grid_width(dg_Attack3) - 1;
        while (_i >= 0)
        {
            if (!ds_grid_get(dg_Attack3, _i, 1))
            {
            }
            else if (ds_grid_get(dg_Attack3, _i, 1) <= 32 || ds_grid_get(dg_Attack3, _i, 1) & 1)
            {
                draw_sprite_(FlameSmall_SPRITE, 0, ds_grid_get(dg_Attack3, _i, 0), FlameSmall_SPRITE_Y, global.PI_MOB_ORG, sign_(ds_grid_get(dg_Attack3, _i, 1) & 4));
            }
            _i--;
        }
    }
}
