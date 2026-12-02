// make ball grow when clicking b
// have an arraylist
// use the bullet video
// when ball is a certain size press spacebar and print success

PImage[] baseballSprites = new PImage[3];
PImage[] fieldImages = new PImage[1];
PImage[] playerImages = new PImage[8];
PImage[] batImages = new PImage[8];

int swingFrame = 0;
int swingTime = 0;
int swingInterval = 40;

float[] batOffsetX = {-43, -25, -12, -2, 65, 95, 65, 55};
float[] batOffsetY = {-132, -130, -137, -135, -112, -112, -140, -160};

boolean playerSwinging = false;

PFont gameFont;

Animation baseballAnimation;

import processing.sound.*;

SoundFile hit;
SoundFile background;

  int homeRunDistance = 0;
  int homeRunTime = 0;
  boolean showHomeRun = false;

  int lastPitchTime = 0;
  int pitchInterval = 1000;

  int numberOfPlayers = 1;
  int currentPlayer = 1;

  int player1Score = 0;
  int player2Score = 0;

  int gameState = 0;

  boolean timerMode = false;

  int outs = 0;
  int maxOuts = 3;
  int homeRuns = 0;

  int gameStart = 0;
  int gameTime = 90000;
  int timeLeft = 90000;

ArrayList<Ball> balls = new ArrayList<Ball>();

Player p1;
Bat b1;

////////////////////////////////////////////////////

void setup() {
  size(800, 600);
  
  gameFont = createFont("PressStart2P-Regular.ttf", 32);
  textFont(gameFont);
  
  fieldImages[0] = loadImage("field.png");
  
  rectMode(CENTER);  
  
  for (int i = 0; i < 8; i++) {
    playerImages[i] = loadImage("player" + i + ".png");
    batImages[i] = loadImage("bat" + i + ".png");
  }
  
  // Load baseball images
  baseballSprites[0] = loadImage("baseball0.png");
  baseballSprites[1] = loadImage("baseball1.png");
  baseballSprites[2] = loadImage("baseball2.png");

  if (baseballSprites[0] != null &&
    baseballSprites[1] != null &&
    baseballSprites[2] != null) {
    baseballAnimation = new Animation(baseballSprites, 0.15, 1);
  }
  
  hit = new SoundFile(this, "hit.wav");
  background = new SoundFile(this, "background.mp3");

  balls.add(new Ball(width/2, 400, 10, color(255)));

  p1 = new Player(200, 400, 200, color(0, 255, 0));
  b1 = new Bat(250, 325, 35, 200, color(#B28A5A));
}

/////////////////////////////////////////////////////

void draw() {
  if (gameState == 0) {
    playerMenu();
    return;
  }

  if (gameState == 3) {
    menu();
    return;
  }

  if (gameState == 2) {
    gameOver();
    return;
  }
  
  imageMode(CENTER);
  image(fieldImages[0], width/2, height/2, width, height);
  scoreboard();
  autoPitch();
  displayHomeRun();
  
  if (timerMode == true) {

    timeLeft = max(0, gameTime - (millis() - gameStart));

  if (timeLeft <= 0) {
      endRound();
      return;
    }
  }
 
  else {
    if (outs >= maxOuts) {
      endRound();
      return;
    }
  }
  
  // Baseball animation
  if (mousePressed) {
    baseballAnimation.isAnimating = true;
  }


  if(background.isPlaying() == false){
    background.play();
    }

  // Draw the bat
  b1.updateSwing();
  b1.render();
  updatePlayerSwing();
  
  // Draw the strike zone
  p1.render();

  // Update and display all baseballs
  for (int i = 0; i < balls.size(); i++) {
    Ball currentBall = balls.get(i);

  if (currentBall.hitBall) {
    currentBall.hitAway();
  } 
  else if (currentBall.active) {
    currentBall.approach();
  }

  currentBall.render();

  if (baseballAnimation != null) {
    baseballAnimation.isAnimating =
    currentBall.active || currentBall.hitBall;

    baseballAnimation.display(
      currentBall.x,
      currentBall.y,
      currentBall.d);
    }
  }
}

///////////////////////////////////////////////////////

void mousePressed() {

  if (mouseX > 275 && mouseX < 525) {

    // Player selection menu
    if (gameState == 0) {

      if (mouseY > 265 && mouseY < 335) {
        numberOfPlayers = 1;
        gameState = 3;
      }

      else if (mouseY > 365 && mouseY < 435) {
        numberOfPlayers = 2;
        gameState = 3;
      }
    }

    // Game mode selection menu
    else if (gameState == 3) {

      if (mouseY > 185 && mouseY < 255) {
        timerMode = true;
        startGame(0);
      }

      else if (mouseY > 285 && mouseY < 355) {
        timerMode = false;
        startGame(3);
      }

      else if (mouseY > 385 && mouseY < 455) {
        timerMode = false;
        startGame(5);
      }

      else if (mouseY > 485 && mouseY < 555) {
        timerMode = false;
        startGame(10);
      }
    }
  }
 }

void keyPressed() {

  // Return to main menu
  if (key == 'm' || key == 'M') {
    gameState = 0;
    return;
  }

  // Prevent gameplay controls outside the game
  if (gameState != 1) {
    return;
  }

  // Normal swing
  if (key == ' ') {
    startSwing();
    checkSwing(false);
  }

  // Power swing
  if (key == 'p' || key == 'P') {
    startSwing();
    checkSwing(true);
  }

  // Move player
  p1.move(keyCode);
}

////////////////////////////////////////////////////////

// Check whether the swing was successful
void checkSwing(boolean power) {

  if (balls.size() == 0) {
    return;
  }

  Ball currentBall = balls.get(balls.size() - 1);

  if (currentBall.active == false) {
    return;
  }

  // NORMAL SWING
  if (power == false) {

    // Home run window
    if (currentBall.d >= 45 && currentBall.d <= 55) {

      println("HOME RUN! Normal swing!");
      homeRuns = homeRuns + 1;
      
      homeRunDistance = int(random(330, 511));
      homeRunTime = millis();
      showHomeRun = true;

      hit.play();
      currentBall.hitBall = true;
      currentBall.hitDirection();
    }

    // Out window
    else if (currentBall.d >= 35 && currentBall.d <= 65) {

      println("OUT! Weak contact!");
      outs = outs + 1;

      hit.play();
      currentBall.hitBall = true;
      currentBall.hitDirection();
    }

    // Missed swing
    else {
      println("SWING AND MISS!");
      outs = outs + 1;
  
      currentBall.d = 0;
      currentBall.active = false;
    }
  }

  // POWER SWING
  else {

    // Smaller home run window
    if (currentBall.d >= 48 && currentBall.d <= 52) {

      println("HOME RUN! Power swing!");
      homeRuns = homeRuns + 1;
      
      homeRunDistance = int(random(330, 511));
      homeRunTime = millis();
      showHomeRun = true;

      hit.play();
      currentBall.hitBall = true;
      currentBall.hitDirection();
    }

    // Smaller out window
    else if (currentBall.d >= 42 && currentBall.d <= 58) {

      println("OUT! Power swing!");
      outs = outs + 1;

      hit.play();
      currentBall.hitBall = true;
      currentBall.hitDirection();
    }

    // Missed swing
    else {
      println("SWING AND MISS!");
      outs = outs + 1;

      currentBall.d = 0;
      currentBall.active = false;
    }
  }

  currentBall.active = false;
}

void menu() {
  background(30, 60, 40);

  fill(255);
  textAlign(CENTER, CENTER);
  textSize(60);
  text("DERBY KINGS", width/2, 80);

  textSize(25);
  text("Select Game Mode", width/2, 150);

  menuButton(220, "1:30 TIMER");
  menuButton(320, "3 OUTS");
  menuButton(420, "5 OUTS");
  menuButton(520, "10 OUTS");
}

void scoreboard() {

  fill(42);
  textSize(25);
  textAlign(LEFT, CENTER);

  text("Home Runs: " + homeRuns, 20, 30);

  textAlign(RIGHT, CENTER);

  if (timerMode == true) {

    int minutes = timeLeft / 60000;
    int seconds = (timeLeft / 1000) % 60;

    text(minutes + ":" + nf(seconds, 2), width - 20, 30);
  }

  else {
    text("Outs: " + outs + "/" + maxOuts, width - 20, 30);
  }
  
  if (numberOfPlayers == 2) {
  textAlign(CENTER, CENTER);
  text("Player " + currentPlayer, width/2, 80);
}
}

void startGame(int selectedOuts) {

  currentPlayer = 1;
  player1Score = 0;
  player2Score = 0;

  maxOuts = selectedOuts;

  resetRound();

  gameState = 1;
}

void resetRound() {

  outs = 0;
  homeRuns = 0;

  gameStart = millis();
  timeLeft = gameTime;

  balls.clear();
  balls.add(new Ball(width/2, 400, 10, color(255)));
  
  lastPitchTime = millis();
  
  showHomeRun = false;
}

void endRound() {

  if (currentPlayer == 1) {

    player1Score = homeRuns;

    if (numberOfPlayers == 2) {
      currentPlayer = 2;
      resetRound();
    }

    else {
      gameState = 2;
    }
  }

  else {
    player2Score = homeRuns;
    gameState = 2;
  }
}

void menuButton(int y, String words) {
  rectMode(CENTER);

  fill(230, 190, 100);
  rect(width/2, y, 250, 70);

  fill(0);
  textAlign(CENTER, CENTER);
  textSize(23);
  text(words, width/2, y);
}

void gameOver() {

  background(30, 60, 40);

  fill(255);
  textAlign(CENTER, CENTER);

  textSize(60);
  text("GAME OVER", width/2, 100);

  textSize(35);

  if (numberOfPlayers == 1) {
    text("Home Runs: " + player1Score, width/2, 250);
  }

  else {
    text("Player 1: " + player1Score, width/2, 200);
    text("Player 2: " + player2Score, width/2, 275);

    if (player1Score > player2Score) {
      text("PLAYER 1 WINS!", width/2, 375);
    }

    else if (player2Score > player1Score) {
      text("PLAYER 2 WINS!", width/2, 375);
    }

    else {
      text("TIE GAME!", width/2, 375);
    }
  }

  textSize(25);
  text("Press M to return to menu", width/2, 500);
}

void playerMenu() {
  background(30, 60, 40);

  fill(255);
  textAlign(CENTER, CENTER);

  textSize(60);
  text("DERBY KINGS", width/2, 100);

  textSize(25);
  text("Select Number of Players", width/2, 200);

  menuButton(300, "SINGLE PLAYER");
  menuButton(400, "TWO PLAYERS");
}

void autoPitch() {

  Ball currentBall = balls.get(balls.size() - 1);

  if (currentBall.active == true || currentBall.hitBall == true) {
    lastPitchTime = millis();
  }

  else if (millis() - lastPitchTime >= pitchInterval) {

    balls.clear();

    Ball newBall = new Ball(width/2, 400, 10, color(255));

    newBall.active = true;
    balls.add(newBall);

    lastPitchTime = millis();
  }
}

void displayHomeRun() {

  if (showHomeRun == true) {

    if (millis() - homeRunTime < 2000) {

      textAlign(CENTER, CENTER);

      fill(42);
      textSize(60);
      text("HOME RUN!", width/2, 155);

      fill(255, 215, 0);
      textSize(60);
      text("HOME RUN!", width/2, 150);

      fill(42);
      textSize(35);
      text(homeRunDistance + " FT", width/2, 210);
    }

    else {
      showHomeRun = false;
    }
  }
}

void startSwing() {
  swingFrame = 0;
  swingTime = millis();
  playerSwinging = true;
}

void updatePlayerSwing() {
  if (playerSwinging == true) {

    swingFrame = (millis() - swingTime) / swingInterval;

    if (swingFrame >= 8) {
      swingFrame = 0;
      playerSwinging = false;
    }
  }
}
