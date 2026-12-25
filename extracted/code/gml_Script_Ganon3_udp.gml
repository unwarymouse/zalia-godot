can_draw_self = sub_state < sub_state_EXPLODE_BODY;
Skull_can_draw = can_draw_self;
SkullAura_can_draw = Skull_can_draw && SkullClingState == SkullClingState_FREE;
if (!can_draw_self && sub_state == sub_state_EXPLODE_BODY && Explosion_timer && Explosion_timer >= EXPLOSION_CUE6)
{
    if (Explosion_timer >= EXPLOSION_CUE8 || (Explosion_timer >= EXPLOSION_CUE7 && Explosion_timer & 2))
    {
        can_draw_self = 1;
    }
    if (Explosion_timer >= EXPLOSION_CUE7 || (Explosion_timer >= EXPLOSION_CUE6 && Explosion_timer & 2))
    {
        Skull_can_draw = 1;
    }
}
SkullAura_can_draw &= Skull_can_draw;
SkullAura_can_draw &= !(g.counter1 & 3);
Crystal_can_draw = Skull_can_draw;
Crystal_sprite = Crystal_SPRITE2;
if (Attack_id == Attack1_ID && BattleState >= BattleState_Attack1_IDLE)
{
    SPRITES_idx = 1;
}
else
{
    SPRITES_idx = 0;
}
if (SlimeChange_timer)
{
    var _TIMING = SlimeChange_timer >= SlimeChange_DUR1;
    _TIMING += (SlimeChange_timer >= (SlimeChange_DUR1 + SlimeChange_DUR2));
    _TIMING = 2 << _TIMING;
    _TIMING--;
    if (!(SlimeChange_timer & _TIMING))
    {
        SPRITES_idx = !SPRITES_idx;
    }
}
else if (SkullClingState == SkullClingState_CLING && stun_timer && stun_timer & 2 && stun_timer <= (STUN_DURATION1 - (STUN_DURATION1 >> 2)))
{
    SPRITES_idx = 1;
}
else if (SkullClingState == SkullClingState_FREE)
{
    SPRITES_idx = 1;
}
