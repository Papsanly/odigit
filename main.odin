package odigit

import "core:math/rand"
import rl "vendor:raylib"

IMAGE_WIDTH :: 28
IMAGE_HEIGHT :: 28
WINDOW_WIDTH :: 1000
WINDOW_HEIGHT :: 800
TRAIN_IMAGES_COUNT :: 60_000

Image :: [IMAGE_HEIGHT][IMAGE_WIDTH]byte

Images :: struct($N: u32be) {
	magic:  u32be,
	count:  u32be,
	height: u32be,
	width:  u32be,
	data:   [N]Image,
}

Labels :: struct($N: u32be) {
	magic: u32be,
	count: u32be,
	data:  [N]byte,
}

load_mnist :: proc($prefix: string, $N: u32be) -> (^Images(N), ^Labels(N)) {
	images_file := #load("data/" + prefix + "-images.idx3-ubyte", []Images(N))
	labels_file := #load("data/" + prefix + "-labels.idx1-ubyte", []Labels(N))
	assert(len(images_file) == 1)
	assert(len(labels_file) == 1)
	images := &images_file[0]
	labels := &labels_file[0]
	assert(images.magic == 2051)
	assert(labels.magic == 2049)
	assert(images.width == IMAGE_WIDTH)
	assert(images.height == IMAGE_HEIGHT)
	assert(images.count == N)
	assert(labels.count == N)
	return images, labels
}

main :: proc() {
	train_images, train_labels := load_mnist("train", TRAIN_IMAGES_COUNT)

	rl.SetConfigFlags({.VSYNC_HINT, .WINDOW_HIGHDPI, .MSAA_4X_HINT})
	rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, "mnist")

	index := rand.int_range(0, TRAIN_IMAGES_COUNT)
	image := &train_images.data[index]
	label := train_labels.data[index]

	texture := rl.LoadTextureFromImage(
		{image, IMAGE_WIDTH, IMAGE_HEIGHT, 1, .UNCOMPRESSED_GRAYSCALE},
	)

	for !rl.WindowShouldClose() {
		if rl.IsKeyPressed(.SPACE) {
			index = rand.int_range(0, TRAIN_IMAGES_COUNT)
			image = &train_images.data[index]
			label = train_labels.data[index]
			rl.UpdateTexture(texture, image)
		}

		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)
		side := f32(min(WINDOW_WIDTH, WINDOW_HEIGHT))
		rl.DrawTexturePro(
			texture,
			{0, 0, IMAGE_WIDTH, IMAGE_HEIGHT},
			{WINDOW_WIDTH / 2, WINDOW_HEIGHT / 2, side, side},
			{side / 2, side / 2},
			0,
			rl.WHITE,
		)
		rl.DrawTextCodepoint(rl.GetFontDefault(), '0' + rune(label), {10, 10}, 40, rl.WHITE)
		rl.EndDrawing()
	}
}
