class_name Community

var m_sensitizedCount: int
var m_radicalizedCount: int
var m_viewerCount: int


func _init(viewerCount: int = 0, sensitizedCount: int = 0, radicalizedCount: int = 0) -> void:
	m_viewerCount = viewerCount
	m_sensitizedCount = sensitizedCount
	m_radicalizedCount = radicalizedCount


func gainedFollowers(followersCount: int) -> void:
	m_viewerCount = max(0, m_viewerCount + followersCount)


func getFollowers() -> int:
	return m_viewerCount


func moveViewers(amount: int) -> void:
	if amount > 0:
		# Sensibilisation : on convertit des spectateurs neutres, puis des radicalisés si besoin
		var neutralCount: int = max(0, m_viewerCount - m_sensitizedCount - m_radicalizedCount)
		var fromNeutral: int = min(amount, neutralCount)
		var remaining: int = amount - fromNeutral
		var fromRadicalized: int = min(remaining, m_radicalizedCount)
		
		m_sensitizedCount += fromNeutral + fromRadicalized
		m_radicalizedCount -= fromRadicalized
	elif amount < 0:
		# Radicalisation : on convertit des spectateurs neutres, puis des sensibilisés si besoin
		var absAmount: int = abs(amount)
		var neutralCount: int = max(0, m_viewerCount - m_sensitizedCount - m_radicalizedCount)
		var fromNeutral: int = min(absAmount, neutralCount)
		var remaining: int = absAmount - fromNeutral
		var fromSensitized: int = min(remaining, m_sensitizedCount)
		
		m_radicalizedCount += fromNeutral + fromSensitized
		m_sensitizedCount -= fromSensitized


func getRadicalizedCount() -> int:
	return m_radicalizedCount


func getSensitizedCount() -> int:
	return m_sensitizedCount
