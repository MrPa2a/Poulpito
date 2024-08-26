extends Node

var natural_earn_coin_count = 0
var double_earn_coin_count = 0
var bomb_earn_coin_count = 0

var last_data = {
	"score": GameVariables.score, 
	"natural": "unknown",
	"double": "unknown",
	"bomb": "unknown"
}

func new_played_game():
	natural_earn_coin_count -= bomb_earn_coin_count
	var data = {
		"score": GameVariables.score, 
		"natural": natural_earn_coin_count,
		"double": double_earn_coin_count,
		"bomb": bomb_earn_coin_count
	}
	last_data = data
	print("data", data)
	Analytics.add_event("Game score", data)
	natural_earn_coin_count = 0
	double_earn_coin_count = 0
	bomb_earn_coin_count = 0

func post_new_score(leaderbord_id, best_score):
	Leaderboards.post_guest_score(
		leaderbord_id, 
		best_score, 
		GameVariables.player_name, 
		{
			"platform": GameVariables.get_user_platform(),
			"double_coin": last_data.double,
			"bomb_coin": last_data.bomb
		}
	)

func update_player_name():
	var current_data_dict = await Leaderboards.get_player_scores(GameVariables.leaderboard_id)
	if !current_data_dict.scores.is_empty():
		var player_score = current_data_dict.scores[0]
		print(player_score)
		Leaderboards.post_guest_score(
			GameVariables.leaderboard_id,
			player_score.score, 
			GameVariables.player_name, 
			player_score.metadata,
			player_score.timestamp + 1
		)
		

