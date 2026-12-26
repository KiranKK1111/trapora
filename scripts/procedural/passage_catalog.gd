class_name PassageCatalog
extends RefCounted
## Every passage the generator can use. A new passage is one new file and one line here.


static func create_all() -> Array[Passage]:
	return [
		RestPassage.new(),
		HillsPassage.new(),
		GapsPassage.new(),
		ThornBedsPassage.new(),
		IslandsPassage.new(),
		FerryPassage.new(),
		LiftPassage.new(),
		CrumblingBridgePassage.new(),
		MushroomCliffPassage.new(),
		MushroomRunPassage.new(),
		BeetlesPassage.new(),
		AmbushPassage.new(),
		PodAlleyPassage.new(),
		TowerPassage.new(),
		LowCavePassage.new(),
		HighRoadPassage.new(),
		PodIslandsPassage.new(),
		GuardedFerryPassage.new(),
		TrustIssuesPassage.new(),
		SlipperyIslandsPassage.new(),
		ShyThornsPassage.new(),
		ChasingThornsPassage.new(),
		SuddenWallPassage.new(),
		CrusherHallPassage.new(),
		InvisibleCeilingPassage.new(),
		GiftRowPassage.new(),
		PicnicPassage.new(),
		MimicMealPassage.new(),
		FakeExitPassage.new(),
		SpringFloorPassage.new(),
		VanishingBridgePassage.new(),
		HoppersPassage.new(),
		MothsPassage.new(),
		SpittersPassage.new(),
	]
