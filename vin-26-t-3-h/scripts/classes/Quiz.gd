class_name Quiz
extends RefCounted
## Un quiz composé de plusieurs Question.
## Pour calculer le score du joueur après une formation.
## Le score (de 0.0 à 1.0) décide de la progression de la compétence.

var m_title: String
var m_questions: Array[Question]
##Le titre et les questions (5 attendues).
func _init(title: String, questions: Array[Question]) -> void:
	m_title = title
	m_questions = questions

func getTitle() -> String:
	return m_title
##liste des questions.
func getQuestions() -> Array[Question]:
	return m_questions

func getQuestionCount() -> int:
	return m_questions.size()
##Calcule le score à partir des réponses du joueur.
## answzers contient l'indice du choix pour chaque question
## Renvoie un nombre entre 0.0(tout faux)et 1.0(tout juste).
func getScore(answers: Array[int]) -> float:
	if m_questions.is_empty():
		return 0.0
	var correct_count := 0
	for i in range(m_questions.size()):
		# Une question sans réponse est comptée fausse.
		if i < answers.size() and m_questions[i].is_correct(answers[i]):
			correct_count += 1
	return float(correct_count) / float(m_questions.size())
