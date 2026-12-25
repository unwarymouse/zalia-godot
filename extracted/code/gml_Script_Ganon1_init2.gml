Boss_init_2();
add_to_solid_inst_list(id);
GO_sprite_init(g.Ganon1_SPRITE1);
GO_init_palidx(PALIDX1);
set_xy(id, x, g.rm_h - hh_);
facing_dir = 1;
xScale = facing_dir;
GROUND_Y = get_ground_y(x, yt, 1, (g.rm_row0 + 26) << 3);
Ground_y = GROUND_Y;
Bottle_x = x;
Bottle_y = yt - 12;
Bottle_yt = Bottle_y - 8;
Bottle_yb = Bottle_y + 8;
Bottle_y_MIN = Bottle_y - 20;
Blood_can_draw = 0;
Blood_COLOR = p.C_ORG4;
Blood_x = x;
Blood_yt = 0;
Blood_yb = 0;
Blood_yb_MAX = yt + 4;
Blood_h = 2;
Door_xl = arena_xl - 16;
Door_yt = (GROUND_Y >> 3) - 6;
Door_yt = find_row_solid(1, (Door_xl >> 3) + 1, (GROUND_Y >> 3) - 1, -1, 255, Door_yt);
Door_yt = (Door_yt + 1) << 3;
DoorBlocks_COUNT = (GROUND_Y - Door_yt) >> 4;
DoorBlocks_count = 0;
pc_offset1 = global.pc.csLft1_xoff - global.pc.ww_;
pc_offset2 = global.pc.csRgt1_xoff - global.pc.ww_;
pc_x_min = (arena_xl - 2) + abs(pc_offset1);
pc_x_max = (arena_xr + 2) - abs(pc_offset2) - 1;
if (!is_undefined(dk_spawn))
{
    if (val(ds_map_find_value(f.dm_quests, get_defeated_dk() + dk_spawn)))
    {
        set_xy(id, x, g.rm_h + hh);
        timer = 24;
        sub_state = sub_state_REMOVE_FLOOR1;
    }
    else if (val(ds_map_find_value(f.dm_quests, dk_spawn + Fought_DATAKEY)))
    {
        Bottle_can_draw = 0;
        Crystal_sprite_state = 2;
        set_xy(id, x, Ground_y - hh_);
        timer = 0;
        sub_state = sub_state_PC_POSITION2;
    }
}
