class_name UpgradeCatalog
extends RefCounted

## id, name, desc, cost, max_level (-1 = infinite), roman, km_click, money_click, km_sec, auto_clicks_sec
const DEFINITIONS: Array[Dictionary] = [
	{
		"id": "tires",
		"name": "Tires",
		"desc": "+0.5 km per click",
		"cost": 10.0,
		"max_level": -1,
		"roman": true,
		"km_click": 0.5,
	},
	{
		"id": "cheaper_gas",
		"name": "Cheaper Gas",
		"desc": "+1 money per click",
		"cost": 15.0,
		"max_level": 1,
		"roman": false,
		"money_click": 1.0,
	},
	{
		"id": "road_map",
		"name": "Road Map",
		"desc": "+0.25 km per click",
		"cost": 12.0,
		"max_level": 1,
		"roman": false,
		"km_click": 0.25,
	},
	{
		"id": "lucky_charm",
		"name": "Lucky Charm",
		"desc": "+2 money per click",
		"cost": 20.0,
		"max_level": 1,
		"roman": false,
		"money_click": 2.0,
	},
	{
		"id": "self_driving",
		"name": "Self-driving",
		"desc": "+0.5 km/s passive travel",
		"cost": 25.0,
		"max_level": 1,
		"roman": false,
		"km_sec": 0.5,
	},
	{
		"id": "coin_purse",
		"name": "Coin Purse",
		"desc": "+3 money per click",
		"cost": 30.0,
		"max_level": 1,
		"roman": false,
		"money_click": 3.0,
	},
	{
		"id": "tailwind",
		"name": "Tailwind",
		"desc": "+0.25 km/s passive travel",
		"cost": 35.0,
		"max_level": 1,
		"roman": false,
		"km_sec": 0.25,
	},
	{
		"id": "gps",
		"name": "GPS",
		"desc": "1 auto-click per second",
		"cost": 40.0,
		"max_level": 1,
		"roman": false,
		"auto_clicks_sec": 1.0,
	},
	{
		"id": "highway_pass",
		"name": "Highway Pass",
		"desc": "+0.5 km and +1 money per click",
		"cost": 45.0,
		"max_level": 1,
		"roman": false,
		"km_click": 0.5,
		"money_click": 1.0,
	},
	{
		"id": "turbo_engine",
		"name": "Turbo Engine",
		"desc": "+1 km per click",
		"cost": 55.0,
		"max_level": 1,
		"roman": false,
		"km_click": 1.0,
	},
	{
		"id": "cruise_assist",
		"name": "Cruise Assist",
		"desc": "+0.5 auto-clicks per second",
		"cost": 65.0,
		"max_level": 1,
		"roman": false,
		"auto_clicks_sec": 0.5,
	},
	{
		"id": "auto_pilot",
		"name": "Auto-Pilot",
		"desc": "+1 km/s passive travel",
		"cost": 90.0,
		"max_level": 1,
		"roman": false,
		"km_sec": 1.0,
	},
]


static func get_def(upgrade_id: String) -> Dictionary:
	for def in DEFINITIONS:
		if def["id"] == upgrade_id:
			return def
	return {}


static func can_buy_more(def: Dictionary, level: int) -> bool:
	var max_level: int = int(def["max_level"])
	return max_level < 0 or level < max_level


static func owned_label(def: Dictionary, level: int) -> String:
	if bool(def.get("roman", false)) and level > 0:
		return "%s %s" % [def["name"], to_roman(level)]
	return def["name"]


static func to_roman(value: int) -> String:
	if value <= 0:
		return ""
	var numerals := [
		[1000, "M"], [900, "CM"], [500, "D"], [400, "CD"],
		[100, "C"], [90, "XC"], [50, "L"], [40, "XL"],
		[10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"],
	]
	var n := value
	var result := ""
	for entry in numerals:
		var amount: int = entry[0]
		var symbol: String = entry[1]
		while n >= amount:
			result += symbol
			n -= amount
	return result
