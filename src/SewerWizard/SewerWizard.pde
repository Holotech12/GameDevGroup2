//Olivia Wang

import gifAnimation.*;
Wizard player;
ArrayList<Enemy> enemies = new ArrayList<Enemy>();
ArrayList<Projectile> playerProj = new ArrayList<Projectile>();
int score = 0, clickCount = 0, hitTime, lvl = 1;
boolean isPaused = false, startScreen = true, isDead = false, transition = false, menu = false;
PImage bg;
float bx = width/2, by = 526, bh = 40, bw = 190;
Timer wProj, castCount;
Item item;
Gif startscreen;
Projectile proj;
Room room;
Enemy slime;

void setup() {
  size(800, 600);
  bx = width/2;
  player = new Wizard(width/2, height/2, this);
  wProj = new Timer(750);
  castCount = new Timer(100);
  proj = new Projectile(200, 200, 5, 1, "player", this);
  item = new Item(100, 100, 1, "ee", this);
  room = new Room(0);
  slime = new Slime(int(random(width)), int(random(height)), 5);
  bg = room.bgList[0];
  startscreen = new Gif(this, "startscreen.gif");
  startscreen.loop();
  for (int i = 0; i < 2; i++) {
    enemies.add(new Spider(int(random(width)), int(random(height)), 1));
  }
}

void startLevel(int currlev) {
  if (currlev < 5) {
    bg = room.bgList[currlev - 1];
  }
  enemies.clear();
  playerProj.clear();
  if (player == null) {
    player = new Wizard(width/2, height/2, this);
  } else {
    player.pos.set(width/2, height/2);
  }
  int enemyCount = currlev - 1; // Level 1 = 2 bugs, Level 2 = 4 bugs.
  for (int i = 0; i < enemyCount; i++) {
    float rx = random(width);
    float ry = random(height);
    enemies.add(new Spider(int(rx), int(ry), currlev));
  }
  transition = true;
}

void mousePressed() {
  if (isDead &&
      mouseX >= bx - bw/2 && mouseX <= bx + bw/2 &&
      mouseY >= by - bh/2 && mouseY <= by + bh/2) {
    restart();
    return;
  }
  if (transition) {
    transition = false;
    return;
  }
  if (isPaused) return;
  float playerx, playery;
  playerx = player.pos.x;
  playery = player.pos.y;
  player.isCasting = true;
  clickCount++;
  castCount.start();
  if (player.freezeFrame == 0) {
    playerx -= 60;
  }
  if (player.freezeFrame == 1) {
    playerx += 60;
  }
  if (player.freezeFrame == 2) {
    playery -= 60;
  }
  if (player.freezeFrame == 3) {
    playery += 60;
  }
  if (clickCount == 1) {
    playerProj.add(new Projectile(playerx, playery, 5, player.freezeFrame, "player", this));
    wProj.start();
  }
  if (wProj.isFinished()) {
    playerProj.add(new Projectile(playerx, playery, 5, player.freezeFrame, "player", this));
    wProj.start();
  }
}

void restart() {
  score = 0;
  clickCount = 0;
  lvl = 1;
  isPaused = false;
  startScreen = true;
  isDead = false;
  transition = false;
  menu = false;
  enemies.clear();
  playerProj.clear();
  room.roomCount = 0;
  bg = room.bgList[0];
  if (player != null) {
    player.health = 50;
    player.pos.set(width/2, height/2);
    player.isCasting = false;
    player.pressed = false;
  }
  for (int i = 0; i < 2; i++) {
    enemies.add(new Spider(int(random(width)), int(random(height)), 1));
  }
  startscreen = new Gif(this, "startscreen.gif");
  startscreen.loop();
  slime = new Slime(int(random(width)), int(random(height)), 5);
  if (dist(slime.pos.x, slime.pos.y, width/2, height/2) < 150) {
    slime.pos.set(100, 100);
  }
}

void draw() {
  if (startScreen) {
    background(0);
    imageMode(CORNER);
    if (startscreen != null && startscreen.width > 1 && startscreen.height > 1) {
      image(startscreen, 0, 0, width, height);
    }
    textAlign(CENTER, CENTER);
    textSize(32);
    fill(255);
    text("Press any key to enter", width/2, height/2 + 100);
  } else {
    background(bg);
    if (!isPaused && !transition && !isDead && !menu) {
      player.updatePosition();
      player.display();
      player.stayOnScreen();
      // Update and draw all enemies
      for (int i = enemies.size() - 1; i >= 0; i--) {
        Enemy e = enemies.get(i);
        e.track(player.pos);
        if (e.canAttack(player) == true) {
          e.attack(player);
        }
        if (player.isHit(e) && millis() - hitTime >= 1000) {
          hitTime = millis();
          player.health -= e.dmg;
        }
        for (int j = 0; j < playerProj.size(); j++) {
          Projectile p = playerProj.get(j);
          if (p.isHit(e)) {
            score++;
            playerProj.remove(p);
            enemies.remove(e);
          }
        }
      }
      // Projectiles
      for (int j = 0; j < playerProj.size(); j++) {
        Projectile p = playerProj.get(j);
        if (p.isOffScreen()) {
          playerProj.remove(p);
        }
        p.move();
      }
      // Check if all enemies in the current level are defeated
      if (enemies.size() == 0) {
        room.display();
        if (room.isFall(player)) {
          room.roomCount++;
          lvl++;
          startLevel(lvl);
        }
      }
    }
    for (Enemy e : enemies) {
      e.display();
    }
    for (Projectile p : playerProj) {
      p.display();
    }
    slime.display();
    slime.track(player.pos);
    slime.attack(player);
    if (slime.trailHit(player.pos, 64)) {
      player.health -= 2;
    }
    infoPanel();
    if (transition) {
      screen('l');
    } else if (isPaused) {
      screen('p');
    } else if (menu) {
      screen('m');
    }
    if (player.health <= 0) {
      isDead = true;
      screen('d');
    }
  }
}

void screen(char type) {
  rectMode(CORNER);
  fill(0, 0, 0, 200);
  rect(0, 0, width, height);
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(48);
  switch (type) {
  case 'l':
    level();
    break;
  case 'p':
    paused();
    break;
  case 'd':
    death();
    break;
  case 'm':
    menu();
    break;
  }
}

void keyPressed() {
  if (startScreen) {
    startScreen = false;
    startscreen.stop();
    menu = true;
  } else if (menu) {
    if (key == ' ') {
      menu = false;
    }
    return;
  }
  if (transition && key == ' ') {
    transition = false;
    return;
  }
  if (key == 'p' || key == 'P') {
    isPaused = !isPaused;
  }
  if (!isPaused && !transition && !isDead && !menu) {
    if (key == 'a' || key == 'A' || key == 'd' || key == 'D' || key == 'w' ||
      key == 'W' || key == 's' || key == 'S') {
      player.pressed = true;
    }
    if (key == CODED) {
      if (keyCode == DOWN || keyCode == LEFT || keyCode == RIGHT || keyCode == UP) {
        player.pressed = true;
      }
    }
    player.setControls(key, keyCode, true);
  }
}

void death() {
  fill(245, 73, 39);
  text("GAME OVER", width/2, height/2 - 30);
  rectMode(CENTER);
  rect(width/2, 526, 200, 50);
  fill(0, 0, 0, 200);
  rect(width/2, 526, 190, 40);
  fill(100);
  text("Restart", width/2, 515);
}

void paused() {
  text("PAUSED", width/2, height/2 - 30);
  textSize(20);
  text("Press 'P' to Resume", width/2, height/2 + 30);
}

void level() {
  text("LEVEL " + lvl, width/2, height/2 - 40);
  textSize(22);
  text("Press SPACE or CLICK to start", width/2, height/2 + 30);
}

void menu() {
  textSize(24);
  text("WASD or arrow keys to move", width/2, height/2 - 90);
  text("Left click to fire projectile", width/2, height/2 - 30);
  text("Press 'P' to pause", width/2, height/2 + 30);
  text("Press SPACE to start", width/2, height/2 + 90);
}

void keyReleased() {
  player.pressed = false;
  player.setControls(key, keyCode, false);
}

void infoPanel() {
  fill(100, 0, 0);
  rectMode(CORNER);
  rect(20, 20, 200, 30);
  fill(0, 100, 0);
  rectMode(CORNER);
  rect(20, 20, player.health * 4, 30);
  // healthbar
}
