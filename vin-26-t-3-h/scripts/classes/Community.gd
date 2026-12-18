class_name Community

var m_sensitizedCount: int
var m_radicalizedCount: int
var m_viewerCount: int
# portée : multiplie les abonnés gagnés en stream, ne baisse jamais
var m_reach: float = 1.0

signal statsChanged()


func _init(viewerCount: int = 0, sensitizedCount: int = 0, radicalizedCount: int = 0) -> void:
	m_viewerCount = viewerCount
	m_sensitizedCount = sensitizedCount
	m_radicalizedCount = radicalizedCount


func gainedFollowers(followersCount: int) -> void:
	if followersCount >= 0:
		# les nouveaux arrivent dans les mêmes proportions que la commu
		if m_viewerCount > 0:
			m_radicalizedCount += roundi(followersCount * float(m_radicalizedCount) / m_viewerCount)
			m_sensitizedCount += roundi(followersCount * float(m_sensitizedCount) / m_viewerCount)
		m_viewerCount += followersCount
		statsChanged.emit()
		return

	var toRemove: int = min(-followersCount, m_viewerCount)
	var direction: Enums.Orientation = getDirection()

	if direction == Enums.Orientation.RADICALIZE:
		toRemove = _removeRadicalized(toRemove)
		toRemove = _removeNeutral(toRemove)
		toRemove = _removeSensitized(toRemove)
	elif direction == Enums.Orientation.SENSITIZE:
		toRemove = _removeSensitized(toRemove)
		toRemove = _removeNeutral(toRemove)
		toRemove = _removeRadicalized(toRemove)
	else:
		toRemove = _removeNeutral(toRemove)
		toRemove = _removeRadicalized(toRemove)
		toRemove = _removeSensitized(toRemove)
	statsChanged.emit()


func moveViewers(amount: int) -> void:
	var neutralCount: int = getNeutralCount()
	if amount > 0:
		var fromNeutral: int = min(amount, neutralCount)
		var fromSensitized: int = min(amount - fromNeutral, m_sensitizedCount)
		m_radicalizedCount += fromNeutral + fromSensitized
		m_sensitizedCount -= fromSensitized
	elif amount < 0:
		var absAmount: int = abs(amount)
		var fromNeutral: int = min(absAmount, neutralCount)
		var fromRadicalized: int = min(absAmount - fromNeutral, m_radicalizedCount)
		m_sensitizedCount += fromNeutral + fromRadicalized
		m_radicalizedCount -= fromRadicalized
	statsChanged.emit()


# fait passer des radicalisés chez les sensibilisés (sans toucher aux neutres)
func deradicalize(amount: int) -> void:
	var moved: int = min(amount, m_radicalizedCount)
	m_radicalizedCount -= moved
	m_sensitizedCount += moved
	statsChanged.emit()


func getDirection() -> Enums.Orientation:
	if m_radicalizedCount > m_sensitizedCount:
		return Enums.Orientation.RADICALIZE
	if m_sensitizedCount > m_radicalizedCount:
		return Enums.Orientation.SENSITIZE
	return Enums.Orientation.NEUTRAL


func getRadicalizationRate() -> float:
	if m_viewerCount <= 0:
		return 0.0
	return float(m_radicalizedCount) / float(m_viewerCount)


func getReach() -> float:
	return m_reach


func addReach(amount: float) -> void:
	m_reach += amount
	statsChanged.emit()


func getFollowers() -> int:
	return m_viewerCount


func getNeutralCount() -> int:
	return max(0, m_viewerCount - m_sensitizedCount - m_radicalizedCount)


func getRadicalizedCount() -> int:
	return m_radicalizedCount


func getSensitizedCount() -> int:
	return m_sensitizedCount


func _removeRadicalized(amount: int) -> int:
	var removed: int = min(amount, m_radicalizedCount)
	m_radicalizedCount -= removed
	m_viewerCount -= removed
	return amount - removed


func _removeSensitized(amount: int) -> int:
	var removed: int = min(amount, m_sensitizedCount)
	m_sensitizedCount -= removed
	m_viewerCount -= removed
	return amount - removed


func _removeNeutral(amount: int) -> int:
	var removed: int = min(amount, getNeutralCount())
	m_viewerCount -= removed
	return amount - removed
