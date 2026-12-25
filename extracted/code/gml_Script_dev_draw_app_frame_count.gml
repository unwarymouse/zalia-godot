if (global.App_frame_count_can_draw || global.App_frame_count_unpaused_can_draw || global.Room_frame_count_can_draw)
{
    var _PAD1 = 1;
    var _PAD_Y = 4;
    var _XL = viewXL() + 8;
    var _YT = viewYB() - 16;
    var _H1 = 8 + (_PAD1 << 1);
    var _text = "";
    var _yt;
    if (global.App_frame_count_can_draw)
    {
        _text = string(global.App_frame_count);
        var _w = (string_length(_text) << 3) + (_PAD1 << 1);
        var _xl = _XL;
        _yt = _YT;
        draw_rect(0, _xl - _PAD1, _yt - _PAD1, _w, _H1);
        draw_text_(_xl, _yt, _text, -1, global.PI_GUI1);
    }
    if (global.App_frame_count_unpaused_can_draw)
    {
        _text = string(global.App_frame_count_unpaused);
        var _w = (string_length(_text) << 3) + (_PAD1 << 1);
        var _xl = _XL;
        _yt -= _PAD1;
        _yt -= _PAD_Y;
        _yt -= _PAD1;
        _yt -= 8;
        draw_rect(0, _xl - _PAD1, _yt - _PAD1, _w, _H1);
        draw_text_(_xl, _yt, _text, -1, global.PI_GUI1);
    }
    if (global.App_frame_count_unpaused_can_draw)
    {
        _text = string(global.Room_frame_count);
        var _w = (string_length(_text) << 3) + (_PAD1 << 1);
        var _xl = _XL;
        _yt -= _PAD1;
        _yt -= _PAD_Y;
        _yt -= _PAD1;
        _yt -= 8;
        draw_rect(0, _xl - _PAD1, _yt - _PAD1, _w, _H1);
        draw_text_(_xl, _yt, _text, -1, global.PI_GUI1);
    }
}
