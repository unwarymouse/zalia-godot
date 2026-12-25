if (global.pc.iframes_timer)
{
    exit;
}
var _INST = argument[0];
var _ALT_DMG = undefined;
if (argument_count > 1)
{
    _ALT_DMG = argument[1];
}
if (!_INST && is_undefined(_ALT_DMG))
{
    exit;
}
if (_INST)
{
    f.xpDrain = ds_list_find_value(g.dl_XP_DRAIN, _INST.xp_drain);
}
var _damage = 0;
if (!is_undefined(_ALT_DMG))
{
    _damage = _ALT_DMG;
}
else if (_INST)
{
    var _DAMAGE = ds_grid_get(g.dg_enemy_damage, f.level_lif - 1, _INST.attack_level);
    _damage = _DAMAGE;
    if (_damage)
    {
        switch (sign(g.spells_active & 1) + sign(f.items & 8192))
        {
            default:
                _damage = _DAMAGE;
                break;
            case 1:
                _damage = _DAMAGE >> 1;
                break;
            case 2:
                _damage = round(_DAMAGE * 0.33);
                break;
        }
        _damage = max(1, _damage);
    }
}
if (g.DevTools_state)
{
    if ((g.dev_invState & 3) == 2)
    {
        exit;
    }
    if ((g.dev_invState & 3) == 1)
    {
        _damage = 0;
    }
}
adjust_stat(-_damage, 0);
with (global.pc)
{
    attack_phase = 0;
    iframes_timer = 4;
    stun_timer = Stun_DURATION1;
    if (is_cucco && CUCCO_KNOCKBACK_REDUCTION)
    {
        stun_timer = Stun_DURATION2;
    }
    if (f.hp <= 0)
    {
        is_dead = 1;
    }
    if (_INST)
    {
        var _AMOUNT = 13;
        if (is_cucco && CUCCO_KNOCKBACK_REDUCTION)
        {
            _AMOUNT = 12;
        }
        pushback_pc(_INST.x, _AMOUNT);
    }
    else if ((xScale && !(cs & 2)) || (!xScale && !(cs & 1)))
    {
        hspd = (10 * -xScale) & 255;
    }
    if (!HoldItem_timer && g.gui_state == g.gui_state_NONE)
    {
        if (!is_fairy)
        {
            cs &= -5;
            vspd = VSPD_DAMAGE;
        }
    }
    if (g.mod_PC_CUCCO_3 && is_cucco && _damage)
    {
        Cucco_damaged_count++;
        Cucco_damage_taken += _damage;
        var _HP_MAX = get_stat_max("_Heart");
        if (_damage >= round(_HP_MAX * 0.5) || Cucco_damage_taken >= round(_HP_MAX * 0.7) || (Cucco_damage_taken >= round(_HP_MAX * 0.15) && Cucco_damaged_count >= 32) || (Cucco_damage_taken >= round(_HP_MAX * 0.4) && Cucco_damaged_count >= 3))
        {
            Cucco_rage_tokens++;
            Cucco_damaged_count = 0;
            Cucco_damage_taken = 0;
        }
    }
}
aud_play_sound(get_audio_theme_track("_PC_Damage"));
