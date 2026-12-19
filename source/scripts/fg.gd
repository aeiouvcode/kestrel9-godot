class_name K9FG
extends Node2D
var game = null
func _draw() -> void :
	if game: game.draw_fg(self)
