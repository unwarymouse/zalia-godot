can_draw_self = 1;
Arm_sprite = 0;
var _body_idx = 0;
var _legs_idx = 0;
if (!vspd && hasDroppedFromSpawn)
{
    Arm_xoff = 16 * facing_dir;
    if (behavior >= 2)
    {
        Arm_sprite = 73;
    }
    if (behavior < 2 && g.counter1 & 8)
    {
        _legs_idx = 1;
    }
    _body_idx = behavior;
}
else if (vspd < 128)
{
    if (!hasDroppedFromSpawn || ((goDist1() + 48) & 255) < 96)
    {
        _body_idx = 3;
        _legs_idx = 3;
    }
    else
    {
        _body_idx = 0;
        _legs_idx = 1;
    }
}
else
{
    _body_idx = 0;
    _legs_idx = 2;
}
GO_set_sprite(id, ds_list_find_value(dl_sprites, _body_idx));
Legs_sprite = ds_list_find_value(dl_legs_sprites, _legs_idx);
if (g.mod_STALFOS_CHAIN)
{
    can_draw_chain = !hasDroppedFromSpawn && !vspd;
}
