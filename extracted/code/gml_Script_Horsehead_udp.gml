can_draw_self = 1;
GO_set_sprite(id, ds_list_find_value(dl_sprites, attack_state));
if (!pending_death && !is_facing_pc(id))
{
    Head_xoff = dir_to_pc(id) * 2;
    Head_xscale = dir_to_pc(id);
}
else
{
    Head_xoff = 0;
    Head_xscale = facing_dir;
}
Arm_sprite = ds_list_find_value(dl_Arm_SPRITES, attack_state);
if (attack_state)
{
    switch (attack_state)
    {
        default:
            Arm_xoff = 0;
            break;
        case attack_state_DRAWBACK:
            Arm_xoff = -16 * facing_dir;
            break;
        case attack_state_SWING:
            Arm_xoff = 16 * facing_dir;
            break;
    }
}
if (inRange(counter & 7, 3, 5))
{
    Legs_sprite = 302;
}
else
{
    Legs_sprite = 301;
}
if (attack_state)
{
    GOB_update_sword_offsets();
}
