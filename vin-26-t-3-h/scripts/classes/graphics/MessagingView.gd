extends Control
# Écran de messagerie (utilisé pour "Message" et "Mail").
# Ne fait aucun calcul de jeu : affiche les messages et prévient GameController par des signaux.

# ----- Nœuds de la scène -----
@onready var titleLabel : Label = $RootMargin/MainLayout/Header/TitleLabel
@onready var costLabel : Label = $RootMargin/MainLayout/Header/CostLabel
@onready var closeButton : Button = $RootMargin/MainLayout/Header/CloseButton
@onready var contactList : VBoxContainer = $RootMargin/MainLayout/Body/ContactPanel/ContactScroll/ContactList
@onready var senderLabel : Label = $RootMargin/MainLayout/Body/ChatPanel/ChatLayout/SenderLabel
@onready var incomingBubble : PanelContainer = $RootMargin/MainLayout/Body/ChatPanel/ChatLayout/MessageScroll/MessagesBox/IncomingBubble
@onready var incomingText : Label = $RootMargin/MainLayout/Body/ChatPanel/ChatLayout/MessageScroll/MessagesBox/IncomingBubble/IncomingText
@onready var replyBubble : PanelContainer = $RootMargin/MainLayout/Body/ChatPanel/ChatLayout/MessageScroll/MessagesBox/ReplyBubble
@onready var replyText : Label = $RootMargin/MainLayout/Body/ChatPanel/ChatLayout/MessageScroll/MessagesBox/ReplyBubble/ReplyText
@onready var feedbackBox : PanelContainer = $RootMargin/MainLayout/Body/ChatPanel/ChatLayout/MessageScroll/MessagesBox/FeedbackBox
@onready var feedbackText : Label = $RootMargin/MainLayout/Body/ChatPanel/ChatLayout/MessageScroll/MessagesBox/FeedbackBox/FeedbackText
@onready var statusLabel : Label = $RootMargin/MainLayout/Body/ChatPanel/ChatLayout/StatusLabel
@onready var responsesBox : VBoxContainer = $RootMargin/MainLayout/Body/ChatPanel/ChatLayout/ResponsesBox

# ----- Signaux envoyés vers GameController -----
signal responseChosen(message)
signal closed

# ----- Données de l'écran -----
var m_title : String = "Messagerie"
var m_messages : Array[Message] = []
var m_contactNames : Array[String] = []
var m_player : Player = null
var m_contactButtons : Array[Button] = []


# Appelé par FactoryScene avant d'afficher l'écran
func setup(title : String, messages : Array[Message], contactNames : Array[String], player : Player) -> void:
	m_title = title
	m_messages = messages
	m_contactNames = contactNames
	m_player = player


func _ready() -> void:
	titleLabel.text = m_title
	closeButton.pressed.connect(func() -> void: closed.emit())

	# Afficher le coût en temps d'une réponse (ex: 1.0 h)
	if not m_messages.is_empty() and m_player != null:
		m_messages[0].setTimeMultiplier(m_player.getMessageTimeMultiplier())
		costLabel.text = "Coût : %.1f h / réponse" % m_messages[0].getTimeUsed()
	else:
		costLabel.text = ""

	# Créer la liste des contacts à gauche et ouvrir le premier message
	_buildContactList()
	if not m_messages.is_empty():
		_showConversation(0)
	else:
		incomingBubble.visible = false
		senderLabel.text = "Aucun message aujourd'hui."


# Remplit la colonne de gauche avec un bouton par conversation
func _buildContactList() -> void:
	for i in range(m_messages.size()):
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 44)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.pressed.connect(_showConversation.bind(i))
		contactList.add_child(btn)
		m_contactButtons.append(btn)
		_updateContactButtonText(i)


# Met à jour le texte du contact ("●" = pas encore répondu, "✓" = répondu)
func _updateContactButtonText(index : int) -> void:
	var statut : String = " ✓" if m_messages[index].isAnswered() else " ●"
	m_contactButtons[index].text = m_contactNames[index] + statut


# Affiche la conversation sélectionnée à droite
func _showConversation(index : int) -> void:
	var msg : Message = m_messages[index]
	senderLabel.text = m_contactNames[index]
	incomingBubble.visible = true
	incomingText.text = msg.getText()

	# Supprimer les anciens boutons de réponse
	for child in responsesBox.get_children():
		child.queue_free()

	# Cas 1 : on a déjà répondu à ce message -> afficher notre réponse + le feedback
	if msg.isAnswered():
		var chosen : Response = msg.getResponses()[msg.getChosenResponseIndex()]
		replyBubble.visible = true
		replyText.text = "Toi : " + chosen.getText()
		feedbackBox.visible = chosen.getFeedback() != ""
		feedbackText.text = chosen.getFeedback()
		statusLabel.visible = false
		return

	# Cas 2 : pas encore répondu -> afficher les 3 choix de réponse
	replyBubble.visible = false
	feedbackBox.visible = false
	msg.setTimeMultiplier(m_player.getMessageTimeMultiplier())
	var canAfford : bool = m_player.getTime() >= msg.getTimeUsed()
	statusLabel.visible = not canAfford

	var responses : Array[Response] = msg.getResponses()
	for rIndex in range(responses.size()):
		var btn := Button.new()
		btn.text = responses[rIndex].getText()
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.disabled = not canAfford
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.pressed.connect(_onResponsePressed.bind(index, rIndex))
		responsesBox.add_child(btn)


# Quand le joueur clique sur une des 3 réponses
func _onResponsePressed(msgIndex : int, respIndex : int) -> void:
	var msg : Message = m_messages[msgIndex]
	if msg.isAnswered():
		return

	# Enregistre le choix, prévient GameController, et rafraîchit l'affichage
	msg.chooseResponse(respIndex)
	responseChosen.emit(msg)
	_updateContactButtonText(msgIndex)
	_showConversation(msgIndex)
