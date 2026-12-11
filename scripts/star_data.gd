class_name StarData
extends RefCounted

const STARS := {
	"Dubhe": {"ra": 11.062, "dec": 61.75, "mag": 1.8},
	"Merak": {"ra": 11.031, "dec": 56.38, "mag": 2.4},
	"Phecda": {"ra": 11.897, "dec": 53.69, "mag": 2.4},
	"Megrez": {"ra": 12.257, "dec": 57.03, "mag": 3.3},
	"Alioth": {"ra": 12.900, "dec": 55.96, "mag": 1.8},
	"Mizar": {"ra": 13.399, "dec": 54.93, "mag": 2.2},
	"Alkaid": {"ra": 13.792, "dec": 49.31, "mag": 1.9},

	"Polaris": {"ra": 2.530, "dec": 89.26, "mag": 2.0},
	"Kochab": {"ra": 14.845, "dec": 74.16, "mag": 2.1, "color": Color(1.0, 0.75, 0.5)},

	"Caph": {"ra": 0.153, "dec": 59.15, "mag": 2.3},
	"Schedar": {"ra": 0.675, "dec": 56.54, "mag": 2.2},
	"Navi": {"ra": 0.945, "dec": 60.72, "mag": 2.2},
	"Ruchbah": {"ra": 1.430, "dec": 60.24, "mag": 2.7},
	"Segin": {"ra": 1.907, "dec": 63.67, "mag": 3.4},

	"Betelgeuse": {"ra": 5.919, "dec": 7.41, "mag": 0.5, "color": Color(1.0, 0.62, 0.38)},
	"Bellatrix": {"ra": 5.419, "dec": 6.35, "mag": 1.6},
	"Mintaka": {"ra": 5.533, "dec": -0.30, "mag": 2.2},
	"Alnilam": {"ra": 5.604, "dec": -1.20, "mag": 1.7},
	"Alnitak": {"ra": 5.679, "dec": -1.94, "mag": 1.8},
	"Saiph": {"ra": 5.796, "dec": -9.67, "mag": 2.1},
	"Rigel": {"ra": 5.242, "dec": -8.20, "mag": 0.1, "color": Color(0.75, 0.85, 1.0)},

	"Sirius": {"ra": 6.752, "dec": -16.72, "mag": -1.46, "color": Color(0.85, 0.92, 1.0)},

	"Capella": {"ra": 5.278, "dec": 46.00, "mag": 0.1, "color": Color(1.0, 0.92, 0.7)},
	"Aldebaran": {"ra": 4.599, "dec": 16.51, "mag": 0.9, "color": Color(1.0, 0.7, 0.45)},
	"Procyon": {"ra": 7.655, "dec": 5.22, "mag": 0.4},
	"Vega": {"ra": 18.616, "dec": 38.78, "mag": 0.0, "color": Color(0.8, 0.88, 1.0)},
	"Deneb": {"ra": 20.690, "dec": 45.28, "mag": 1.3},
}

const CONSTELLATIONS := {
	"plough": [
		["Alkaid", "Mizar"], ["Mizar", "Alioth"], ["Alioth", "Megrez"],
		["Megrez", "Phecda"], ["Phecda", "Merak"], ["Merak", "Dubhe"], ["Dubhe", "Megrez"],
	],
	"cassiopeia": [
		["Caph", "Schedar"], ["Schedar", "Navi"], ["Navi", "Ruchbah"], ["Ruchbah", "Segin"],
	],
	"orion": [
		["Betelgeuse", "Bellatrix"], ["Betelgeuse", "Alnitak"], ["Bellatrix", "Mintaka"],
		["Mintaka", "Alnilam"], ["Alnilam", "Alnitak"], ["Alnitak", "Saiph"], ["Mintaka", "Rigel"],
	],
}

const DEFAULT_COLOR := Color(1.0, 0.96, 0.88)


static func get_color(star_name: String) -> Color:
	var data: Dictionary = STARS[star_name]
	if data.has("color"):
		return data["color"]
	return DEFAULT_COLOR
