class_name Run
extends RefCounted
## State that lasts from pressing Play until returning to the menu.
##
## Created by Game when play starts and is passed into each round's session.[br]
## Holds what survives the reset between rounds.

# TODO: move to a config resource for different game modes
const FIRST_ROUND_PAGES: int = 4
const PAGES_ADDED_PER_ROUND: int = 1

## Character chosen for this run. Duplicated at the start of the run so it can be edited.
var character_profile: CharacterProfile
## Enemies chosen for this run. EnemyProfiles are duplicated so levels can change mid-run.
var roster: Array[EnemyProfile] = []

## The round being played. Starts at 1.
var round_number: int = 1
## Pages collected in every round cleared so far.
var total_pages: int = 0


func pages_required() -> int:
	return FIRST_ROUND_PAGES + PAGES_ADDED_PER_ROUND * (round_number - 1)


## Called once when the session reports the round cleared.
func complete_round(pages_collected: int) -> void:
	total_pages += pages_collected
	round_number += 1
