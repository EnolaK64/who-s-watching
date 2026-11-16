class_name Quiz
extends RefCounted
## Un quiz composé de plusieurs Question.
## Pour calculer le score du joueur après une formation.
## Le score (de 0.0 à 1.0) décide de la progression de la compétence.

var _title: String
var _questions: Array[Question]

##Le titre et les questions (5 attendues).
func _init(title: String, questions: Array[Question]) -> void:
	_title = title
	_questions = questions

func get_title() -> String:
	return _title
##liste des questions.
func get_questions() -> Array[Question]:
	return _questions

func get_question_count() -> int:
	return _questions.size()
##Calcule le score à partir des réponses du joueur.
## answzers contient l'indice du choix pour chaque question
## Renvoie un nombre entre 0.0(tout faux)et 1.0(tout juste).
func get_score(answers: Array[int]) -> float:
	if _questions.is_empty():
		return 0.0
	var correct_count := 0
	for i in range(_questions.size()):
		# Une question sans réponse est comptée fausse.
		if i < answers.size() and _questions[i].is_correct(answers[i]):
			correct_count += 1
	return float(correct_count) / float(_questions.size())
