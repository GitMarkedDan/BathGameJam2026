class_name Interactable extends Area3D

# I LOVE SIGNALS!!!
# The player class handles emitting these signals

signal hover()
signal unhover()
signal interact()

func disable():
	monitorable = false

func enable():
	monitorable = true
