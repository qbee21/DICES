extends RefCounted

const SIDE=208
const COLS=5
const IDS=["fight","elite","pack","medics","sappers","mage21","brute21","chemist21","necro21","warden14","moth14","lynx14","boss1","boss2","boss3","boss4","raven14","glass14","hound14","shade14","oracle17","winter17"]

static func cell(index:int)->Vector2i:
	return Vector2i(index%COLS,floori(float(index)/COLS))
