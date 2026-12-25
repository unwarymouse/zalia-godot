if (g.mod_SHOW_MAGIC_REMAINING_NUM && Window_vertical_draw_section_count)
{
    var _spell_bit = -1;
    var _text = Head_TEXT;
    var _amount = f.mp >> 1;
    var _x = Window_xl0;
    var _y = drawY;
    _y -= 1;
    PauseMenu_draw_spell(_spell_bit, _text, _amount, _x, _y, PI_MENU1);
}
for (var _i = 0; _i < (Window_vertical_draw_section_count - 1); _i++)
{
    if (_i >= g.SPELL_COUNT)
    {
        break;
    }
    var _spell_bit = 1 << _i;
    if (!(f.spells & _spell_bit))
    {
        continue;
    }
    var _text;
    if (_spell_bit == 8 && g.CuccoSpell2_Acquired && g.CuccoSpell2_Option)
    {
        _text = SPELL_TEXT_CUCCO;
    }
    else
    {
        _text = ds_list_find_value(dl_spell_str, _i);
    }
    var _amount = get_spell_cost(_spell_bit);
    var _x = Window_xl0;
    var _y = drawY + (_i << 4);
    _y -= 1;
    var _pi;
    if (g.mod_IndicateSpellUnaffordable && (f.mp - _amount) < 0)
    {
        _pi = global.spell_unaffordable_pi;
    }
    else if (g.mod_IndicateSpellActive && g.spells_active & _spell_bit)
    {
        _pi = global.spell_futile_pi;
    }
    else
    {
        _pi = PI_MENU1;
    }
    _amount = _amount >> 1;
    PauseMenu_draw_spell(_spell_bit, _text, _amount, _x, _y, _pi);
}
