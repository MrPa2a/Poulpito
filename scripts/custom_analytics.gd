extends Node

var natural_earn_coin_count = 0
var double_earn_coin_count = 0
var bomb_earn_coin_count = 0

func new_played_game():
	natural_earn_coin_count -= bomb_earn_coin_count
	var data = {
		"score": GameVariables.score, 
		"natural": natural_earn_coin_count,
		"double": double_earn_coin_count,
		"bomb": bomb_earn_coin_count
	}
	print("data", data)
	Analytics.add_event("Game score", data)
	natural_earn_coin_count = 0
	double_earn_coin_count = 0
	bomb_earn_coin_count = 0
