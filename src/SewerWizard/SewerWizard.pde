//Olivia Wang
import gifAnimation.*;
import processing.sound.*;
Wizard player;
ArrayList<Enemy> enemies = new ArrayList<Enemy>();
ArrayList<Projectile> playerProj = new ArrayList<Projectile>();
ArrayList<Item> items = new ArrayList<Item>();
int clickCount = 0, hitTime, lvl = 1, piercePower = 1, enemyType;
boolean win, isPaused = false, startScreen = true, isDead = false, transition = false, menu = false, bossBattle = false;
PImage bg;
float bx, by = 526, bh = 40, bw = 190;
Timer wProj, castCount;
SoundFile bgmusic, deathmusic, winner, bossMusic, shoot;
Gif startscreen, barframe;
Projectile proj;
Room room;
Boss rat;
void setup() {
  size(800, 600);
  bx = width / 2;
  player = new Wizard(width / 2, height / 2, this);
  wProj = new Timer(750);
  castCount = new Timer(100);
  room = new Room(0);
  bg = room.bgList[0];
  rat = new Boss(this);
  //winner = new SoundFile(this, "win.mp3");
  //bossMusic = new SoundFile(this, "ratmusic.mp3");
  deathmusic = new SoundFile(this, "deathMusic.mp3");
  bgmusic = new SoundFile(this, "SewerLvl1.mp3");
  shoot = new SoundFile(this, "projectileWizard.mp3");
  bgmusic.loop();
  loadGifs();
  spawnRandomEnemies(2, 1);
}
void loadGifs() {
  startscreen = new Gif(this, "startscreen.gif");
  startscreen.loop();
  barframe = new Gif(this, "healthBarFrame.gif");
  barframe.loop();
}
void spawnRandomEnemies(int count, int levelVal) {
  for (int i = 0; i < count; i++) {
    float rx = random(width);
    float ry = random(50, height);
    enemyType = int(random(1, 4));
    if (enemyType == 1) {
      enemies.add(new Spider(int(rx), int(ry), levelVal, this));
    } else if (enemyType == 2) {
      enemies.add(new Slime(int(rx), int(ry), levelVal, this));
    } else if (enemyType == 3) {
      enemies.add(new Spitter(int(rx), int(ry), levelVal, this));
    }
  }
}
void startLevel(int currlev) {
  if (currlev < 5) {
    bg = room.bgList[currlev - 1];
    enemies.clear();
    playerProj.clear();
    if (player == null) {
      player = new Wizard(width / 2, height / 2, this);
    } else {
      player.pos.set(width / 2, height / 2);
    }
    int enemyCount = currlev - 1;
    spawnRandomEnemies(enemyCount, currlev);
  }
  transition = true;
  if (currlev >= 5) {
    bossBattle = true;
  }
}
void restart() {
  deathmusic.stop();
  bgmusic.stop();
  //bossMusic.stop();
  clickCount = 0;
  lvl = 1;
  piercePower = 1;
  isPaused = false;
  startScreen = true;
  isDead = false;
  transition = false;
  menu = false;
  bossBattle = false;
  win = false;
  enemies.clear();
  playerProj.clear();
  room.roomCount = 0;
  bg = room.bgList[0];
  player = new Wizard(width / 2, height / 2, this);
  rat = new Boss(this);
  //bossMusic = new SoundFile(this, "ratmusic.mp3");
  deathmusic = new SoundFile(this, "deathMusic.mp3");
  bgmusic = new SoundFile(this, "SewerLvl1.mp3");
  shoot = new SoundFile(this, "projectileWizard.mp3");
  bgmusic.loop();
  spawnRandomEnemies(2, 1);
  loadGifs();
}
void mousePressed() {
  if (isDead &&
    mouseX >= bx - bw / 2 && mouseX <= bx + bw / 2 &&
    mouseY >= by - bh / 2 && mouseY <= by + bh / 2) {
    restart();
    return;
  } else if (win &&
    mouseX >= bx - bw / 2 && mouseX <= bx + bw / 2 &&
    mouseY >= by - bh / 2 && mouseY <= by + bh / 2) {
    restart();
    return;
    }
  if (transition) {
    transition = false;
    return;
  }
  if (isPaused || isDead) return;
  float playerx = player.pos.x;
  float playery = player.pos.y;
  player.isCasting = true;
  clickCount++;
  castCount.start();
  if (player.freezeFrame == 0) {
    playerx -= 60;
  } else if (player.freezeFrame == 1) {
    playerx += 60;
  } else if (player.freezeFrame == 2) {
    playery -= 60;
  } else if (player.freezeFrame == 3) {
    playery += 60;
  }
  if (clickCount == 1 || wProj.isFinished()) {
    shoot.play();
    playerProj.add(new Projectile(playerx, playery, player.freezeFrame, piercePower, "player", this));
    wProj.start();
    if (piercePower >= 2) {
      piercePower--;
    }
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
    text("Press any key to enter", width / 2, height / 2 + 100);
    return;
  }
  background(bg);
  if (bossBattle && !isDead && !win && !transition && !isPaused) {
    //bgmusic.stop();
    //deathmusic.stop();
    //bossMusic.loop();
    //    background(bg);
    player.updatePosition();
    player.stayOnScreen();
    rat.update(player);
    rat.display();
    player.display();
    //player projectiles
    for (int j = playerProj.size()-1; j >= 0; j--) {
      Projectile p = playerProj.get(j);
      p.move();
      if (p.isOffScreen()) {
        playerProj.remove(j);
        continue;
      }
      if (p.isHit(rat)) {
        rat.health -= p.damage;
        if (p.power >= 0) {
          playerProj.remove(j);
        }
      }
      for (int k = rat.snot.size() - 1; k >= 0; k--) {
        Projectile pe = rat.snot.get(k);
        if (p.isHit(pe)) {
          if (p.power == 0 && j < playerProj.size()) {
            playerProj.remove(j);
          }
          rat.snot.remove(k);
        }
      }
    }
    if (rat.health <= 0) {
      bossBattle = false;
      win = true;
    }
  }

  if (!isPaused && !transition && !isDead && !menu && !win) {
    player.updatePosition();
    player.stayOnScreen();
    for (int i = enemies.size() - 1; i >= 0; i--) {
      Enemy e = enemies.get(i);
      e.track(player.pos);
      if (e.canAttack(player)) {
        e.attack(player);
      }
      if (player.isHit(e) && millis() - hitTime >= 1000) {
        hitTime = millis();
        player.health -= e.dmg;
      }
      if (e.trailHit(player.pos, 64)) {
        player.health -= 2;
      }
      for (int h = e.enemyProj.size() - 1; h >= 0; h--) {
        Projectile pe = e.enemyProj.get(h);
        if (player.isHite(pe)) {
          player.health -= e.dmg;
          e.enemyProj.remove(h);
        }
      }
      for (int j = playerProj.size() - 1; j >= 0; j--) {
        Projectile p = playerProj.get(j);
        if (p.isHit(e)) {
          if (p.power == 0) {
            playerProj.remove(j);
          }
          e.health -= p.damage;
        }
        for (int k = e.enemyProj.size() - 1; k >= 0; k--) {
          Projectile pe = e.enemyProj.get(k);
          if (p.isHit(pe)) {
            if (p.power == 0 && j < playerProj.size()) {
              playerProj.remove(j);
            }
            e.enemyProj.remove(k);
          }
        }
      }
      if (e.health <= 0) {
        enemies.remove(i);
        if (random(1) < 0.4) {
          items.add(new Item(int(e.pos.x), int(e.pos.y), this));
        }
      }
    }
    updatePlayerProjectiles();
    for (int i = items.size() - 1; i >= 0; i--) {
      Item it = items.get(i);
      if (it.isHit(player)) {
        it.funct(player);
        items.remove(i);
      }
    }
    if (enemies.size() == 0 && !bossBattle && lvl <= 4) {
      room.display();
      if (room.isFall(player)) {
        room.roomCount++;
        lvl++;
        startLevel(lvl);
      }
    }
  }
  player.display();
  for (Enemy e : enemies) {
    e.display();
  }
  for (Projectile p : playerProj) {
    p.display();
  }
  for (Item i : items) {
    i.display();
  }
  infoPanel();
  if (transition) {
    screen('l');
  } else if (isPaused) {
    screen('p');
  } else if (menu) {
    screen('m');
  } else if (win){
      screen('w');
  }
  if (player.health <= 0 && !isDead) {
    bgmusic.stop();
    deathmusic.loop();
  }
  if (player.health <= 0) {
    isDead = true;
    screen('d');
  }
}
void updatePlayerProjectiles() {
  for (int j = playerProj.size() - 1; j >= 0; j--) {
    Projectile p = playerProj.get(j);
    if (p.isOffScreen()) {
      playerProj.remove(j);
    } else {
      p.move();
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
  case 'w':
  winn();
  break;
  }
}

void keyPressed() {
  if (startScreen) {
    startScreen = false;
    startscreen.stop();
    menu = true;
    return;
  }
  if (menu) {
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
    if (key == 'a' || key == 'A' || key == 'd' || key == 'D' ||
      key == 'w' || key == 'W' || key == 's' || key == 'S') {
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

void keyReleased() {
  player.pressed = false;
  player.setControls(key, keyCode, false);
}

void death() {
  fill(245, 73, 39);
  text("GAME OVER", width / 2, height / 2 - 30);
  rectMode(CENTER);
  rect(bx, by, bw + 10, bh + 10);
  fill(0, 0, 0, 200);
  rect(bx, by, bw, bh);
  fill(255);
  textSize(24);
  text("Restart", bx, by);
}
void winn(){
  fill(245, 240, 5);
  text("YOU WIN", width / 2, height / 2 - 30);
  rectMode(CENTER);
  rect(bx, by, bw + 10, bh + 10);
  fill(0, 0, 0, 200);
  rect(bx, by, bw, bh);
  fill(255);
  textSize(24);
  text("Restart", bx, by);
}
void paused() {
  text("PAUSED", width / 2, height / 2 - 30);
  textSize(20);
  text("Press 'P' to Resume", width / 2, height / 2 + 30);
}
void level() {
  text("LEVEL " + lvl, width / 2, height / 2 - 40);
  textSize(22);
  text("Press SPACE or CLICK to start", width / 2, height / 2 + 30);
}
void menu() {
  textSize(24);
  text("WASD or arrow keys to move", width / 2, height / 2 - 90);
  text("Left click to fire projectile", width / 2, height / 2 - 30);
  text("Press 'P' to pause", width / 2, height / 2 + 30);
  text("Press SPACE to start", width / 2, height / 2 + 90);
}
void infoPanel() {
  fill(100, 0, 0);
  rectMode(CORNER);
  rect(20, 20, 200, 30);
  fill(0, 100, 0);
  rect(20, 20, constrain(player.health * 2, 0, 200), 30);
  imageMode(CENTER);
  image(barframe, 120, 35);
}
