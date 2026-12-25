if (!g.mod_PC_ENTER_FROM_CHIMNEY || g.ChangeRoom_timer > 0)
{
    exit;
}
if (!g.cutscene && g.EnterRoom_SpawnGO_timer <= 1 && !(g.exit_enter.side & 15))
{
    g.cutscene = 1;
    g.cutscene_part = 1;
}
if (!g.cutscene)
{
    exit;
}
var _X = argument0;
var _Y = argument1;
var _DEPTH = g.TILE_DEPTH_MAX_BACK + 1;
with (global.pc)
{
    xScale = 1;
    set_xy(id, _X, y);
    g.pc_lock = 16777211;
    switch (g.cutscene_part)
    {
        case 1:
            if (g.cutscene_timer)
            {
                break;
            }
            depth_def = _DEPTH;
            if (state != state_NORMAL)
            {
                break;
            }
            ogr = 2;
            set_xy(id, _X, 80);
            g.cutscene_part++;
            break;
        case 2:
            depth_def = _DEPTH;
            if (g.cutscene_timer)
            {
                break;
            }
            if ((yt + hh) < (find_row_solid(1, _X >> 3, (_Y >> 3) + 4, 1) << 3))
            {
                break;
            }
            PC_set_behavior(behavior_CROUCH);
            g.cutscene_timer = 8;
            g.cutscene_part++;
            break;
        case 3:
            if (landing_timer > 1)
            {
                depth_def = _DEPTH;
            }
            else
            {
                depth_def = -33;
            }
            PC_set_behavior(behavior_CROUCH);
            if (g.cutscene_timer)
            {
                break;
            }
            g.cutscene_timer = 8;
            g.cutscene_part++;
            break;
        case 4:
            g.cutscene_part++;
            break;
        case 5:
            depth_def = -33;
            PC_set_behavior(behavior_IDLE);
            if (g.cutscene_timer)
            {
                break;
            }
            g.pc_lock = 0;
            g.cutscene_part = 0;
            g.cutscene = 0;
            instance_destroy(other.id);
            break;
    }
}
