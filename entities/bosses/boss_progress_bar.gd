extends ProgressBar

# Define the threshold colors
var color_green: Color = Color(0, 1, 0)         # Green (70% and above)
var color_light_green: Color = Color(0.5, 1, 0) # Light Green (50% to 70%)
var color_orange: Color = Color(1, 0.5, 0)      # Orange (30% to 50%)
var color_red: Color = Color(1, 0, 0)           # Red (Below 30%)

# Called every frame to update the progress bar color
func _process(delta: float) -> void:
	# Calculate the percentage of the progress bar (0.0 to 1.0)
	var value_ratio: float = (value - min_value) / (max_value - min_value)
	
	# Determine the color based on the value ratio
	var current_color: Color
	if value_ratio > 0.7:
		current_color = color_green
	elif value_ratio > 0.5:
		current_color = color_light_green
	elif value_ratio > 0.2:
		current_color = color_orange
	else:
		current_color = color_red
	
	# Update the fill color of the progress bar
	get_theme_stylebox("fill").bg_color = current_color
