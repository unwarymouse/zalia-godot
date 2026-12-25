var _SOLID = collide_solid_inst(argument1, argument2);
if (_SOLID && _SOLID != argument0 && _SOLID.solid_type && isVal(_SOLID.solid_type, 1, 2) && !(argument0.solid_type == 2 && _SOLID.solid_type == 2))
{
    return _SOLID.solid_type;
}
return 0;
