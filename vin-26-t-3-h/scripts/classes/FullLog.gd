class_name FullLog
extends RefCounted
## Le journal complet de la partie : un LogData par jour.
## Pour afficher le bilan sur l'écran de fin.

var m_logDatas: Array[LogData] = []

##Une journée terminée.
func addDay(data: LogData) -> void:
	m_logDatas.append(data)

func getDays() -> Array[LogData]:
	return m_logDatas
##Nb de jours.
func getDayCount() -> int:
	return m_logDatas.size()
##Le total sensibilisés
func getTotalSensitized() -> int:
	var total := 0
	for data in m_logDatas:
		total += data.getSensitized()
	return total

## Radicalisés
func getTotalRadicalized() -> int:
	var total := 0
	for data in m_logDatas:
		total += data.getRadicalized()
	return total
