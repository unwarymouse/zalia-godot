GROUND_Y = ((viewYC() >> 8) + 1) << 8;
GROUND_Y -= 24;
GROUND_Y = get_ground_y(arena_x, GROUND_Y, -1, GROUND_Y);
