var _arg = 0;
var _X = argument[_arg++];
var _Y = argument[_arg++];
var _XSCALE = 1;
if (argument_count > _arg)
{
    _XSCALE = sign_(argument[_arg++]);
}
var _YSCALE = 1;
if (argument_count > _arg)
{
    _YSCALE = sign_(argument[_arg++]);
}
var _PALIDX = global.PI_MOB_RED;
if (argument_count > _arg)
{
    _PALIDX = argument[_arg++];
}
var _PRESET = 0;
if (argument_count > _arg)
{
    _PRESET = argument[_arg++];
}
var _mouth_open = -1;
if (argument_count > _arg)
{
    _mouth_open = argument[_arg++];
}
var _mouth = 0;
if (argument_count > _arg)
{
    _mouth = argument[_arg++];
}
var _horns = 0;
if (argument_count > _arg)
{
    _horns = argument[_arg++];
}
var _skull = 0;
if (argument_count > _arg)
{
    _skull = argument[_arg++];
}
var _nose = 0;
if (argument_count > _arg)
{
    _nose = argument[_arg++];
}
var _eyes = 0;
if (argument_count > _arg)
{
    _eyes = argument[_arg++];
}
var _pupils = 0;
if (argument_count > _arg)
{
    _pupils = argument[_arg++];
}
switch (_PRESET)
{
    case 1:
        if (!(_mouth_open + 1))
        {
            _mouth_open = 1;
        }
        if (!_mouth)
        {
            _mouth = 2;
        }
        if (!_horns)
        {
            _horns = 1;
        }
        if (!_skull)
        {
            _skull = 1;
        }
        if (!_nose)
        {
            _nose = 1;
        }
        if (!_eyes)
        {
            _eyes = 1;
        }
        if (!_pupils)
        {
            _pupils = 2;
        }
        break;
    case 2:
        if (!(_mouth_open + 1))
        {
            _mouth_open = 2;
        }
        if (!_mouth)
        {
            _mouth = 1;
        }
        if (!_horns)
        {
            _horns = 1;
        }
        if (!_skull)
        {
            _skull = 1;
        }
        if (!_nose)
        {
            _nose = 1;
        }
        if (!_eyes)
        {
            _eyes = 1;
        }
        if (!_pupils)
        {
            _pupils = 2;
        }
        break;
    case 3:
        if (!(_mouth_open + 1))
        {
            _mouth_open = 3;
        }
        if (!_mouth)
        {
            _mouth = 1;
        }
        if (!_horns)
        {
            _horns = 1;
        }
        if (!_skull)
        {
            _skull = 1;
        }
        if (!_nose)
        {
            _nose = 1;
        }
        if (!_eyes)
        {
            _eyes = 1;
        }
        if (!_pupils)
        {
            _pupils = 2;
        }
        break;
}
switch (_mouth)
{
    case 1:
        _mouth = 343;
        break;
    case 2:
        _mouth = 345;
        break;
    case 3:
        _mouth = 344;
        break;
}
switch (_horns)
{
    case 1:
        _horns = 346;
        break;
}
switch (_skull)
{
    case 1:
        _skull = 341;
        break;
    case 2:
        _skull = 342;
        break;
}
switch (_nose)
{
    case 1:
        _nose = 347;
        break;
}
switch (_eyes)
{
    case 1:
        _eyes = 348;
        break;
    case 2:
        _eyes = 349;
        break;
    case 3:
        _eyes = 352;
        break;
    case 4:
        _eyes = 353;
        break;
    case 5:
        _eyes = 350;
        break;
    case 6:
        _eyes = 351;
        break;
}
switch (_pupils)
{
    case 1:
        _pupils = 354;
        break;
    case 2:
        _pupils = 355;
        break;
}
var _yoff_mouth = 0;
var _yoff_skull = 0;
switch (_mouth_open)
{
    case 0:
        _yoff_mouth = 0;
        _yoff_skull = 0;
        break;
    case 1:
        _yoff_mouth = 1;
        _yoff_skull = 0;
        break;
    case 2:
        _yoff_mouth = 1;
        _yoff_skull = -1;
        break;
    case 3:
        _yoff_mouth = 2;
        _yoff_skull = -1;
        break;
}
pal_swap_set(global.palette_image, _PALIDX);
draw_sprite_(_mouth, 0, _X, _Y + _yoff_mouth, -1, _XSCALE, _YSCALE);
draw_sprite_(_horns, 0, _X, _Y + _yoff_skull, -1, _XSCALE, _YSCALE);
draw_sprite_(_skull, 0, _X, _Y + _yoff_skull, -1, _XSCALE, _YSCALE);
draw_sprite_(_nose, 0, _X, _Y + _yoff_skull, -1, _XSCALE, _YSCALE);
draw_sprite_(_eyes, 0, _X, _Y + _yoff_skull, -1, _XSCALE, _YSCALE);
draw_sprite_(_pupils, 0, _X, _Y + _yoff_skull, -1, _XSCALE, _YSCALE);
pal_swap_reset();
