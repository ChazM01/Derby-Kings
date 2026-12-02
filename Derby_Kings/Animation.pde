class Animation {
  // variables
  PImage[] images;
  float speed;
  float scale;

  float index;
  boolean isAnimating;

  // constructor
  Animation(PImage[] tempImages, float tempSpeed, float tempScale) {
    images = tempImages;
    speed = tempSpeed;
    scale = tempScale;

    index = 0;
    isAnimating = false;
    
    for (int i = 0; i<tempImages.length; i++){
      images[i].resize(int(images[i].width*scale), 
                       int(images[i].height*scale));
    }
  }

  // updates the index which image to display for
  // the animation
  void next() { 
    index += speed;

    // resets the index if it is too big
    if (index >= images.length) {
      index=0;
      isAnimating=false;
    }
  }

  // display an image of the animation
  void display(float x, float y, float d) {
  imageMode(CENTER);

  if (isAnimating) {
    int imageIndex = int(index);

    image(images[imageIndex], x, y, d, d);

    next();
  } else {
    image(images[0], x, y, d, d);
  }
}
}
