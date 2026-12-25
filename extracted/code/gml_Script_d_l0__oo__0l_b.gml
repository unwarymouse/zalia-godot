var _TIME1 = 3600;
_TIME1 = 256;
var _TIME2 = 256;
var _BUTTON_ENABLE = Input.GP_Up_held;
var _BUTTON_DISABLE = _BUTTON_ENABLE;
var _C1 = gui_state == gui_state_DIALOGUE1 && dialogue_source && dialogue_source.is_talking && (_BUTTON_ENABLE || _BUTTON_DISABLE) && !Input.heldH && !Input.heldSC;
if (_C1 && dialogue_source.dialogue_datakey == _8w8_)
{
    if (_OwO_ >= 0)
    {
        _OwO_++;
    }
    if ((_BUTTON_ENABLE && !_YwY_ && _OwO_ >= _TIME1) || (_BUTTON_DISABLE && _YwY_ && _OwO_ >= _TIME2))
    {
        _YwY_ = !_YwY_;
        _OwO_ = -1;
        if (_YwY_)
        {
            aud_play_combo1(17);
        }
        else
        {
            aud_play_combo1(18);
        }
    }
}
else if (_OwO_)
{
    _OwO_--;
}
if (_OwO_ == -1 && gui_state == gui_state_NONE)
{
    _OwO_ = 0;
}
if (_C1 && dialogue_source.dialogue_datakey == _8x8_)
{
    if (_OxO_ >= 0)
    {
        _OxO_++;
    }
    if ((_BUTTON_ENABLE && !_YxY_ && _OxO_ >= _TIME1) || (_BUTTON_DISABLE && _YxY_ && _OxO_ >= _TIME2))
    {
        _YxY_ = !_YxY_;
        _OxO_ = -1;
        if (_YxY_)
        {
            aud_play_combo1(17);
        }
        else
        {
            aud_play_combo1(18);
        }
    }
}
else if (_OxO_)
{
    _OxO_--;
}
if (_OxO_ == -1 && gui_state == gui_state_NONE)
{
    _OxO_ = 0;
}
