ds_grid_set(dg_fire, argument0, 2, 0);
ds_grid_set(dg_fire, argument0, 3, Fire_DURATION1);
ds_grid_set(dg_fire, argument0, 0, -3 + irandom(5));
ds_grid_set(dg_fire, argument0, 1, -3 + irandom(5));
if ((argument0 % Slime_CLMS) == 0 || (argument0 % Slime_CLMS) == (Slime_CLMS - 1))
{
    ds_grid_set(dg_fire, argument0, 0, ds_grid_get(dg_fire, argument0, 0) + ((irandom(3) + 1) * sign_(_p.x < x)));
}
if (argument1 == 0)
{
    ds_grid_set(dg_fire, argument0, 1, ds_grid_get(dg_fire, argument0, 1) + (irandom(3) + 1));
}
