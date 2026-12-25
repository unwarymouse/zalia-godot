pressed = 0;
pressedV = 0;
pressedH = 0;
pressedHV = 0;
pressedS = 0;
pressedC = 0;
pressedSC = 0;
if (Right_pressed)
{
    pressed |= R;
    pressedH |= R;
    pressedHV |= R;
}
if (Left_pressed)
{
    pressed |= L;
    pressedH |= L;
    pressedHV |= L;
}
if (Down_pressed)
{
    pressed |= D;
    pressedV |= D;
    pressedHV |= D;
}
if (Up_pressed)
{
    pressed |= U;
    pressedV |= U;
    pressedHV |= U;
}
if (Pause_pressed)
{
    pressed |= S;
    pressedS |= S;
    pressedSC |= S;
}
if (Magic_pressed)
{
    pressed |= E;
    pressedS |= E;
    pressedSC |= E;
}
if (Attack_pressed)
{
    pressed |= B;
    pressedC |= B;
    pressedSC |= B;
}
if (Jump_pressed)
{
    pressed |= A;
    pressedC |= A;
    pressedSC |= A;
}
