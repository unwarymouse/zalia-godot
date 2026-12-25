if (!Input.Attack_held)
{
    StabFrenzy_charge_counter = 0;
    exit;
}
if (f.items & 32768 && !(g.pc_lock & 4096))
{
    if (StabFrenzy_charge_counter < StabFrenzy_charge_counter_DURATION)
    {
        StabFrenzy_charge_counter++;
        exit;
    }
    if (StabFrenzy_charge_counter == StabFrenzy_charge_counter_DURATION)
    {
        if (attack_phase == 0 || attack_phase == 4)
        {
            StabFrenzy_charge_counter = 128 + attack_phase_DURATION1;
        }
    }
}
