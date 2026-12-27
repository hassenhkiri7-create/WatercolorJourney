extends Node

signal secret_revealed(secret_id: String, position: Vector2)

var revealed_count: int = 0

func check_reveal(point: Vector2) -> void:
    var id := "valley_cave"
    var found: Array = SaveManager.data.get("secrets", [])
    if found.has(id):
        return
    SaveManager.data["secrets"].append(id)
    SaveManager.save_game()
    revealed_count += 1
    secret_revealed.emit(id, point)
    AchievementManager.unlock("explorer")
