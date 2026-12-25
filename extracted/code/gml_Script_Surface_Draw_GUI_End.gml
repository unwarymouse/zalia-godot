if (global.QuestTimer_can_draw)
{
    global.QuestTimer_can_draw = 0;
    draw_text_(global.QuestTimer_xl, global.QuestTimer_yt, global.QuestTimer_text);
}
update_app_pause();
