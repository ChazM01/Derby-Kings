class Ball {

  ////////////////////////////////////
  
  int startTime = millis();
  int currentTime;
  int interval = 1000;
  
  float pitchSpeed;

  float x;
  float y;
  float d;
  color c;

  boolean hitBall = false;
  float hitX;
  float hitY;

  boolean active = false;
  
  /////////////////////////////////////

  Ball(float startingX, float startingY, float startingD, color startingC) {
  x = startingX;
  y = startingY;
  d = startingD;
  c = startingC;
  
  pitchSpeed = random(0.8, 3.0);
}

  ////////////////////////////////////

  void render() {
    fill(c);
    circle(x,y,d);
  }
  
  void hitDirection() {
  hitX = random(-6, 6);
  hitY = random(-6, -2);
}

  void approach() {

  currentTime = millis();

  if (currentTime - startTime >= interval) {

    if (d < 150) {
      d = d + pitchSpeed;
    }

    else {
      active = false;
      d = 0;
    }
  }
}
  
  
  void hitAway() {
  if (d > 0) {
    d = max(0, d - 1.5);
    x = x + hitX;
    y = y + hitY;
  } else {
    hitBall = false;
  }
}
}
