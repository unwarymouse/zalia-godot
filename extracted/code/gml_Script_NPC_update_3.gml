if (is_talking)
{
    if (g.gui_state == g.gui_state_NONE || g.menu_state == g.DIALOGUE_WINDOW.SUB_STATE_CLOS1)
    {
        if (!is_undefined(Item_SPAWN_DATAKEY))
        {
            with (GameObject_create(argument0, argument1, Item_OBJ, Item_VER, Item_SPAWN_DATAKEY))
            {
                if (IS_HOLD_ITEM)
                {
                    set_xy(id, xl, yt);
                }
                else
                {
                    GO_depth_init(other.depth - 1);
                }
                vspd = 1;
                ITEM_ID = other.Item_ITEM_ID;
            }
            aud_play_sound(get_audio_theme_track("_ItemDrop"));
            Item_SPAWN_DATAKEY = undefined;
            return 1;
        }
    }
}
return 0;
