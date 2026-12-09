class_name Question
extends RefCounted
## Une question de quiz avec ses choix de réponse.

var m_text: String
var m_choices: Array[String]
var m_correct: int

## Crée la question. choices vient du JSON, on le recopie dans un tableau de texte.
func _init(text: String, choices: Array, correct: int) -> void:
	m_text = text
	m_choices = []
	for choice in choices:
		m_choices.append(str(choice))
	m_correct = correct
	if m_correct < 0 or m_correct >= m_choices.size():
		push_warning("Question : l'indice de la bonne réponse est invalide : \"%s\"" % m_text)

## Le texte de la question.
func getText() -> String:
	return m_text

## La liste des choix possible
func getChoices() -> Array[String]:
	return m_choices
## Renvoie TRUE si index est la bonne réponse.
func isCorrect(index: int) -> bool:
	return index == m_correct
