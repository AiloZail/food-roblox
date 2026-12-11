--!strict
-- How customers look and move in the world (section 3). Gameplay numbers stay in GameConfig.

return {
	-- models in ReplicatedStorage.Shared.Models (<Kind>Data / <Kind>Clips); people and seaside animals drawn evenly
	-- shortcut: even draw, people-to-animals ratio is still undecided in GDD (❓); weight this list once it is
	Kinds = {
		"CustTourist",
		"CustFisher",
		"CustStudent",
		"CustGranny",
		"CustOtter",
		"CustMonkey",
		"CustGull",
		"CustTurtle",
	},
	WalkSpeed = 9, -- studs/s
	TurnSpeed = 10, -- yaw lerp rate while walking
	QueueSpacing = 3, -- studs between guests in the door queue
	-- seats around a table: one per side, facing the table centre
	SeatRadius = 5, -- studs from table centre (4.4 put the feet inside the 6-stud table)
	SeatHeight = 1.2, -- stool top above the floor (hips at 1.65 when standing)
	StoolSize = Vector3.new(1.6, 1.2, 1.6),
	LegSitAngle = 75, -- degrees the legs swing forward when seated
	StepsOut = 6, -- studs from the top of the shop's front steps to their foot (guests walk in and out this way)
	PromptHeight = 3, -- "รับลูกค้า" prompt above the first guest's feet
	FollowGap = 4, -- studs behind the player to the first row of a led group
	FollowStep = 1.5, -- studs the player must move before followers get a new spot
	LabelHeight = 7.2, -- order/patience card above the feet
	BoardCardStuds = 3, -- forecast board: largest card height in studs; cards share the board width in one row
	BoardCardGap = 0.9, -- of each card's slot
	LeaveSeconds = 14, -- server keeps a leaving guest this long so they can walk out
	-- patience fraction -> mood clip
	MoodHappy = 0.5, -- above: Happy
	MoodBored = 0.2, -- above: Bored, else Angry
}
