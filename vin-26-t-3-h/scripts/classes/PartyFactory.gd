class_name PartyFactory

static func createParty(orientation : Enums.Orientation) -> Party:
	match orientation:
		Enums.Orientation.RADICALIZE:
			return ExtremistGroup.new()  
		Enums.Orientation.SENSITIZE:
			return PreventionGroup.new()
		_:
			return null  
