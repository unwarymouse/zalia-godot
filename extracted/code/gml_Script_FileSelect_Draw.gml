if (room_is_type("B"))
{
    FileSelect_build_surfaces();
}
if (room != rmB_FileSelect)
{
    exit;
}
var _x = 0;
var _y = 0;
set_background_color(p.C_BLK1);
pal_swap_set(global.palette_image, global.PI_GUI1);
switch (state)
{
    case State_MAIN:
        if (surface_exists(MAIN_surf))
        {
            draw_surface(MAIN_surf, MAIN_surf_XL, MAIN_surf_YT);
        }
        break;
    case State_REGISTER:
        if (surface_exists(REGISTER_surf))
        {
            draw_surface(REGISTER_surf, REGISTER_surf_XL, REGISTER_surf_YT);
        }
        break;
    case State_ELIMINATE:
        if (surface_exists(ELIMINATE_surf))
        {
            draw_surface(ELIMINATE_surf, ELIMINATE_surf_XL, ELIMINATE_surf_YT);
        }
        break;
}
pal_swap_reset();
for (var _i = 0; _i < 3; _i++)
{
    var _pi;
    if (ds_list_find_value(dl_can_color_file, _i))
    {
        _pi = PI_MENU1;
    }
    else
    {
        _pi = global.PI_GUI2;
    }
    var _text = ds_list_find_value(f.dl_save_names, _i);
    _x = saveNameX;
    _y = saveNameY + (SAVE_FILE_PAD * _i);
    draw_text_(_x, _y, _text, -1, _pi);
    if (state == State_MAIN && ds_grid_get(dg_stats, _i, 0))
    {
        if (ds_grid_get(dg_stats, _i, 1) == 2)
        {
            _x = QUEST_X;
            _y = QUEST_Y + (SAVE_FILE_PAD * _i);
            draw_sprite_(SPR_QUEST, 0, _x, _y, _pi);
        }
        _text = string(ds_grid_get(dg_stats, _i, 2));
        repeat (3 - string_length(_text))
        {
            _text = "0" + _text;
        }
        _x = DEATHS_X;
        _y = DEATHS_Y + (SAVE_FILE_PAD * _i);
        _y += 1;
        draw_text_(_x, _y, _text, -1, _pi);
        _y = LEVELS_Y + (SAVE_FILE_PAD * _i);
        for (var _j = 0; _j <= 2; _j++)
        {
            _text = string(ds_grid_get(dg_stats, _i, 3 + _j));
            _x = LEVELS_X;
            _x += (LEVELS_X_OFF * _j);
            _x += 16;
            draw_text_(_x, _y, _text, -1, _pi);
        }
    }
}
switch (state)
{
    case State_MAIN:
        if (Main_cursor < 3)
        {
            FileSelect_draw_savefile_rando_info(Main_cursor + 1);
        }
        break;
    case State_REGISTER:
        _x = saveNameX;
        _x += ((string_length("RANDO") + 1) << 3);
        _y = REGISTER_RANDO_TEXT_YT;
        var _text;
        if (REGISTER_rando_is_on)
        {
            _text = Text_ON;
        }
        else
        {
            _text = Text_OFF;
        }
        draw_text_(_x, _y, _text, -1, PI_MENU1);
        if (REGISTER_rando_is_on)
        {
            _x += ((string_length(Text_ON) + 1) << 3);
            _y += RandoSeedY_ADJ1;
            Rando_draw_seed(_x, _y, REGISTER_file_seed);
        }
        break;
    case State_ELIMINATE:
        break;
    case State_RANDO:
        FileSelect_Draw_Rando();
        break;
}
if (state)
{
    draw_sprite_(MenuCursor_sprite, 0, MenuCursor_x, MenuCursor_y, global.PI_MOB_ORG);
    for (var _i = 0; _i < 3; _i++)
    {
        var _pi;
        if (ds_list_find_value(dl_can_color_file, _i))
        {
            _pi = global.PI_PC1;
        }
        else
        {
            _pi = global.PI_GUI2;
        }
        _x = doll_x;
        _y = doll_y + (SAVE_FILE_PAD * _i) + 1;
        draw_sprite_(SPR_DOLL, 0, _x, _y, _pi);
    }
}
if (state == State_REGISTER && Register_cursor < 3 && timer & 8)
{
    draw_sprite_(525, 0, cursor_name_x, cursor_name_y, -1, CURSOR_SIZE, CURSOR_SIZE, p.C_ORG2);
    draw_sprite_(525, 0, cursor_char_x, cursor_char_y, -1, CURSOR_SIZE, CURSOR_SIZE, p.C_ORG2);
}
