@icon ("res://addons/at-icons/mesh/laser.svg")
class_name DamageDealerInfo_Reference extends Resource

const DEFAULT_DAMAGE_DEALER_PATH = "uid://du58lhcg27607"

enum DamageDealerType { 
	NA = 0, 
	BULLET = 1,
	MISSILE = 2, 
	GRENADE = 3, 
	SHELL = 4,
	LIGHTNING = 10,
}

static var _damange_dealer_paths : Dictionary[DamageDealerType, String] = {
	DamageDealerType.BULLET: "uid://yvr3e28tp2b6", 
#	DamageDealerType.MISSILE: "", 
#	DamageDealerType.GRENADE: "",
#	DamageDealerType.SHELL: "",
	DamageDealerType.LIGHTNING: "uid://bfkl678rv1avw", 
}

static func get_damage_dealer_type_path(_damage_dealer_type: DamageDealerType) -> String:
	return _damange_dealer_paths.get(_damage_dealer_type, DEFAULT_DAMAGE_DEALER_PATH)
