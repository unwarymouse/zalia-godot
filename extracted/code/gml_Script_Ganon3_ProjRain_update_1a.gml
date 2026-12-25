if (sub_state != sub_state_BATTLE)
{
    exit;
}
if (!GO_can_collide_this_frame(argument0))
{
    exit;
}
var _collided = 0;
var _X = ds_grid_get(dg_ProjRain, argument0, 0);
var _Y = ds_grid_get(dg_ProjRain, argument0, 1);
var _RAD = 2;
if (collide_pc_shield(_X, _Y, 1, 1, _RAD))
{
    _collided = 1;
    aud_play_sound(get_audio_theme_track("_HitShield"));
}
else if (collide_pc_body(_X, _Y, 1, 1, _RAD))
{
    _collided = 1;
    if (!global.pc.iframes_timer)
    {
        PC_take_damage(id, 12);
    }
}
if (_collided)
{
    ds_grid_set(dg_ProjRain, argument0, 1, ds_grid_get(dg_ProjRain, argument0, 1) - 2);
    ds_grid_set(dg_ProjRain, argument0, 5, 14);
    ds_grid_set(dg_ProjRain, argument0, 4, 2);
}
