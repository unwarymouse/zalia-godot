var _OBJ = argument0;
var _VER = argument1;
var _facingDir = facing_dir;
if (Input.heldH)
{
    facing_dir = -sign_(Input.heldH & 1);
}
else
{
    facing_dir = -sign_(rand() & 1);
}
with (GameObject_create(0, 0, _OBJ, _VER))
{
    facing_dir = other.facing_dir;
    other.facing_dir = _facingDir;
    var _XL = viewXL() + (viewW() * !facing_dir);
    _XL -= ww_;
    _XL += (((global.pc.yt & 255) < 3) * facing_dir);
    var _YT = (global.pc.yt + global.pc.hh) - 34;
    set_xlyt(id, _XL, _YT);
    hspd = (HSPD1 * facing_dir) & 255;
    counter = 255;
    return id;
}
