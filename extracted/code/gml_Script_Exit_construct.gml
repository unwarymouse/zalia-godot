with (instance_create(0, 0, Exit))
{
    exitName = argument0;
    exitNum = str_hex(string_copy(exitName, string_length(exitName) - 1, 2));
    exit_type = val(ds_map_find_value(g.dm_rm, exitName + "_Type"));
    goToExitName = val(ds_map_find_value(g.dm_rm, exitName + "_goto_reen"), "_WestA_0000");
    goToExitName = val(ds_map_find_value(f.dm_rando, exitName + "_goto_reen"), goToExitName);
    goToRoom = get_exit_rm_name(goToExitName);
    goToExitNum = str_hex(strR(goToExitName, string_length(goToExitName) - 1));
    ww = val(ds_map_find_value(g.dm_rm, exitName + "_Width"), 2) << 3;
    ww_ = ww >> 1;
    hh = val(ds_map_find_value(g.dm_rm, exitName + "_Height"), 2) << 3;
    hh += sign(exit_type & g.EXIT_TYPE_DOOR);
    hh_ = hh >> 1;
    image_xscale = ww;
    image_yscale = hh;
    xl = val(ds_map_find_value(g.dm_rm, exitName + "_Exit_x")) << 3;
    xr = xl + ww;
    xc = xl + ww_;
    x = xl;
    yt = val(ds_map_find_value(g.dm_rm, exitName + "_Exit_y")) << 3;
    yb = yt + hh;
    yc = yt + hh_;
    y = yt;
    update_draw_xy();
    side = (exitNum >> 4) & 15;
    page_x = xl >> 8;
    if (side & 2)
    {
        page_x++;
    }
    else if (side & 1)
    {
        page_x--;
    }
    page_y = yt >> 8;
    BodyHB_w = ww;
    BodyHB_h = hh;
    BodyHB_xl = xl;
    BodyHB_xr = BodyHB_xl + BodyHB_w;
    BodyHB_yt = yt;
    BodyHB_yb = BodyHB_yt + BodyHB_h;
    open = val(ds_map_find_value(g.dm_rm, exitName + "_Open"));
    open = val(ds_map_find_value(f.dm_rando, exitName + "_Open"), open);
    var _datakey = "_MidoChurch";
    if (!open && exitName == val(ds_map_find_value(g.dm_rm, _datakey + "_Exit" + "_Name")) && (exitName == f.reen || val(ds_map_find_value(f.dm_quests, _datakey + "_Open"))))
    {
        open = 1;
        ds_map_set(f.dm_quests, _datakey + "_Open", open);
    }
    _datakey = "_FastTravel02";
    if (!open && exitName == val(ds_map_find_value(g.dm_rm, _datakey + "_Exit" + "_Name")) && (exitName == f.reen || val(ds_map_find_value(f.dm_quests, _datakey + "_Open"))))
    {
        open = 1;
        ds_map_set(f.dm_quests, _datakey + "_Open", open);
    }
    _datakey = "_FastTravel03";
    if (!open && exitName == val(ds_map_find_value(g.dm_rm, _datakey + "_Exit" + "_Name")) && (exitName == f.reen || val(ds_map_find_value(f.dm_quests, _datakey + "_Open"))))
    {
        open = 1;
        ds_map_set(f.dm_quests, _datakey + "_Open", open);
    }
    if (val(ds_map_find_value(g.dm_rm, exitName + "_Draw" + "_Open" + "_Exit")))
    {
        is_draw_open_exit = 1;
    }
    doorway_spr = 0;
    if ((exit_type & g.EXIT_TYPE_DOOR) == g.EXIT_TYPE_DOOR && open && g.town_name == "_Bulblin" && !global.pc.Disguise_enabled)
    {
        open = 0;
        doorway_spr = g.TownDoor1_SPR;
        doorway_spr_yoff = -8;
    }
    else
    {
        switch (val(ds_map_find_value(g.dm_rm, exitName + "_Door" + "_ID"), -1))
        {
            case 0:
                doorway_spr = g.Doorway1_SPR;
                break;
            case 1:
                doorway_spr = 717;
                break;
        }
    }
    GO_init_palidx(val(ds_map_find_value(g.dm_rm, exitName + "_Palette" + "_Idx"), palidx));
    return id;
}
return -4;
