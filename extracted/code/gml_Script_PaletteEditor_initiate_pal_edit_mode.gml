gui_state_at_sess_start = g.gui_state;
g.gui_state = g.gui_state_EDIT_PAL;
pal_before_edit_sess = p.pal_rm_curr;
pal_during_edit = pal_before_edit_sess;
PalEdit_ViewColorInfo_enabled = 0;
timer = DELAY1_DUR;
state = state_EDIT1A;
