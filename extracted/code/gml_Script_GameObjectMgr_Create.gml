var _START_TIME = current_time;
show_debug_message("");
show_debug_message("GameObjectMgr_Create() START");
g.go_mgr = id;
update_idx = 0;
UPDATE_COUNT = max(32, 32);
counter = 0;
uIdxSwap_gob = -1;
uIdxSwap_goc = -1;
dl_gob1 = ds_list_create();
repeat (32)
{
    ds_list_add(dl_gob1, -4);
}
dl_gob2 = ds_list_create();
dl_goc1 = ds_list_create();
repeat (32)
{
    ds_list_add(dl_goc1, -4);
}
dl_goc2 = ds_list_create();
repeat (6)
{
    ds_list_add(dl_goc2, -4);
}
show_debug_message("GameObjectMgr_Create() END. " + string(current_time - _START_TIME));
show_debug_message("");
