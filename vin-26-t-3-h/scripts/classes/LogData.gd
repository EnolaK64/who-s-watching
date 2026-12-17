class_name LogData
extends RefCounted
## Le bilan d'une journée de jeu.

var m_day: int
var m_moneyEarned: float
var m_sensitizedCount: int
var m_radicalizedCount: int
var m_lostCount: int
var m_gainedCount: int

## Un jour. money_earned et gained sont facultatifs (0 par défaut).
func _init(day: int, sensitized: int, radicalized: int, lost: int, money_earned: float = 0.0, gained: int = 0) -> void:
	m_day = day
	m_sensitizedCount = sensitized
	m_radicalizedCount = radicalized
	m_lostCount = lost
	m_moneyEarned = money_earned
	m_gainedCount = gained


## Numéro du jour.
func getDay() -> int:
	return m_day

## L'argent gagné.
func getMoneEarned() -> float:
	return m_moneyEarned

## Le nombre de spectateurs sensibilisés.
func getSensitized() -> int:
	return m_sensitizedCount

## Radicalisés
func getRadicalized() -> int:
	return m_radicalizedCount

## Le nombre de spectateurs perdus ce jour-là.
func getLost() -> int:
	return m_lostCount

## Le nombre d'abonnés gagnés ce jour-là.
func getGained() -> int:
	return m_gainedCount

## Le nombre total de spectateurs influencés (sensibilisés + radicalisés)
func getTotalManip() -> int:
	return m_sensitizedCount + m_radicalizedCount

## Part de radicalisés parmi les spectateurs influencés, entre 0.0 et 1.0.
## Renvoie 0.0 si personne n'a été influencé.
func getRadicalizationRate() -> float:
	var total := getTotalManip()
	if total == 0:
		return 0.0
	return float(m_radicalizedCount) / float(total)
