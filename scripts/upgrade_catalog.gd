class_name UpgradeCatalog
extends RefCounted

## id, name, desc, cost, max_level (-1 = infinite), roman, cost_scales, cost_scale,
## km_click, money_click, km_sec, auto_clicks_sec
const DEFINITIONS: Array[Dictionary] = [
	{
		"id": "lucky_penny",
		"name": "Lucky Penny",
		"desc": "+1 money per click",
		"cost": 8.0,
		"max_level": 1,
		"roman": false,
		"money_click": 1.0,
	},
	{
		"id": "tires",
		"name": "Tires",
		"desc": "+0.5 km per click (price rises each level)",
		"cost": 10.0,
		"max_level": -1,
		"roman": true,
		"cost_scales": true,
		"cost_scale": 1.55,
		"km_click": 0.5,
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
		"id": "cheaper_gas",
		"name": "Cheaper Gas",
		"desc": "+1 money per click",
		"cost": 15.0,
		"max_level": 1,
		"roman": false,
		"money_click": 1.0,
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
	{
		"id": "roof_rack",
		"name": "Roof Rack",
		"desc": "+0.35 km per click",
		"cost": 22.0,
		"max_level": 1,
		"roman": false,
		"km_click": 0.35,
	},
	{
		"id": "express_lane",
		"name": "Express Lane",
		"desc": "+0.2 km/s passive travel",
		"cost": 28.0,
		"max_level": 1,
		"roman": false,
		"km_sec": 0.2,
	},
	{
		"id": "magnet_wallet",
		"name": "Magnet Wallet",
		"desc": "+4 money per click",
		"cost": 72.0,
		"max_level": 1,
		"roman": false,
		"money_click": 4.0,
	},
	{
		"id": "nitro_boost",
		"name": "Nitro Boost",
		"desc": "+0.75 km per click",
		"cost": 85.0,
		"max_level": 1,
		"roman": false,
		"km_click": 0.75,
	},
	{
		"id": "fuel_tank",
		"name": "Fuel Tank",
		"desc": "+0.75 km/s passive travel",
		"cost": 95.0,
		"max_level": 1,
		"roman": false,
		"km_sec": 0.75,
	},
	{
		"id": "reinforced_frame",
		"name": "Reinforced Frame",
		"desc": "+1.25 km per click",
		"cost": 110.0,
		"max_level": 1,
		"roman": false,
		"km_click": 1.25,
	},
	{
		"id": "overdrive",
		"name": "Overdrive",
		"desc": "+0.75 auto-clicks per second",
		"cost": 125.0,
		"max_level": 1,
		"roman": false,
		"auto_clicks_sec": 0.75,
	},
	{
		"id": "golden_gearbox",
		"name": "Golden Gearbox",
		"desc": "+0.5 km and +2 money per click",
		"cost": 140.0,
		"max_level": 1,
		"roman": false,
		"km_click": 0.5,
		"money_click": 2.0,
	},
]


static func get_def(upgrade_id: String) -> Dictionary:
	for def in DEFINITIONS:
		if def["id"] == upgrade_id:
			return def
	return {}


static func purchase_cost(def: Dictionary, current_level: int) -> float:
	var base := float(def["cost"])
	if bool(def.get("cost_scales", false)):
		var scale := float(def.get("cost_scale", 1.5))
		return base * pow(scale, float(current_level))
	return base


static func shop_sort_key(def: Dictionary, level: int) -> float:
	return purchase_cost(def, level)


static func sorted_definitions_for_shop(levels: Dictionary) -> Array[Dictionary]:
	var available: Array[Dictionary] = []
	for def in DEFINITIONS:
		var level := int(levels.get(def["id"], 0))
		if can_buy_more(def, level):
			available.append(def)
	available.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var la := int(levels.get(a["id"], 0))
		var lb := int(levels.get(b["id"], 0))
		var ca := shop_sort_key(a, la)
		var cb := shop_sort_key(b, lb)
		if is_equal_approx(ca, cb):
			return str(a["name"]) < str(b["name"])
		return ca < cb
	)
	return available


static func sorted_definitions_owned(levels: Dictionary) -> Array[Dictionary]:
	var owned: Array[Dictionary] = []
	for def in DEFINITIONS:
		if int(levels.get(def["id"], 0)) > 0:
			owned.append(def)
	owned.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ca := float(a["cost"])
		var cb := float(b["cost"])
		if is_equal_approx(ca, cb):
			return str(a["name"]) < str(b["name"])
		return ca < cb
	)
	return owned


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
