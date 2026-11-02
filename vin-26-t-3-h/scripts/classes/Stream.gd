class_name Stream

const DONATION_FACTOR : float = 0.1

var m_subject : String
var m_description : String
var m_orientation : Enums.Orientation
var m_baseImpact : int
var m_duration : int
var m_donationRate : float
var m_result : StreamResult = null


func _init(subject : String, description : String, orientation : String, baseImpact : int, duration : int, donationRate : float) -> void:
	m_subject = subject
	m_description = description
	m_baseImpact = baseImpact
	m_duration = duration
	m_donationRate = donationRate


	match orientation:
		"RADICALIZE":
			m_orientation = Enums.Orientation.RADICALIZE
		"SENSITIZE":
			m_orientation = Enums.Orientation.SENSITIZE
		_:
			m_orientation = Enums.Orientation.NEUTRAL




func getTimeUsed() -> int:
	return m_duration


func getMoneyUsed() -> float:
	return 0.0  


func getMoneyEarned() -> float:
	if m_result == null:
		return 0.0
	return m_result.getDonations()


func execute(player, community) -> void:
	var multiplier : float = player.getMultiplier(Enums.SkillEffect.STREAM_IMPACT)
	var movedViewers : int = roundi(m_baseImpact * multiplier)
	community.moveViewers(movedViewers)
	var donationMultiplier : float = player.getMultiplier(Enums.SkillEffect.DONATIONS)
	var donations : float = community.getFollowers() * m_donationRate * DONATION_FACTOR * donationMultiplier
	donations = snappedf(donations, 0.01) 
	player.earnMoney(donations)

	m_result = StreamResult.new(donations, movedViewers)


func getResult() -> StreamResult:
	return m_result


func getSubject() -> String:
	return m_subject


func getDescription() -> String:
	return m_description


func getOrientation() -> Enums.Orientation:
	return m_orientation
