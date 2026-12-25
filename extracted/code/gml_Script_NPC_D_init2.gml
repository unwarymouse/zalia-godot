sprite_datakey = "_Jack";
Product1_OBJ = 0;
Product2_OBJ = 0;
Product3_OBJ = 0;
Product1_COST = 10;
Product1_COST2 = Product1_COST >> 1;
Product1_COST3 = Product1_COST2 >> 1;
Product1_cost = Product1_COST;
Product2_COST = 10;
Product3_COST = 10;
switch (ver)
{
    case 1:
        Product1_OBJ = val(ds_map_find_value(g.dm_ITEM, hex_str(16777216) + "_Object"), 177);
        Product1_COST = 5000;
        if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
        {
            Product1_COST = val(ds_map_find_value(f.dm_rando, "_Map2_Cost"), Product1_COST);
        }
        break;
    case 2:
        Product1_OBJ = val(ds_map_find_value(g.dm_ITEM, hex_str(8388608) + "_Object"), 176);
        Product1_COST = 2000;
        if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
        {
            Product1_COST = val(ds_map_find_value(f.dm_rando, "_Map1_Cost"), Product1_COST);
        }
        break;
}
var _val = 20;
Product1_COST2 = max(_val, Product1_COST >> 1);
Product1_COST3 = max(_val >> 1, Product1_COST2 >> 1);
Product1_cost = Product1_COST;
Bargaining_ENABLED = 1;
GO_sprite_init(NPC_get_init_sprite(id));
update_body_hb_1a();
var _a = 1;
SUB_STATE_IDLE1 = _a++;
SUB_STATE_IDLE2 = _a++;
SUB_STATE_OFFER = _a++;
SUB_STATE_LOWP = _a++;
SUB_STATE_UNLOCK = _a++;
sub_state = SUB_STATE_IDLE1;
hspd = 0;
ITEM_BIT = val(ds_map_find_value(g.dm_ITEM, object_get_name(Product1_OBJ) + "_Bit"));
Merchant_NUM = val(ds_map_find_value(g.dm_spawn, dk_spawn + "_Merchant" + "_Num"));
var _i = val(ds_map_find_value(g.dm_spawn, "_Merchant_Count"));
while (_i >= 1)
{
    if (!is_undefined(ds_map_find_value(g.dm_spawn, "_Merchant" + hex_str(_i) + "_Rm" + "_Name")) && g.rm_name == ds_map_find_value(g.dm_spawn, "_Merchant" + hex_str(_i) + "_Rm" + "_Name"))
    {
        Merchant_NUM = _i;
        break;
    }
    _i--;
}
var _datakey = "_Merchant" + hex_str(Merchant_NUM);
OfferDeclined_DATAKEY = _datakey + "_OfferDeclined";
Paid_DATAKEY = _datakey + "01" + "_Paid";
if (val(ds_map_find_value(f.dm_quests, Paid_DATAKEY)))
{
    timer = 0;
    sub_state = SUB_STATE_IDLE2;
}
else
{
    var _CLM = 37;
    var _ROW = g.rm_row0 + 22;
    var _x = (_CLM << 3) + 4;
    var _y = _ROW << 3;
    GameObject_create(_x, _y, 198, 3);
}
