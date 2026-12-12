@abstract
class_name Action


@abstract
func getTimeUsed() -> float;

@abstract
func getMoneyUsed() -> float;

@abstract
func getMoneyEarned() -> float;

@abstract
func execute(player : Player, community : Community) -> void;
