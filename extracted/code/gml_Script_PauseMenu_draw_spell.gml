argument3 += g.mod_MENU_SPELLS_XOFF;
argument4 += g.mod_MENU_SPELLS_YOFF;
if (g.mod_SHOW_MAGIC_REMAINING_NUM && argument0)
{
    argument4 += 16;
}
if (g.spell_selected == argument0)
{
    _x = argument3 + 8;
    _y = argument4 + 8;
    draw_spr_aligned(SPR_ICON_SPL, _x, _y, -1, -1, PI_MENU1);
}
if (argument2 < 10)
{
    argument1 += "00";
}
else if (argument2 < 100)
{
    argument1 += "0";
}
argument1 += string(argument2);
var _x = argument3 + 16;
var _y = argument4 + 8;
draw_text_(_x, _y, argument1, -1, argument5);
