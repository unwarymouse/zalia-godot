held = 0;
heldV = 0;
heldH = 0;
heldHV = 0;
heldS = 0;
heldC = 0;
heldSC = 0;
if (Right_held)
{
    held |= R;
    heldH |= R;
    heldHV |= R;
}
if (Left_held)
{
    held |= L;
    heldH |= L;
    heldHV |= L;
}
if (Down_held)
{
    held |= D;
    heldV |= D;
    heldHV |= D;
}
if (Up_held)
{
    held |= U;
    heldV |= U;
    heldHV |= U;
}
if (Pause_held)
{
    held |= S;
    heldS |= S;
    heldSC |= S;
}
if (Magic_held)
{
    held |= E;
    heldS |= E;
    heldSC |= E;
}
if (Attack_held)
{
    held |= B;
    heldC |= B;
    heldSC |= B;
}
if (Jump_held)
{
    held |= A;
    heldC |= A;
    heldSC |= A;
}
