class_name FullLog
extends RefCounted
## Le journal complet de la partie : un LogData par jour.
## Pour afficher le bilan sur l'écran de fin.

var _log_datas: Array[LogData] = []

##Une journée terminée.
func add_day(data: LogData) -> void:
	_log_datas.append(data)

func get_days() -> Array[LogData]:
	return _log_datas
##Nb de jours.
func get_day_count() -> int:
	return _log_datas.size()
##Le total sensibilisés
func get_total_sensitized() -> int:
	var total := 0
	for data in _log_datas:
		total += data.get_sensitized()
	return total

## Radicalisés
func get_total_radicalized() -> int:
	var total := 0
	for data in _log_datas:
		total += data.get_radicalized()
	return total
