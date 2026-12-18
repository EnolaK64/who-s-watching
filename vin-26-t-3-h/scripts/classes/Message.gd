class_name Message
extends Action

const BASE_TIME : float = 1.0

var m_sender: Enums.SenderType
var m_text: String
var m_responses: Array[Response]
var m_chosenResponse: int = -1
var m_party: Party = null
var m_timeMultiplier: float = 1.0


func _init(sender: String, text: String, responses: Array[Response], party: Party = null) -> void:
	m_sender = Enums.SenderType.get(sender)
	m_text = text
	m_responses = responses
	m_party = party


func chooseResponse(index: int) -> Response:
	if index >= 0 and index < m_responses.size():
		m_chosenResponse = index
		return m_responses[index]
	return null


func setTimeMultiplier(multiplier: float) -> void:
	m_timeMultiplier = multiplier


func getText() -> String:
	return m_text


func getSender() -> Enums.SenderType:
	return m_sender


func getResponses() -> Array[Response]:
	return m_responses


func getChosenResponseIndex() -> int:
	return m_chosenResponse


func isAnswered() -> bool:
	return m_chosenResponse >= 0


func getTimeUsed() -> float:
	return snappedf(BASE_TIME * m_timeMultiplier, 0.05)


func getMoneyUsed() -> float:
	return 0.0


func getMoneyEarned() -> float:
	if m_chosenResponse < 0 or m_chosenResponse >= m_responses.size():
		return 0.0
	return m_responses[m_chosenResponse].getMoneyEarned()


func execute(player: Player, community: Community) -> void:
	if m_chosenResponse < 0 or m_chosenResponse >= m_responses.size():
		return

	var chosen: Response = m_responses[m_chosenResponse]

	# impact = % des abonnés (1 = 1 %), boosté par les compétences de messages
	var orientation: Enums.Orientation = Enums.Orientation.RADICALIZE if chosen.getImpact() > 0 else Enums.Orientation.SENSITIZE
	var moved: float = community.getFollowers() * chosen.getImpact() / 100.0 * player.getMessageMultiplier(orientation)
	community.moveViewers(roundi(moved))

	if chosen.getMoneyEarned() > 0.0:
		player.earnMoney(chosen.getMoneyEarned())

	if m_sender == Enums.SenderType.PARTY and m_party != null:
		m_party.changeTrust(chosen.getTrustLevelChange())
