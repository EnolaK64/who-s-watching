class_name Message
extends Action

var m_sender: Enums.SenderType
var m_text: String
var m_responses: Array[Response]
var m_chosenResponse: int = -1
var m_party: Partyss = null


func _init(sender: String, text: String, responses: Array[Response], party: Partyss = null) -> void:
	m_sender = Enums.SenderType.get(sender)
	m_text = text
	m_responses = responses
	m_party = party


func chooseResponse(index: int) -> Response:
	if index >= 0 and index < m_responses.size():
		m_chosenResponse = index
		return m_responses[index]
	return null


func getText() -> String:
	return m_text


func getSender() -> Enums.SenderType:
	return m_sender


func getResponses() -> Array[Response]:
	return m_responses


func getTimeUsed() -> int:
	#  message ne consomme pas  de temps (a voir sah je sais plus trop)
	return 0


func getMoneyUsed() -> float:
	return 0.0


func getMoneyEarned() -> float:
	return 0.0


func execute(player: Player, community: Community) -> void:
	if m_chosenResponse < 0 or m_chosenResponse >= m_responses.size():
		return
	
	var chosen: Response = m_responses[m_chosenResponse]
	
	# 1. Impact sur la communauté selon l'orientation de la réponse
	match chosen.m_orientation:
		Enums.Orientation.SENSITIZE:
			community.moveViewers(chosen.m_impact)
		Enums.Orientation.RADICALIZE:
			community.moveViewers(-chosen.m_impact)
		Enums.Orientation.NEUTRAL:
			pass
	
	# 2. Impact sur le niveau de confiance du parti expéditeur (si c'est un message d'un parti)
	if m_sender == Enums.SenderType.PARTY and m_party != null:
		m_party.changeTrust(chosen.m_trustLevelChange)
