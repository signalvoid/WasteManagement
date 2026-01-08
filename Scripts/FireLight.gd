extends OmniLight3D

var noise = FastNoiseLite.new()
var time = 0.0

func _ready():
	noise.seed = randi()
	noise.frequency = 0.5

func _process(delta):
	time += delta * 10.0
	# Noise returns -1 to 1, we map it to 1.0 - 2.0 energy
	light_energy = 1.5 + noise.get_noise_1d(time)
