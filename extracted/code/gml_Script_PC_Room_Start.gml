show_debug_message(" PC_Room_Start()");
dev_start_pc_with();
depth = depth_def;
GO_init_palidx(global.PI_PC1);
var _color_order = "BWRGKYMC";
if (_color_order != global.PAL_BASE_COLOR_ORDER)
{
    var _parent_pi = global.PI_SPELL_PC1;
    var _new_pi = _parent_pi;
    var _count1 = val(ds_map_find_value(global.dm_pi, "SPELL_PC_Count"));
    for (_i = 0; _i < _count1; _i++)
    {
        _parent_pi = global.PI_SPELL_PC1 + _i;
        _new_pi = add_pi_permut(_parent_pi, _color_order, "cucco spell flash " + string(_i + 1));
        var _j = ds_grid_height(p.dg_PI_SEQ) - 1;
        while (_j >= 0)
        {
            if ((ds_grid_get(p.dg_PI_SEQ, 4, _j) - global.PI_SPELL_PC1) == _i)
            {
                ds_grid_set(p.dg_PI_SEQ, 5, _j, _new_pi);
            }
            _j--;
        }
    }
    _color_order = "RWBGMYKC";
    for (_i = 1; _i < 4; _i++)
    {
        ds_grid_set(p.dg_PI_SEQ, 1, _i, add_pi_permut(ds_grid_get(p.dg_PI_SEQ, 0, _i), _color_order, "cucco stun flash " + string(_i)));
    }
}
ds_grid_clear(dg_UwU_, 0);
var _i = ds_grid_width(dg_UwU_) - 1;
while (_i >= 0)
{
    ds_grid_set(dg_UwU_, _i, 0, choose(1, -1));
    ds_grid_set(dg_UwU_, _i, 1, choose(1, -1));
    ds_grid_set(dg_UwU_, _i, 2, global.PI_PC1 + irandom(val(ds_map_find_value(global.dm_pi, "PC_Count")) - 1));
    ds_grid_set(dg_UwU_, _i, 4, irandom(3) * 90);
    _i--;
}
ds_list_shuffle(dl_UwU_);
if (Disguise_enabled)
{
    var _SIZE = ds_list_size(dl_UwU_);
    var _dl1 = ds_list_create();
    var _dl2 = ds_list_create();
    var _ds1 = ds_stack_create();
    var _ds2 = ds_stack_create();
    ds_list_add(_dl1, behavior_WALK1, behavior_WALK2, behavior_WALK3, behavior_IDLE, behavior_CROUCH);
    _i = _SIZE - 1;
    while (_i >= 0)
    {
        if (ds_list_find_index(_dl1, ds_list_find_value(dl_UwU_, _i)) != -1)
        {
            ds_stack_push(_ds1, ds_list_find_value(dl_UwU_, _i));
        }
        else
        {
            ds_stack_push(_ds2, ds_list_find_value(dl_UwU_, _i));
        }
        _i--;
    }
    for (_i = 0; _i < _SIZE; _i++)
    {
        if (ds_list_find_index(_dl1, _i) != -1)
        {
            ds_list_add(_dl2, ds_stack_pop(_ds1));
        }
        else
        {
            ds_list_add(_dl2, ds_stack_pop(_ds2));
        }
    }
    if (ds_list_size(_dl2) == _SIZE)
    {
        ds_list_copy(dl_UwU_, _dl2);
    }
    ds_list_destroy(_dl1);
    _dl1 = undefined;
    ds_list_destroy(_dl2);
    _dl2 = undefined;
    ds_stack_destroy(_ds1);
    _ds1 = undefined;
    ds_stack_destroy(_ds2);
    _ds2 = undefined;
}
state = state_NULL;
Disguise_Head_idx = irandom(Disguise_Head_COUNT - 1);
Cucco_disguise_sprite = 0;
dg_Cucco_DISGUISE_SPRITES_idx1 = irandom(ds_grid_width(dg_Cucco_DISGUISE_SPRITES) - 1);
dg_Cucco_DISGUISE_SPRITES_idx2 = irandom(1);
RescueFairy_sprite = 0;
Rescue_x_start = 0;
Rescue_y_start = 0;
Rescue_x_end = 0;
Rescue_y_end = 0;
Rescue_x_dist = 0;
Rescue_y_dist = 0;
Rescue_x_duration = 0;
Rescue_y_duration = 0;
Rescue_x_time = 0;
Rescue_y_time = 0;
PC_set_behavior(behavior_IDLE);
fairy_sprite = 0;
xScale = 1;
Shadow_can_draw = 0;
HoldItem_timer = 0;
HoldItem_inst = -4;
HoldItem_object = 0;
HoldItem_sprite = 0;
HoldItem_palidx = global.PI_MOB_ORG;
walk_frame = 0;
landing_timer = 0;
WalkTo_active = 0;
hspd_dir = xScale;
hspd_dir_spawn = hspd_dir;
x_change = 0;
x_change_prev = 0;
vspd_dir = 1;
vspd_dir_spawn = vspd_dir;
y_change = 0;
y_change_prev = 0;
vspd_bounce = VSPD_BOUNCE1;
vspd_grav = GRAVITY2;
ogr = 0;
attack_phase = 0;
stab_type = 0;
is_dead = 0;
in_restore_house = 0;
g.pc_lock = 0;
colliding_elevator = -4;
colliding_locked_door = 0;
Input.dHeld = 0;
control = 0;
DrownLiquid_y = 0;
DrownLiquid_depth = 0;
Cucco_damage_taken = 0;
Cucco_damaged_count = 0;
Cucco_rage_state = 0;
Cucco_rage_timer = 0;
Cucco_rage_tokens = 0;
ds_grid_clear(dg_Cucco_rage, 0);
TransformHumanClipCorrect_timer = 0;
cs_btm_inst = -4;
setCSOffsets();
PC_update_shield_hb();
SwordHB_collidable = 0;
SwordHB_can_draw = SwordHB_collidable;
SwordHB_x_base = 0;
SwordHB_y_base = 0;
SwordHB_xoff = 0;
SwordHB_yoff = 0;
SwordHB_x = 0;
SwordHB_y = 0;
SwordHB_w = SwordHB_W;
SwordHB_h = SwordHB_H;
SCS_can_draw = 0;
SCS_x = 0;
SCS_y = 0;
SCS_draw_x = 0;
SCS_draw_y = 0;
