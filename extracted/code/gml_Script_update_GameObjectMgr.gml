if ((counter + 1) == 32)
{
    counter = 0;
}
else
{
    counter++;
}
var _i = ds_list_size(dl_gob2) - 1;
while (_i >= 0)
{
    if (is_undefined(ds_list_find_value(dl_gob2, _i)) || !instance_exists(ds_list_find_value(dl_gob2, _i)))
    {
    }
    else
    {
        with (ds_list_find_value(dl_gob2, _i))
        {
            update_idx = _i;
            if (timer)
            {
                timer--;
            }
            if (!is_undefined(scr_step))
            {
                script_execute(scr_step);
            }
        }
    }
    _i--;
}
for (update_idx = 0; update_idx < UPDATE_COUNT; update_idx++)
{
    if (update_idx >= 0 && update_idx < 32)
    {
        if (!is_undefined(ds_list_find_value(dl_gob1, update_idx)) && instance_exists(ds_list_find_value(dl_gob1, update_idx)) && ds_list_find_value(dl_gob1, update_idx).state)
        {
            with (ds_list_find_value(dl_gob1, update_idx))
            {
                update_idx = other.update_idx;
                if (timer)
                {
                    timer--;
                }
                if (!is_undefined(scr_step))
                {
                    script_execute(scr_step);
                }
            }
        }
    }
    if (update_idx >= 0 && update_idx < 32)
    {
        if (!is_undefined(ds_list_find_value(dl_goc1, update_idx)) && instance_exists(ds_list_find_value(dl_goc1, update_idx)) && ds_list_find_value(dl_goc1, update_idx).state)
        {
            with (ds_list_find_value(dl_goc1, update_idx))
            {
                update_idx = other.update_idx;
                if (timer)
                {
                    timer--;
                }
                if (!is_undefined(scr_step))
                {
                    script_execute(scr_step);
                }
            }
        }
    }
}
update_go_spawn_1b(0);
with (Challenge)
{
    if (!is_undefined(scr_step))
    {
        script_execute(scr_step);
    }
}
if (!(g.counter1 & 3))
{
    with (GOB1)
    {
        if (!state || ds_list_find_index(other.dl_gob1, id) == -1)
        {
            instance_destroy();
        }
    }
    with (ProjectileHostile)
    {
        if (!state || ds_list_find_index(other.dl_goc1, id) == -1)
        {
            instance_destroy();
        }
    }
    _i = ds_list_size(dl_gob2) - 1;
    while (_i >= 0)
    {
        if (!is_undefined(ds_list_find_value(dl_gob2, _i)) && instance_exists(ds_list_find_value(dl_gob2, _i)) && ds_list_find_value(dl_gob2, _i).state)
        {
            break;
        }
        ds_list_delete(dl_gob2, _i);
        _i--;
    }
    with (GOB2)
    {
        if (ds_list_find_index(other.dl_gob2, id) == -1)
        {
            instance_destroy();
        }
    }
}
