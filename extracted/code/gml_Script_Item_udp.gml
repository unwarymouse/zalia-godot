can_draw_self = 1;
if (IS_HOLD_ITEM || object_index == ItmD0)
{
    if (sub_state == sub_state_HELD)
    {
        draw_yoff = 0;
    }
    else
    {
        draw_yoff = -1;
    }
}
switch (object_index)
{
    case ItmB0:
        if (sub_state == sub_state_HELD)
        {
            var _IDX = max(cont_piece_cnt_hp() - 1, 0);
            _IDX = _IDX % f.CONT_PIECE_PER_HP;
            _IDX++;
            _IDX -= can_blink_container_piece();
            GO_set_sprite(id, ds_list_find_value(g.dl_cont_spr_hp, _IDX));
        }
        else
        {
            var _IDX = 40;
            _IDX = (g.counter0 & _IDX) == _IDX;
            GO_set_sprite(id, ds_list_find_value(g.dl_HeartPiece_SPR, sign(_IDX)));
        }
        break;
    case ItmB1:
        if (sub_state == sub_state_HELD)
        {
            var _IDX = max(cont_piece_cnt_mp() - 1, 0);
            _IDX = _IDX % f.CONT_PIECE_PER_MP;
            _IDX++;
            _IDX -= can_blink_container_piece();
            GO_set_sprite(id, ds_list_find_value(g.dl_cont_spr_mp, _IDX));
        }
        else
        {
            GO_set_sprite(id, g.SPR_CONT_PIECE_MP);
        }
        break;
    case ItmA7:
        depth = depth_def;
        draw_yoff = 0;
        yScale = 1;
        if (sub_state != sub_state_HELD)
        {
            draw_yoff = 1;
            yScale = -1;
            if (!is_undefined(dk_spawn))
            {
                var _OBJ = val(ds_map_find_value(g.dm_spawn_DEFAULT, dk_spawn + "_obj_idx"));
                if (_OBJ && _OBJ == object_index)
                {
                    depth = 241;
                    draw_yoff = -4;
                }
            }
        }
        break;
}
if (object_index == ItmA8)
{
    if (g.counter1 & 4)
    {
        GO_set_sprite(id, ds_list_find_value(g.dl_Fairy_SPRITES, 0));
    }
    else
    {
        GO_set_sprite(id, ds_list_find_value(g.dl_Fairy_SPRITES, 1));
    }
    draw_yoff = get_fairy_yoff(3);
}
if (g.mod_MedicinePlantItem && ITEM_BIT == 524288)
{
    GO_set_sprite(id, g.FlowerItemAnim_SPR1);
}
