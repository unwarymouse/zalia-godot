switch (menu_state)
{
    default:
        draw_clms_count = Main_CLMS;
        break;
    case menu_state_INPUT_CONFIG:
        draw_clms_count = InputConfig_CLMS;
        break;
}
switch (menu_state)
{
    default:
        draw_rows_max = Main_ROWS;
        break;
    case menu_state_INPUT_CONFIG:
        draw_rows_max = InputConfig_ROWS;
        break;
}
if (anim_frame == ANIM_FRAMES_DEF)
{
    draw_rows_count = draw_rows_max;
}
else
{
    draw_rows_count = anim_frame << 1;
}
drawX = ((g.view_xl_og + 40) >> 4) << 4;
drawX = clamp(drawX, ((viewXL() >> 3) << 3) + 32, ((viewXR() >> 3) << 3) - 32 - (draw_clms_count << 3));
drawY = viewYT() + viewYT_OFF;
MenuWindow_w = draw_clms_count << 3;
MenuWindow_h = draw_rows_count << 3;
MenuWindow_xl = drawX;
MenuWindow_xr = MenuWindow_xl + MenuWindow_w;
MenuWindow_yt = drawY;
MenuWindow_yb = MenuWindow_yt + MenuWindow_h;
Cursor_xl = drawX;
Cursor_xl += 8;
Cursor_xl += 4;
Cursor_xl -= 2;
TextArea1_xl = Cursor_xl;
TextArea1_xl += 8;
TextArea1_xl += 2;
TextArea2_xr = drawX + MenuWindow_w;
TextArea2_xr -= 8;
TextArea2_xr -= 4;
Info_Divider_can_draw = menu_state == menu_state_MAIN || menu_state == menu_state_DEV_TOOLS || menu_state == menu_state_RANDO || menu_state == menu_state_OTHER;
Info_Divider_row = draw_rows_max - 6;
Info_Divider_yt = drawY + (Info_Divider_row << 3);
Info_xl = TextArea1_xl;
Info_xr = MenuWindow_xr;
Info_xr -= 8;
Info_xr -= 8;
Info_yt = Info_Divider_yt;
Info_yt += 8;
Info_yt += 1;
