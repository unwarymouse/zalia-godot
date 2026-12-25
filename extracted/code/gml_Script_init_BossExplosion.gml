GO_depth_init(-27);
ds_list_set(dl_sprites, 1, g.BossExplosion_SPR2);
ds_list_set(dl_sprites, 0, g.BossExplosion_SPR1);
GO_sprite_init(ds_list_find_value(dl_sprites, 0));
GO_init_palidx(global.PI_MOB_ORG);
timer = g.BossExplosion_Inst_DURATION;
