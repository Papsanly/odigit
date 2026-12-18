package odigit

IMAGE_WIDTH :: 28
IMAGE_HEIGHT :: 28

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
	train_images, train_labels := load_mnist("train", 60_000)
}
