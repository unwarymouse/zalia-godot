updateX();
updateY();
GO_update_cam_vars();
update_EF11();
can_draw_self = 1;
switch (behavior)
{
    case BVR_STRT:
        if (ocsH1(id))
        {
            behavior = BVR_VULN;
        }
        break;
    case BVR_VULN:
        if ((ver == 1 && !ocsH1(id)) || (ver == 2 && y >= (cam_yb_max() + 24)))
        {
            behavior = BVR_FAIL;
            break;
        }
        if (ver == 1)
        {
            GOB_body_collide_pc_sword();
        }
        if (ver == 2)
        {
            GOB_body_collide_pc_proj();
        }
        if (cs & 96 && !target_hit)
        {
            if (!is_undefined(source_inst) && instance_exists(source_inst))
            {
                source_inst.points++;
            }
            target_hit = 1;
            timer = explosion_DURATION1;
            state = state_EXPLODE;
        }
        break;
    case BVR_FAIL:
        state = 0;
        break;
}
