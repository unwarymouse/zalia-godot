var _ARGS = argument_count;
var _arg = 0;
var _X = argument[_arg++];
var _Y = argument[_arg++];
var _OBJ = argument[_arg++];
var _VER = argument[_arg++];
with (instance_create(_X, _Y, _OBJ))
{
    var _OBJ_NAME = object_get_name(object_index);
    Challenge_init();
    state = state_NORMAL;
    ver = _VER;
    GameObject_create_1a();
    challenge_id = _OBJ_NAME + hex_str(ver);
    if (!is_undefined(scr_init2))
    {
        script_execute(scr_init2);
    }
    return id;
}
