if (!state)
{
    exit;
}
GO_update_cam_vars();
switch (state)
{
    case state_NORMAL:
        if (!is_undefined(scr_update))
        {
            script_execute(scr_update);
        }
        break;
}
