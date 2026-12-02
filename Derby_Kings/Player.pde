class Player {

 ////////////////////////////
  
  float x;
  float y;
  float d;
  color c;

  // Strike zone stays in the middle of the screen
  float strikeX = width/2;
  float strikeY = 400;
  float strikeW = 100;
  float strikeH = 120;

  ////////////////////////////

  Player(float startingX, float startingY, float startingD, color startingC) {
    x = startingX;
    y = startingY;
    d = startingD;
    c = startingC;
  }

   ////////////////////////////

  void render() {
  // Strike zone
  noFill();
  stroke(255);
  rect(strikeX, strikeY, strikeW, strikeH);

  // Player animation
  imageMode(CENTER);
  image(playerImages[swingFrame], x, y, 200, 500);
}

  // Move player with arrow keys
  void move(int direction) {

    if (direction == LEFT) {
      x = x - 10;
    }

    if (direction == RIGHT) {
      x = x + 10;
    }
  }
}
