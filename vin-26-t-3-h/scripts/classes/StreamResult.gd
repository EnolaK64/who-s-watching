class_name StreamResult

var m_donations: float = 0
var m_movedViewers: int = 0

func _init(donations : float, movedViewers : int) -> void:
	m_donations = donations
	m_movedViewers = movedViewers
	

func getDonations() -> float:
	return m_donations
	
func getMovedViewers() -> int:
	return m_movedViewers
