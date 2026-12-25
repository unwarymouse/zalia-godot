var _HSPD = (abs8b(Skull_hspd) >> 4) & 15;
var _VSPD = (abs8b(Skull_vspd) >> 4) & 15;
Skull_x += (_HSPD * byte_dir(Skull_hspd));
Skull_y += (_VSPD * byte_dir(Skull_vspd));
