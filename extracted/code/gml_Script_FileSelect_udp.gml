for (var _i = 0; _i < 3; _i++)
{
    if (state == State_MAIN || state == State_ELIMINATE || save_num_selected)
    {
        ds_list_set(dl_can_color_file, _i, ds_list_find_value(dl_save_file_registered, _i));
    }
    else
    {
        ds_list_set(dl_can_color_file, _i, (_i + 1) == Register_file_num);
    }
}
MenuCursor_sprite = ds_list_find_value(dl_sprites_fairy, sprites_fairy_idx);
MenuCursor_x = fairy_x;
MenuCursor_y = fairy_y;
switch (state)
{
    case State_MAIN:
        if (Main_cursor == MainOption_REGISTER || Main_cursor == MainOption_ELIMINATE)
        {
            MenuCursor_y -= 4;
        }
        break;
    case State_REGISTER:
        REGISTER_rando_is_on = FileSelect_Rando_is_on(-1);
        REGISTER_file_seed = FileSelect_get_file_seed(Register_file_num, 1);
        MenuCursor_y = FAIRY_Y2;
        switch (Register_cursor)
        {
            default:
                MenuCursor_y += (Register_cursor * SAVE_FILE_PAD);
                break;
            case RegisterOption_RANDO:
                MenuCursor_y += ((3 * SAVE_FILE_PAD) + 8);
                MenuCursor_y += RandoOptions_YOFF1;
                break;
            case RegisterOption_END:
                MenuCursor_y += ((3 * SAVE_FILE_PAD) + 8);
                MenuCursor_y += RandoOptions_YOFF1;
                MenuCursor_y += 16;
                break;
        }
        break;
    case State_RANDO:
        var _val = 8;
        switch (RandoState)
        {
            case RandoState_MAIN:
                MenuCursor_x = ds_grid_get(dg_RandoMAIN_Options, 0, 0) - _val;
                MenuCursor_y = ds_grid_get(dg_RandoMAIN_Options, RandoMAIN_cursor, 1) + 1;
                break;
            case RandoState_ITEM:
                MenuCursor_x = ds_grid_get(dg_RandoITEM_Options, 0, 0) - _val;
                MenuCursor_y = ds_grid_get(dg_RandoITEM_Options, RandoITEM_cursor, 1) + 1;
                break;
            case RandoState_SPELL:
                MenuCursor_x = ds_grid_get(dg_RandoSPELL_Options, 0, 0) - _val;
                MenuCursor_y = ds_grid_get(dg_RandoSPELL_Options, RandoSPELL_cursor, 1) + 1;
                break;
            case RandoState_DUNGEON:
                MenuCursor_x = ds_grid_get(dg_RandoDUNGEON_Options, 0, 0) - _val;
                MenuCursor_y = ds_grid_get(dg_RandoDUNGEON_Options, RandoDUNGEON_cursor, 1) + 1;
                break;
            case RandoState_ENEMY:
                MenuCursor_x = ds_grid_get(dg_RandoENEMY_Options, 0, 0) - _val;
                MenuCursor_y = ds_grid_get(dg_RandoENEMY_Options, RandoENEMY_cursor, 1) + 1;
                break;
            case RandoState_OTHER:
                switch (RandoOTHER_state)
                {
                    case RandoOTHER_state_MAIN:
                        MenuCursor_x = ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_cursor, 0) - _val;
                        MenuCursor_y = ds_grid_get(dg_RandoOTHER_Options, RandoOTHER_MAIN_cursor, 1) + 1;
                        break;
                    case RandoOTHER_state_ITEMS:
                        MenuCursor_x = ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_cursor_ITEM, 0) - _val;
                        MenuCursor_x -= 3;
                        MenuCursor_y = ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_cursor_ITEM, 1) + 1;
                        switch (RandoOTHER_ITEMS_cursor)
                        {
                            case RandoOTHER_ITEMS_cursor_ITEM:
                                MenuCursor_x += 0;
                                MenuCursor_y += 0;
                                break;
                            case RandoOTHER_ITEMS_cursor_BACK:
                                MenuCursor_x += 0;
                                MenuCursor_y += RandoOTHER_ITEMS_cursor_BACK_YOFF;
                                break;
                        }
                        break;
                    case RandoOTHER_state_SPELLS:
                        MenuCursor_x = ds_grid_get(dg_RandoOTHER_SPELLS, RandoOTHER_SPELLS_cursor, 0) - _val;
                        MenuCursor_y = ds_grid_get(dg_RandoOTHER_SPELLS, RandoOTHER_SPELLS_cursor, 1) + 1;
                        break;
                    case RandoOTHER_state_SKILLS:
                        MenuCursor_x = ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor, 0) - _val;
                        MenuCursor_y = ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor, 1) + 1;
                        if (RandoOTHER_SKILLS_cursor == RandoOTHER_SKILLS_cursor_STABDOWN || RandoOTHER_SKILLS_cursor == RandoOTHER_SKILLS_cursor_STABUP)
                        {
                            MenuCursor_y += (sprite_get_height(spr_Placement_16x32) >> 1);
                        }
                        break;
                    case RandoOTHER_state_REQUIRE:
                        MenuCursor_x = ds_grid_get(dg_RandoOTHER_REQUIRE, 0, 0) - _val;
                        MenuCursor_x -= 3;
                        MenuCursor_y = ds_grid_get(dg_RandoOTHER_REQUIRE, RandoOTHER_REQUIRE_cursor, 1) + 1;
                        break;
                }
                break;
            case RandoState_SEED:
                MenuCursor_x = ds_grid_get(dg_RandoSEED_Options, 0, 0) - _val;
                MenuCursor_y = ds_grid_get(dg_RandoSEED_Options, RandoSEED_cursor, 1) + 1;
                break;
        }
        MenuCursor_y += 2;
        break;
}
switch (state)
{
    case State_MAIN:
        break;
    case State_REGISTER:
        break;
    case State_RANDO:
        break;
    case State_ELIMINATE:
        break;
}
if (covered)
{
    g.surf.draw_clear_color = p.C_BLK1;
}
