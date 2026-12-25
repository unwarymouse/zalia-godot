facing_dir = 1;
GROUND_Y = (((spawn_yt >> 8) + 1) << 8) - 24;
GROUND_Y = get_ground_y(x, GROUND_Y, -1, GROUND_Y);
spawn_yt = find_row_solid(1, xl >> 3, (GROUND_Y >> 3) - 1, -1, 0, spawn_yt >> 3);
spawn_yt = (spawn_yt << 3) + 8;
DOOR_ROWS = (GROUND_Y - spawn_yt) >> 3;
DOOR_Y = spawn_yt;
hh = GROUND_Y - spawn_yt;
set_xy(id, x, spawn_yt + 8);
