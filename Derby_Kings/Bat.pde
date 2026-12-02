class Bat {
  
  /////////////////////////

  float angle = 0;
  float swingSpeed;
  boolean swinging = false;

  float x;
  float y;
  float w;
  float h;
  color c;
  
  ////////////////////////

  Bat(float startingX, float startingY, float startingW, float startingH, color startingC){
    x = startingX;
    y = startingY;
    w = startingW;
    h = startingH;
    c = startingC;
  }
  
  ///////////////////////

  void render() {
  imageMode(CENTER);

  float batX = p1.x + batOffsetX[swingFrame];
  float batY = p1.y + batOffsetY[swingFrame];

  image(batImages[swingFrame], batX, batY, 200, 280);
}


  void swing(boolean power) {
    angle = 0;
    swinging = true;

    if (power == true) {
      swingSpeed = 0.25;
  } else {
      swingSpeed = 0.15;
  }
}

  void updateSwing() {
    if (swinging == true) {
      angle = angle + swingSpeed;

    if (angle >= PI) {
      angle = 0;
      swinging = false;
    }
  }
}
}
