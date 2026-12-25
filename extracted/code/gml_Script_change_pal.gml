p.pal_rm_new = argument0;
if (global.DB0 && room == rmB_ContinueSave)
{
    show_debug_message("change_pal() A");
}
update_scene_palette();
if (global.DB0 && room == rmB_ContinueSave)
{
    show_debug_message("change_pal() B");
}
return p.pal_rm_new;
