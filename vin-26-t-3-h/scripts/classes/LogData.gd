class_name LogData
extends RefCounted
## Le bilan d'une journée de jeu.

var _day: int
var _money_earned: float
var _sensitized_count: int
var _radicalized_count: int
var _lost_count: int

##Un jour.  money_earned est facultatif(0 par défaut).
func _init(day: int, sensitized: int, radicalized: int, lost: int, money_earned: float = 0.0) -> void:
	_day = day
	_sensitized_count = sensitized
	_radicalized_count = radicalized
	_lost_count = lost
	_money_earned = money_earned



## Numéro du jour.
func get_day() -> int:
	return _day
	
##L'argent gagné.
func get_money_earned() -> float:
	return _money_earned

## Le nombre de spectateurs sensibilisés.
func get_sensitized() -> int:
	return _sensitized_count
##Radicalisés
func get_radicalized() -> int:
	return _radicalized_count
##Le nombre de spectaters perdus ce jour-là.
func get_lost() -> int:
	return _lost_count
##Le nombre total de spectateurs influencés(sensibilisés+radicalisés)
func get_total_manip() -> int:
	return _sensitized_count + _radicalized_count

##Renvoie la part de radicalisés parmi les spectateurs influencés,entre 0.0(que des sensibilisés)et 1.0(que des radicalisés).
## Renvoie 0.0 si personne n'a été influencé.
func get_radicalization_rate() -> float:
	var total := get_total_manip()
	
	if total == 0:
		return 0.0
	return float(_radicalized_count) / float(total)
