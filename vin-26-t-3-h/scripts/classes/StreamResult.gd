class_name StreamResult

var m_donations: float = 0
var m_movedViewers: int = 0
var m_followersChange: int = 0

func _init(donations : float, movedViewers : int, followersChange : int = 0) -> void:
	m_donations = donations
	m_movedViewers = movedViewers
	m_followersChange = followersChange


func getDonations() -> float:
	return m_donations

func getMovedViewers() -> int:
	return m_movedViewers

func getFollowersChange() -> int:
	return m_followersChange
