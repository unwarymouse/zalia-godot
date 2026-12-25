if (ocsHV2(id))
{
    GOB_body_collide_pc_proj();
    GOB_body_collide_pc_sword();
    if (!pc_sword_collided_solid_body)
    {
        GOB_body_collide_pc_body_1a();
    }
}
else
{
    cs &= 15;
    GOB_update_2b();
}
