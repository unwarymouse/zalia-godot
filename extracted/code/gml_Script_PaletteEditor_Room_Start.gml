ds_list_clear(dl_hist_sess);
ds_list_clear(dl_hist_room);
ds_list_add(dl_hist_room, p.pal_rm_curr);
pal_before_edit_sess = "";
timer = DELAY4_DUR;
state = state_IDLE;
