var _C1 = g.mod_StabFrenzy && StabFrenzy_charge_counter > 128 && Input.Attack_held;
if (!Input.Attack_pressed && !_C1)
{
    exit;
}
if ((!Input.dHeld && g.pc_lock & 16) || (Input.dHeld && g.pc_lock & 32))
{
    exit;
}
if (!ogr && !g.control1_timer && !_C1)
{
    hspd = 0;
}
if (Disguise_enabled)
{
    exit;
}
var _PHASE0 = attack_phase == 0;
var _PHASE4 = attack_phase == 4;
if (_PHASE0 || _PHASE4)
{
    var _C2 = _PHASE0 || (_PHASE4 && attack_timer < (attack_phase_DURATION2 - 1));
    if (Input.Attack_pressed || (_C1 && _C2))
    {
        if (_PHASE4 || Input.dHeld || Cucco_crouching_state == 2)
        {
            aud_play_sound(get_audio_theme_track("_Stab"));
        }
        attack_phase = 1 + _PHASE4;
        attack_timer = attack_phase_DURATION1;
        stab_type = !Input.dHeld && Cucco_crouching_state != 2;
        if (_C1)
        {
            StabFrenzy_charge_counter--;
        }
    }
}
