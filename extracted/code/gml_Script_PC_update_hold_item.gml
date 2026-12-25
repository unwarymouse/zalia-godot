if (g.mod_SKIP_HOLD_ITEM)
{
    HoldItem_timer = 0;
    exit;
}
if (!HoldItem_timer)
{
    exit;
}
if (!ogr)
{
    hspd = 0;
}
if (!(cs & 3))
{
    PC_update_1b();
}
if (ogr)
{
    PC_update_vertical();
}
PC_update_1d();
HoldItem_timer--;
if (!is_cucco)
{
    if (is_undefined(HoldItem_inst) || !instance_exists(HoldItem_inst) || HoldItem_inst.ww > 8)
    {
        PC_set_behavior(behavior_HOLD_ITEM1);
    }
    else
    {
        PC_set_behavior(behavior_HOLD_ITEM3);
    }
}
HoldItem_x_scale = HoldItem_X_SCALE;
PC_update_hitboxes_1a();
PC_update_1e();
