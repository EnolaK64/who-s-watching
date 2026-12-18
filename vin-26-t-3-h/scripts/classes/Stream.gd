class_name Stream
extends Action

const DONATION_FACTOR : float = 0.25
# portée gagnée par stream "abonnés", gardée toute la partie
const REACH_PER_FOLLOWERS_STREAM : float = 0.02
# la plateforme cache les chaînes radicales : -50 % de croissance si 100 % radicalisés
const RADICAL_VISIBILITY_PENALTY : float = 0.5

var m_subject : String
var m_description : String
var m_orientation : Enums.Orientation
var m_baseImpact : int
var m_duration : int
var m_donationRate : float
# % d'abonnés gagnés en plus (sujets "abonnés"), 0 = calcul normal
var m_followersGain : float
# Catégorie du sujet : IMPACT, FOLLOWERS ou MONEY (colonne dans la grille de choix)
var m_type : String
var m_result : StreamResult = null
var m_timeMultiplier : float = 1.0


func _init(subject : String, description : String, orientation : String, baseImpact : int, duration : int, donationRate : float, followersGain : float = 0.0, type : String = "") -> void:
	m_subject = subject
	m_description = description
	m_baseImpact = baseImpact
	m_duration = duration
	m_donationRate = donationRate
	m_followersGain = followersGain
	m_type = type
	m_orientation = Enums.Orientation.get(orientation, Enums.Orientation.NEUTRAL)


# durée réduite par les compétences, arrondie au quart d'heure
func getTimeUsed() -> float:
	return snappedf(m_duration * m_timeMultiplier, 0.25)


func setTimeMultiplier(multiplier : float) -> void:
	m_timeMultiplier = multiplier


func getMoneyUsed() -> float:
	return 0.0


func getMoneyEarned() -> float:
	if m_result == null:
		return 0.0
	return m_result.getDonations()


func execute(player : Player, community : Community) -> void:
	computeResult(player, community)
	applyResult(player, community)


# calcule ce que le stream rapporte sans encore le donner au joueur
func computeResult(player : Player, community : Community) -> void:
	m_result = preview(player, community)


# donne au joueur ce qui a été calculé, appelée à la fin du stream
func applyResult(player : Player, community : Community) -> void:
	community.moveViewers(m_result.getMovedViewers())
	community.gainedFollowers(m_result.getFollowersChange())
	if m_type == "FOLLOWERS":
		community.addReach(REACH_PER_FOLLOWERS_STREAM)
	player.earnMoney(m_result.getDonations())


# Ce que le stream devrait rapporter, sans rien changer (pour l'afficher sur la carte)
func preview(player : Player, community : Community) -> StreamResult:
	var movedViewers : int = _computeMovedViewers(player, community.getFollowers())
	var growth : float = community.getReach() * player.getEffectMultiplier(Enums.SkillEffect.STREAM_AUDIENCE)
	growth *= 1.0 - community.getRadicalizationRate() * RADICAL_VISIBILITY_PENALTY
	var followersChange : int = _computeFollowersChange(community.getDirection(), community.getFollowers(), growth)
	var donations : float = _computeDonations(player, community.getFollowers() + followersChange)
	return StreamResult.new(donations, movedViewers, followersChange)


# baseImpact = % des abonnés déplacés
func _computeMovedViewers(player : Player, followers : int) -> int:
	var impact : float = followers * m_baseImpact / 100.0 * player.getImpactMultiplier(m_orientation)
	# automodération : le chat bloque une partie des streams radicaux
	if m_orientation == Enums.Orientation.RADICALIZE:
		impact *= maxf(0.0, 1.0 - player.getEffectBonus(Enums.SkillEffect.BLOCK_RADICAL_CHAT))
	return roundi(impact)


# growth = portée x bonus audience, multiplie les gains seulement
func _computeFollowersChange(direction : Enums.Orientation, followers : int, growth : float = 1.0) -> int:
	if m_followersGain > 0.0:
		return roundi(followers * m_followersGain / 100.0 * growth)
	if m_orientation == Enums.Orientation.NEUTRAL:
		return 0
	var change : int = roundi(followers * abs(m_baseImpact) / 100.0)
	if direction == Enums.Orientation.NEUTRAL or direction == m_orientation:
		return roundi(change * growth)
	return -change


func _computeDonations(player : Player, followers : int) -> float:
	var donationMultiplier : float = player.getEffectMultiplier(Enums.SkillEffect.DONATIONS)
	return snappedf(maxf(0, followers) * m_donationRate * DONATION_FACTOR * donationMultiplier, 0.01)


func getResult() -> StreamResult:
	return m_result


func getSubject() -> String:
	return m_subject


func getDescription() -> String:
	return m_description


func getOrientation() -> Enums.Orientation:
	return m_orientation


func getType() -> String:
	return m_type


func getDuration() -> int:
	return m_duration
