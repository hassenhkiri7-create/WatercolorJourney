extends Node

signal achievement_unlocked(id: String, title: String)

const LIST := {
    "first_steps": {"title": "الخطوات الأولى", "desc": "تحرّك للمرة الأولى"},
    "first_hint": {"title": "أحتاج مساعدة", "desc": "استخدم أول تلميح"},
    "sheep_friend": {"title": "صديق الخراف", "desc": "أبعد الخراف عن الطريق"},
    "cat_lover": {"title": "محب القطط", "desc": "تفاعل مع القط"},
    "explorer": {"title": "مستكشف", "desc": "اكتشف مكاناً مخفياً"},
    "night_owl": {"title": "بومة الليل", "desc": "شاهد الوادي في الليل"},
    "chapter_2": {"title": "داخل المنزل", "desc": "ادخل الفصل الثاني"},
    "chapter_3": {"title": "قمة الجبل", "desc": "وصل إلى قمة الجبل"},
    "ending_seen": {"title": "النهاية", "desc": "شاهد نهاية الرحلة"}
}

func unlock(id: String) -> void:
    if not LIST.has(id):
        return
    var achievements: Array = SaveManager.data.get("achievements", [])
    if achievements.has(id):
        return
    achievements.append(id)
    SaveManager.data["achievements"] = achievements
    SaveManager.save_game()
    achievement_unlocked.emit(id, str(LIST[id]["title"]))

func is_unlocked(id: String) -> bool:
    return SaveManager.data.get("achievements", []).has(id)
