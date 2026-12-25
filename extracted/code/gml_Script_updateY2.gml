var _Y_CHANGE = vspd - ((vspd & 128) << 1);
set_xy(id, x, y + _Y_CHANGE);
y_change += _Y_CHANGE;
vspd_grav += argument0;
vspd += (vspd_grav > 255);
vspd_grav &= 255;
vspd &= 255;
if (vspd < 128 && vspd >= argument1)
{
    vspd_grav = 0;
}
