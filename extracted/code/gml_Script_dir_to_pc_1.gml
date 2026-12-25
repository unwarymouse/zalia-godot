if (!global.pc.state)
{
    var _PC_X = global.pc.x;
    var _PC_Y = global.pc.y;
    set_xy(global.pc, global.pc.ww_, global.pc.hh_);
    var _DIR = dir_to_pc_(id);
    set_xy(global.pc, _PC_X, _PC_Y);
    return _DIR;
}
return dir_to_pc_(id);
