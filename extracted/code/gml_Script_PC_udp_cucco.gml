var _CROUCHING = !!Cucco_crouching_state;
var _HEAD_FWRD = hspd && walk_frame == 0;
var _ATTACKING = 0;
switch (Draw_behavior)
{
    case behavior_STAB_STAND:
        _ATTACKING = 1;
        break;
    case behavior_STAB_CROUCH:
        _ATTACKING = 1;
        break;
    case behavior_STAB_DOWN:
        _ATTACKING = g.CUCCO_CAN_THRUST_D && f.Cucco_skills & f.CuccoSkill_THRUST_D;
        break;
    case behavior_STAB_UP:
        _ATTACKING = g.CUCCO_CAN_THRUST_U && f.Cucco_skills & f.CuccoSkill_THRUST_U;
        break;
}
draw_yoff = 0;
Cucco_disguise_sprite = 0;
if (Disguise_enabled)
{
    var _IDX = !(g.counter1 & 16);
    Cucco_disguise_sprite = ds_grid_get(dg_Cucco_DISGUISE_SPRITES, dg_Cucco_DISGUISE_SPRITES_idx1, _IDX);
    Cucco_sprite_body = Cucco_disguise_sprite;
    exit;
}
else if (Draw_behavior == behavior_DAMAGE)
{
    Cucco_sprite_body = 617;
    exit;
}
Cucco_eye_can_draw = 1;
Cucco_eye_xoff = 2;
Cucco_eye_yoff = -5;
if (HoldItem_timer || Draw_behavior == behavior_HOLD_ITEM1 || Draw_behavior == behavior_HOLD_ITEM2 || Draw_behavior == behavior_HOLD_ITEM3 || Draw_behavior == behavior_HOLD_ITEM4 || Draw_behavior == behavior_HOLD_ITEM5)
{
    HoldItem_x_scale = xScale;
    Cucco_eye_can_draw = 1;
    Cucco_eye_xoff = 2 * HoldItem_x_scale;
    Cucco_eye_xoff -= !HoldItem_x_scale;
    Cucco_eye_yoff = -5;
    Cucco_sprite_body = Cucco_SPRITE_BODY1;
    Cucco_sprite_legs = Cucco_SPRITE_LEGS1;
    Cucco_sprite_wing = Cucco_SPRITE_WING2;
    Cucco_sprite_wing_yoff = 0;
    exit;
}
Cucco_sprite_body = Cucco_SPRITE_BODY1;
if (_HEAD_FWRD && !ogr)
{
    Cucco_sprite_body = Cucco_SPRITE_BODY2;
}
if (Cucco_crouching_state)
{
    if (Cucco_crouching_state == 2)
    {
        if (_HEAD_FWRD)
        {
            Cucco_sprite_body = Cucco_SPRITE_BODY8;
        }
        else
        {
            Cucco_sprite_body = Cucco_SPRITE_BODY7;
        }
    }
    else if (_HEAD_FWRD)
    {
        Cucco_sprite_body = Cucco_SPRITE_BODY5;
    }
    else
    {
        Cucco_sprite_body = Cucco_SPRITE_BODY4;
    }
}
if (_ATTACKING)
{
    Cucco_sprite_body = Cucco_SPRITE_BODY3;
}
if (Draw_behavior == behavior_DRAWBACK && attack_phase && attack_phase < 4 && stab_type == 1)
{
    Cucco_sprite_body = Cucco_SPRITE_BODY6;
}
var _frame = 0;
if (!ogr)
{
    if (_CROUCHING || Draw_behavior == behavior_WALK1 || Draw_behavior == behavior_WALK2 || Draw_behavior == behavior_WALK3)
    {
        _frame = walk_frame + 1;
    }
}
else
{
    _frame = 1;
    if (Cucco_is_slowfalling)
    {
        if (Cucco_counter1 < 11)
        {
            Cucco_counter1++;
        }
        else
        {
            Cucco_counter1 = 0;
        }
        _frame = (Cucco_counter1 >> 2) + 1;
    }
}
Cucco_sprite_legs = 0;
switch (_frame)
{
    case 0:
        Cucco_sprite_legs = Cucco_SPRITE_LEGS1;
        break;
    case 1:
        Cucco_sprite_legs = Cucco_SPRITE_LEGS4;
        break;
    case 2:
        Cucco_sprite_legs = Cucco_SPRITE_LEGS3;
        break;
    case 3:
        Cucco_sprite_legs = Cucco_SPRITE_LEGS2;
        break;
}
Cucco_eye_can_draw = 1;
if (!ogr && !attack_phase && !hspd && Draw_behavior == behavior_IDLE)
{
    if (!(Cucco_counter4 & 255))
    {
        Cucco_counter4 += irandom(192);
    }
    Cucco_counter4 = (Cucco_counter4 + 1) & 1023;
    if (Cucco_counter4 & 256 && (Cucco_counter4 & 255) > 248)
    {
        Cucco_eye_can_draw = 0;
    }
}
Cucco_eye_xoff = 2;
Cucco_eye_yoff = -5;
switch (Cucco_sprite_body)
{
    case Cucco_SPRITE_BODY1:
        Cucco_eye_xoff = 2;
        Cucco_eye_yoff = -5;
        break;
    case Cucco_SPRITE_BODY2:
        Cucco_eye_xoff = 3;
        Cucco_eye_yoff = -5;
        break;
    case Cucco_SPRITE_BODY3:
        Cucco_eye_xoff = 9;
        Cucco_eye_yoff = 0;
        break;
    case Cucco_SPRITE_BODY4:
        Cucco_eye_xoff = 3;
        Cucco_eye_yoff = -1;
        break;
    case Cucco_SPRITE_BODY5:
        Cucco_eye_xoff = 4;
        Cucco_eye_yoff = -1;
        break;
    case Cucco_SPRITE_BODY6:
        Cucco_eye_xoff = 1;
        Cucco_eye_yoff = -4;
        break;
    case Cucco_SPRITE_BODY7:
        Cucco_eye_xoff = 4;
        Cucco_eye_yoff = 1;
        break;
    case Cucco_SPRITE_BODY8:
        Cucco_eye_xoff = 5;
        Cucco_eye_yoff = 1;
        break;
}
if (Cucco_sprite_body == Cucco_SPRITE_BODY3)
{
    switch (Draw_behavior)
    {
        case behavior_STAB_UP:
            Cucco_eye_xoff = 0;
            Cucco_eye_yoff = -10;
            break;
        case behavior_STAB_DOWN:
            Cucco_eye_xoff = -1;
            Cucco_eye_yoff = 9;
            break;
    }
}
Cucco_eye_xoff *= xScale;
Cucco_eye_xoff -= !xScale;
Cucco_eye_yoff *= yScale;
Cucco_eye_yoff -= !yScale;
Cucco_sprite_wing = Cucco_SPRITE_WING1;
if (Draw_behavior == behavior_STAB_STAND || Draw_behavior == behavior_STAB_CROUCH)
{
    Cucco_sprite_wing = Cucco_SPRITE_WING2;
}
else
{
    if (ogr)
    {
        Cucco_counter2++;
        Cucco_sprite_wing = Cucco_SPRITE_WING2;
        if (vspd & 128 && Cucco_counter2 & 4)
        {
            Cucco_sprite_wing = Cucco_SPRITE_WING1;
        }
        else if (Cucco_is_slowfalling)
        {
            if (Cucco_counter2 & 16 && Cucco_counter2 & 4)
            {
                Cucco_sprite_wing = Cucco_SPRITE_WING1;
            }
        }
        else if (!Cucco_is_slowfalling)
        {
            if (Draw_behavior == behavior_STAB_DOWN)
            {
            }
        }
    }
    else
    {
        Cucco_counter2 = 17;
    }
    if (!ogr && isVal(Cucco_sprite_body, Cucco_SPRITE_BODY1, Cucco_SPRITE_BODY2))
    {
        var _TIMING = 256;
        if (!Cucco_counter3)
        {
            Cucco_counter3 = irandom(_TIMING >> 2);
        }
        Cucco_counter3 = (Cucco_counter3 + 1) & (_TIMING - 1);
        if (Cucco_counter3 == (_TIMING - 16) && !irandom(4))
        {
            Cucco_counter3 += 8;
        }
        if (Cucco_counter3 >= (_TIMING - 16) && Cucco_counter3 & 4)
        {
            Cucco_sprite_wing = Cucco_SPRITE_WING2;
        }
    }
    else
    {
        Cucco_counter3 = 0;
    }
}
Cucco_sprite_wing_yoff = 0;
if (Cucco_sprite_wing == Cucco_SPRITE_WING1)
{
    if (_ATTACKING)
    {
        Cucco_sprite_wing_yoff = -1;
    }
    else
    {
        switch (Cucco_sprite_body)
        {
            case Cucco_SPRITE_BODY1:
                Cucco_sprite_wing_yoff += 0;
                break;
            case Cucco_SPRITE_BODY2:
                Cucco_sprite_wing_yoff += -1;
                break;
            case Cucco_SPRITE_BODY3:
                Cucco_sprite_wing_yoff += -1;
                break;
            case Cucco_SPRITE_BODY4:
                Cucco_sprite_wing_yoff += 1;
                break;
            case Cucco_SPRITE_BODY5:
                Cucco_sprite_wing_yoff += 0;
                break;
            case Cucco_SPRITE_BODY6:
                Cucco_sprite_wing_yoff += 1;
                break;
            case Cucco_SPRITE_BODY7:
                Cucco_sprite_wing_yoff += 1;
                break;
            case Cucco_SPRITE_BODY8:
                Cucco_sprite_wing_yoff += 0;
                break;
        }
    }
}
