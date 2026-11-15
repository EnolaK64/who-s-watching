class_name Question
extends RefCounted
## Une question de quiz avec ses choix de réponse.

var _text: String
var _choices: Array[String]
var _correct: int

## Crée la question. choices vient du JSON, on le recopie dans un tableau de texte.
func _init(text: String, choices: Array, correct: int) -> void:
	_text = text
	_choices = []
	for choice in choices:
		_choices.append(str(choice))
	_correct = correct
	if _correct < 0 or _correct >= _choices.size():
		push_warning("Question : l'indice de la bonne réponse est invalide : \"%s\"" % _text)

## Le texte de la question.
func get_text() -> String:
	return _text

## La liste des choix possible
func get_choices() -> Array[String]:
	return _choices
## Renvoie TRUE si index est la bonne réponse.
func is_correct(index: int) -> bool:
	return index == _correct
