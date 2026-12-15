class_name K9Data
extends RefCounted

const WEAPONS: = {
	"p9": {"name": "P-9 SIDEARM", "kind": "pistol", "dmg": 18, "rpm": 340, "mag": 12, "reload": 0.9, "auto": false, "spread": 6.0, "pellets": 1, "cost": 0, "desc": "Standard issue. Never jams."}, 
	"vxs": {"name": "VXS-9 SMG", "kind": "smg", "dmg": 13, "rpm": 820, "mag": 32, "reload": 1.1, "auto": true, "spread": 16.0, "pellets": 1, "cost": 450, "desc": "Wall of lead. Chews mags."}, 
	"k4": {"name": "K-4 CARBINE", "kind": "carbine", "dmg": 26, "rpm": 500, "mag": 24, "reload": 1.3, "auto": true, "spread": 9.0, "pellets": 1, "cost": 600, "desc": "The workhorse. Laser-tight."}, 
	"m870": {"name": "M870 BREACHER", "kind": "shotgun", "dmg": 11, "rpm": 95, "mag": 6, "reload": 1.9, "auto": false, "spread": 46.0, "pellets": 6, "cost": 900, "desc": "Room broom. Devastating up close."}, 
	"lr50": {"name": "LR-50 LONGRIFLE", "kind": "sniper", "dmg": 130, "rpm": 52, "mag": 5, "reload": 2.1, "auto": false, "spread": 1.0, "pellets": 1, "cost": 1500, "desc": "One breath. One erase."}, 
}

const ETYPES: = {
	"grunt": {"hp": 30, "aim": 1.7, "dmg": 8, "burst": 1, "armor": 1.0, "cr": 10, "scale": 1.0}, 
	"rusher": {"hp": 30, "aim": 1.15, "dmg": 5, "burst": 3, "armor": 1.0, "cr": 12, "scale": 1.0}, 
	"heavy": {"hp": 110, "aim": 2.1, "dmg": 14, "burst": 2, "armor": 0.35, "cr": 25, "scale": 1.22}, 
	"sniper": {"hp": 25, "aim": 2.3, "dmg": 26, "burst": 1, "armor": 1.0, "cr": 20, "scale": 1.0}, 
	"oracle": {"hp": 420, "aim": 1.5, "dmg": 16, "burst": 3, "armor": 0.5, "cr": 200, "scale": 1.3}, 
}

const MISSIONS: = [
	{"id": "m1", "act": 1, "title": "PAPER TRAIL", "loc": "KHARAN DOCKS", "type": "cqb", "reward": 100, 
		"brief": "HALCYON moves weapons through the Kharan docks at night. Your team hits the customs yard; you are the tip. Clear every hostile. The manifest on that dock names the next node in the network.", 
		"obj": ["Clear the customs yard", "No friendlies on site - weapons free"], 
		"stops": [
			{"bg": "docks", "spawns": [[0.6, "grunt", 0.28, 0.62], [1.6, "grunt", 0.68, 0.6], [3.0, "grunt", 0.5, 0.55]]}, 
			{"bg": "docks", "spawns": [[0.5, "grunt", 0.2, 0.6], [1.2, "rusher", 0.8, 0.58], [2.4, "grunt", 0.55, 0.5], [3.6, "grunt", 0.35, 0.58]]}, 
			{"bg": "docks2", "spawns": [[0.5, "rusher", 0.3, 0.6], [1.4, "grunt", 0.7, 0.55], [2.2, "sniper", 0.5, 0.34], [3.4, "grunt", 0.15, 0.6], [4.2, "rusher", 0.85, 0.6]]}, 
			{"bg": "docks2", "spawns": [[0.5, "heavy", 0.5, 0.55], [1.6, "grunt", 0.2, 0.6], [2.4, "grunt", 0.8, 0.6], [3.6, "rusher", 0.5, 0.62]]}]}, 
	{"id": "m2", "act": 1, "title": "QUIET HOURS", "loc": "HILLTOP OVERLOOK", "type": "sniper", "reward": 120, 
		"brief": "The manifest points to a courier meet below your position. Three lookouts watch the road. A lookout who sees a body fall reaches for a radio. Radios blink amber. Silence them first, then drop the courier.", 
		"obj": ["Overwatch only - LR-50 issued", "Drop lookouts before they radio out"], 
		"stops": [
			{"bg": "overwatch", "stealth": true, "spawns": [[0.8, "grunt", 0.22, 0.52], [0.8, "grunt", 0.52, 0.46], [0.8, "sniper", 0.8, 0.42], [0.8, "rusher", 0.42, 0.62]]}, 
			{"bg": "overwatch2", "stealth": true, "spawns": [[0.8, "sniper", 0.18, 0.4], [0.8, "grunt", 0.45, 0.55], [0.8, "grunt", 0.7, 0.5], [0.8, "rusher", 0.85, 0.62], [0.8, "sniper", 0.58, 0.36]]}]}, 
	{"id": "m3", "act": 1, "title": "HOUSE OF GLASS", "loc": "MERIDIAN HOTEL", "type": "cqb", "reward": 150, 
		"brief": "The courier talked. HALCYON wired the Meridian Hotel - a civilian tower - as insurance. Sweep floor by floor, then cut their insurance policy short. Bomb team says the device is live on the roof.", 
		"obj": ["Clear the lobby and suites", "Defuse the device on the roof"], 
		"stops": [
			{"bg": "hotel", "spawns": [[0.5, "grunt", 0.25, 0.6], [1.2, "grunt", 0.75, 0.58], [2.6, "rusher", 0.5, 0.55]]}, 
			{"bg": "hotel2", "spawns": [[0.5, "rusher", 0.2, 0.6], [1.0, "grunt", 0.5, 0.5], [1.8, "grunt", 0.8, 0.6], [3.0, "heavy", 0.5, 0.55]]}, 
			{"bg": "hotel3", "spawns": [[0.4, "grunt", 0.3, 0.58], [1.2, "sniper", 0.7, 0.32], [2.2, "rusher", 0.55, 0.6], [3.0, "grunt", 0.15, 0.62]]}, 
			{"bg": "roof", "spawns": [], "defuse": {"wires": 4, "rounds": 2, "time": 26}}]}, 
	{"id": "m4", "act": 2, "title": "IRON HORSE", "loc": "VRAIL YARDS", "type": "cqb", "reward": 180, 
		"brief": "The network is a rail line now - arms moving east on freight. Interdiction at the Vrail yards. They know we are coming; expect rushers and at least one armored asset.", 
		"obj": ["Sweep the freight yard", "Expect heavy armor"], 
		"stops": [
			{"bg": "rail", "spawns": [[0.4, "rusher", 0.3, 0.6], [1.0, "rusher", 0.7, 0.6], [2.0, "grunt", 0.5, 0.5], [3.0, "grunt", 0.15, 0.62]]}, 
			{"bg": "rail", "spawns": [[0.4, "heavy", 0.5, 0.55], [1.4, "rusher", 0.2, 0.6], [2.2, "grunt", 0.8, 0.58], [3.4, "sniper", 0.65, 0.3]]}, 
			{"bg": "rail2", "spawns": [[0.4, "rusher", 0.25, 0.6], [0.9, "rusher", 0.55, 0.6], [1.5, "rusher", 0.8, 0.6], [2.6, "heavy", 0.4, 0.55], [3.6, "grunt", 0.65, 0.5]]}, 
			{"bg": "rail2", "spawns": [[0.4, "heavy", 0.3, 0.55], [1.2, "sniper", 0.75, 0.3], [2.0, "rusher", 0.5, 0.6], [3.0, "heavy", 0.7, 0.55]]}]}, 
	{"id": "m5", "act": 2, "title": "COLD RELAY", "loc": "MOUNTAIN COMMS STATION", "type": "sniper", "reward": 200, 
		"brief": "HALCYON coordinates through a mountain relay. Approach is watched by five sentries with overlapping sightlines. Take the relay silent and the network goes deaf.", 
		"obj": ["Silent approach - ordered targets", "Radios blink amber"], 
		"stops": [
			{"bg": "relay", "stealth": true, "spawns": [[0.8, "sniper", 0.2, 0.38], [0.8, "grunt", 0.42, 0.55], [0.8, "grunt", 0.62, 0.5], [0.8, "sniper", 0.82, 0.4], [0.8, "rusher", 0.5, 0.65]]}, 
			{"bg": "relay2", "stealth": true, "spawns": [[0.8, "rusher", 0.25, 0.6], [0.8, "sniper", 0.5, 0.35], [0.8, "grunt", 0.72, 0.55], [0.8, "heavy", 0.4, 0.58], [0.8, "grunt", 0.88, 0.6]]}]}, 
	{"id": "m6", "act": 2, "title": "BLACK VAULT", "loc": "SUBLEVEL DATA VAULT", "type": "cqb", "reward": 240, 
		"brief": "The relay went dark and HALCYON is burning evidence in a hardened sublevel. Two scuttle charges, one vault of names - including ORACLE's. Cut both charges and take the vault intact.", 
		"obj": ["Two devices, two defusals", "Heavy resistance"], 
		"stops": [
			{"bg": "vault", "spawns": [[0.4, "heavy", 0.5, 0.55], [1.2, "rusher", 0.25, 0.6], [2.2, "rusher", 0.75, 0.6]]}, 
			{"bg": "vault2", "spawns": [], "defuse": {"wires": 5, "rounds": 2, "time": 24}}, 
			{"bg": "vault", "spawns": [[0.4, "rusher", 0.2, 0.6], [0.9, "heavy", 0.55, 0.55], [2.0, "sniper", 0.8, 0.3], [3.0, "rusher", 0.35, 0.62], [4.0, "grunt", 0.7, 0.6]]}, 
			{"bg": "vault2", "spawns": [], "defuse": {"wires": 5, "rounds": 3, "time": 26}}, 
			{"bg": "vault3", "spawns": [[0.4, "heavy", 0.4, 0.55], [1.4, "heavy", 0.65, 0.55], [2.6, "sniper", 0.5, 0.3], [3.6, "rusher", 0.2, 0.6]]}]}, 
	{"id": "m7", "act": 3, "title": "RED ROAD", "loc": "CANYON CONVOY", "type": "cqb", "reward": 260, 
		"brief": "ORACLE runs. The convoy route threads a canyon with one choke point, and you are standing in it. Stop the convoy. If ORACLE's escort is here, the man himself is close.", 
		"obj": ["Break the convoy escort", "Fast movers - hold the choke"], 
		"stops": [
			{"bg": "canyon", "spawns": [[0.3, "rusher", 0.3, 0.6], [0.8, "rusher", 0.6, 0.6], [1.3, "rusher", 0.8, 0.6], [2.2, "grunt", 0.45, 0.5]]}, 
			{"bg": "canyon", "spawns": [[0.4, "heavy", 0.5, 0.55], [1.0, "rusher", 0.25, 0.62], [1.8, "rusher", 0.75, 0.62], [2.8, "sniper", 0.55, 0.28]]}, 
			{"bg": "canyon2", "spawns": [[0.3, "rusher", 0.2, 0.6], [0.7, "rusher", 0.45, 0.6], [1.1, "heavy", 0.7, 0.55], [2.2, "sniper", 0.3, 0.3], [3.2, "heavy", 0.55, 0.55], [4.2, "rusher", 0.85, 0.6]]}]}, 
	{"id": "m8", "act": 3, "title": "THE AERIE", "loc": "CLIFFSIDE NEST", "type": "sniper", "reward": 300, 
		"brief": "ORACLE's last screen: shooters dug into a cliffside aerie with radios and overlapping fields of fire. One wrong body and the whole nest lights up. Slow is smooth. Smooth is fast.", 
		"obj": ["Ordered targets", "No alarm"], 
		"stops": [
			{"bg": "aerie", "stealth": true, "spawns": [[0.8, "sniper", 0.15, 0.4], [0.8, "grunt", 0.33, 0.56], [0.8, "sniper", 0.5, 0.34], [0.8, "grunt", 0.66, 0.55], [0.8, "sniper", 0.82, 0.42], [0.8, "heavy", 0.48, 0.62]]}, 
			{"bg": "aerie2", "stealth": true, "spawns": [[0.8, "sniper", 0.22, 0.36], [0.8, "heavy", 0.45, 0.6], [0.8, "grunt", 0.6, 0.52], [0.8, "sniper", 0.78, 0.38], [0.8, "rusher", 0.5, 0.66]]}]}, 
	{"id": "m9", "act": 3, "title": "ORACLE", "loc": "THE EXCHANGE", "type": "cqb", "reward": 400, 
		"brief": "This is the room. ORACLE - the banker, the voice, the man who armed a war from a desk - is on the exchange floor with everything he has left. End the network tonight. No cliffhangers.", 
		"obj": ["Breach the exchange", "Eliminate ORACLE"], 
		"stops": [
			{"bg": "exchange", "spawns": [[0.4, "heavy", 0.35, 0.55], [1.2, "rusher", 0.7, 0.6], [2.2, "sniper", 0.55, 0.3], [3.2, "grunt", 0.2, 0.6]]}, 
			{"bg": "exchange", "spawns": [[0.4, "heavy", 0.6, 0.55], [1.0, "heavy", 0.3, 0.55], [2.2, "rusher", 0.5, 0.62], [3.0, "sniper", 0.75, 0.3]]}, 
			{"bg": "exchange2", "spawns": [[0.5, "oracle", 0.5, 0.52], [1.8, "rusher", 0.25, 0.6], [3.0, "rusher", 0.75, 0.6], [4.4, "grunt", 0.6, 0.58]]}]}, 
]

const ENDING: = "The exchange floor goes quiet at 03:12. ORACLE's ledger - every account, every route, every bought official - is in evidence bags by dawn. HALCYON does not regroup. There is no one left to pay the bills.\n\nKESTREL-9 stood down. Debrief says: network eliminated, zero assets lost, no loose ends. The file gets a black stamp and a shelf.\n\nSome wars end with a parade. This one ended in a quiet room, because you were faster.\n\n- CASE CLOSED -"

const HOLDOUT_BGS: = ["docks", "rail", "canyon", "exchange", "rail2", "canyon2"]
const WIRE_COLORS: = [Color("c23a22"), Color("e8850c"), Color("3a3223"), Color("6e6247"), Color("8a7d5f"), Color("17140f")]
const ACT_GRADES: = {1: Color(0.91, 0.52, 0.05, 0.055), 2: Color(0.21, 0.26, 0.41, 0.1), 3: Color(0.76, 0.23, 0.13, 0.075)}
