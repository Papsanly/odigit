package odigit

import "core:fmt"
import "core:math/rand"
import rl "vendor:raylib"

IMAGE_WIDTH :: 28
IMAGE_HEIGHT :: 28
WINDOW_WIDTH :: 1000
WINDOW_HEIGHT :: 800
TRAIN_DATASET_SIZE :: 60_000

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

App :: struct {
	images:   ^Images(TRAIN_DATASET_SIZE),
	labels:   ^Labels(TRAIN_DATASET_SIZE),
	texture:  rl.Texture2D,
	text_buf: [256]byte,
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

update_sample :: proc(app: ^App) {
	index := rand.int_range(0, len(app.images.data))
	image := &app.images.data[index]
	label := app.labels.data[index]
	fmt.bprintf(app.text_buf[:], "Label: %v\nIndex: %v\x00", label, index)
	rl.UpdateTexture(app.texture, image)
}

draw :: proc(app: ^App) {
	w, h := f32(rl.GetScreenWidth()), f32(rl.GetScreenHeight())
	side := min(w, h)
	src := rl.Rectangle{0, 0, IMAGE_WIDTH, IMAGE_HEIGHT}
	dst := rl.Rectangle{WINDOW_WIDTH / 2, WINDOW_HEIGHT / 2, side, side}
	origin := rl.Vector2{side / 2, side / 2}
	rl.DrawTexturePro(app.texture, src, dst, origin, 0, rl.WHITE)
	rl.DrawText(cstring(&app.text_buf[0]), 10, 10, 25, rl.WHITE)
}

main :: proc() {
	train_images, train_labels := load_mnist("train", TRAIN_DATASET_SIZE)

	rl.SetConfigFlags({.VSYNC_HINT, .WINDOW_HIGHDPI, .MSAA_4X_HINT, .WINDOW_RESIZABLE})
	rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, "mnist")

	app := App {
		images  = train_images,
		labels  = train_labels,
		texture = rl.LoadTextureFromImage(
			{nil, IMAGE_WIDTH, IMAGE_HEIGHT, 1, .UNCOMPRESSED_GRAYSCALE},
		),
	}

	update_sample(&app)
	for !rl.WindowShouldClose() {
		if rl.IsKeyPressed(.SPACE) {
			update_sample(&app)
		}
		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)
		draw(&app)
		rl.EndDrawing()
	}
}
