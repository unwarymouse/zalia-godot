if (!global.use_pal_swap || !argument[1] || argument[1] >= global.palette_image_w)
{
    exit;
}
if (global.palette_image_IS_SURFACE)
{
    if (!surface_exists(argument[0]))
    {
        exit;
    }
}
else if (!sprite_exists(argument[0]))
{
    exit;
}
shader_set(global.Pal_Shader);
var _Palette_IMAGE = argument[0];
var _Palette_INDEX = argument[1];
var _TEX;
if (global.palette_image_IS_SURFACE)
{
    _TEX = surface_get_texture(_Palette_IMAGE);
}
else
{
    _TEX = sprite_get_texture(_Palette_IMAGE, 0);
}
texture_set_stage(global.Pal_Texture, _TEX);
var _Texel_W = texture_get_texel_width(_TEX);
var _Texel_H = texture_get_texel_height(_TEX);
var _Texel_W_ = _Texel_W * 0.5;
var _Texel_H_ = _Texel_H * 0.5;
var _VAL0, _VAL1, _VAL2, _VAL3;
if (global.palette_image_IS_SURFACE)
{
    _VAL0 = _Texel_W_;
    _VAL1 = _Texel_H_;
    _VAL2 = 1 + _Texel_W_;
    _VAL3 = 1 + _Texel_H_;
}
else
{
    var _UVs = sprite_get_uvs(_Palette_IMAGE, 0);
    _VAL0 = _UVs[0] + _Texel_W_;
    _VAL1 = _UVs[1] + _Texel_H_;
    _VAL2 = _UVs[2] + _Texel_W_;
    _VAL3 = _UVs[3] + _Texel_H_;
    _UVs = 0;
}
shader_set_uniform_f(global.Pal_Texel_Size, _Texel_W, _Texel_H);
shader_set_uniform_f(global.Pal_UVs, _VAL0, _VAL1, _VAL2, _VAL3);
shader_set_uniform_f(global.Pal_Index, _Palette_INDEX);
