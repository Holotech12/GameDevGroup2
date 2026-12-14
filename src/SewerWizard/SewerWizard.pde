//Olivia Wang
import gifAnimation.*;
import processing.sound.*;
Wizard player;
ArrayList<Enemy> enemies = new ArrayList<Enemy>();
ArrayList<Projectile> playerProj = new ArrayList<Projectile>();
int clickCount = 0, hitTime, lvl = 1, piercePower = 1, enemyType;
boolean isPaused = false, startScreen = true, isDead = false, transition = false, menu=false, bossBattle = false;
PImage bg;
Timer wProj, castCount;
Item item;
Gif startscreen, barframe;
Projectile proj;
Room room;
Boss rat;
void setup() {
  size(800, 600);
  player = new Wizard(width/2, height/2, this);
  wProj = new Timer(750);
  castCount = new Timer(100);
  //item = new Item(100, 100, 1, "ee", this);
  room = new Room(0);
  //slime = new Slime(int(random(width)), int(random(height)), 5, this);
  bg = room.bgList[0];
  rat = new Boss(this);
  startscreen = new Gif(this, "startscreen.gif");
  startscreen.loop();
  barframe = new Gif(this, "healthBarFrame.gif");
  barframe.loop();
  for (int i =0; i<2; i++) {
    enemyType = int(random(1, 4));
    if (enemyType == 1) {
      enemies.add(new Spider(int(random(width)), int(random(50, height)), 1, this));
    } else if (enemyType == 2) {
      enemies.add(new Slime(int(random(width)), int(random(50, height)), 1, this));
    } else if (enemyType == 3) {
      enemies.add(new Spitter(int(random(width)), int(random(50, height)), 1, this));
    }
  }
}
void startLevel(int currlev) {
  if (currlev < 5) {
    bg = room.bgList[currlev-1];
    enemies.clear();
    playerProj.clear();
    if (player == null) {
      player = new Wizard(width/2, height/2, this);
    } else {
      player.pos.set(width/2, height/2);
    }
    int enemyCount = currlev - 1; // Level 1 = 2 bugs, Level 2 = 4 bugs
    for (int i = 0; i < enemyCount; i++) {
      float rx = random(width);
      float ry = random(50, height);
      enemyType = int(random(1, 4));
      if (enemyType == 1) {
        enemies.add(new Spider(int(rx), int(ry), currlev, this));
      } else if (enemyType == 2) {
        enemies.add(new Slime(int(rx), int(ry), currlev, this));
      } else if (enemyType == 3) {
        enemies.add(new Spitter(int(rx), int(ry), currlev, this));
      }
    }
  }
  transition = true;
  if (currlev >=5) {
    bossBattle = true;
  }
}
void mousePressed() {
  if (transition) {
    transition = false;
    return;
  }
  if (isPaused) return;
  float playerx, playery;
  playerx = player.pos.x;
  playery = player.pos.y;
  player.isCasting = true;
  clickCount ++;
  castCount.start();
  if (player.freezeFrame == 0) {
    playerx -=60;
  }
  if (player.freezeFrame == 1) {
    playerx +=60;
  }
  if (player.freezeFrame == 2) {
    playery -=60;
  }
  if (player.freezeFrame == 3) {
    playery +=60;
  }
  if (clickCount == 1) {
    playerProj.add(new Projectile(playerx, playery, player.freezeFrame, piercePower, "player", this));
    wProj.start();
    if (piercePower >=2) {
      piercePower --;
    }
  }
  if (wProj.isFinished()) {
    playerProj.add(new Projectile(playerx, playery, player.freezeFrame, piercePower, "player", this));
    wProj.start();
    if (piercePower >=2) {
      piercePower --;
    }
  }
}

void draw() {
  if (startScreen) {
    background(0);
    image(startscreen, 0, 0, width, height);
    textAlign(CENTER, CENTER);
    textSize(32);
    fill(255);
    text("Press any key to enter", width/2, height/2+100);
  }
  if (bossBattle) {
    background(bg);
    player.updatePosition();
    player.display();
    player.stayOnScreen();
    rat.display();
    rat.track(player.pos);
    infoPanel();
    for (int j =0; j <playerProj.size(); j++) {
      Projectile p = playerProj.get(j);
      if (p.isOffScreen()) {
        playerProj.remove(p);
      }
      p.move();
    }
    for (Projectile p : playerProj) {
      p.display();
    }
    if (isPaused) {
      screen('p');
    }
    if (transition) {
      screen('l');
    }
  }
  if (!startScreen && !bossBattle) {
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
        if (e.trailHit(player.pos, 64)) {
          player.health -= 2;
        }
        for (int h =0; h < e.enemyProj.size(); h ++) {
          Projectile pe = e.enemyProj.get(h);
          if (player.isHite(pe)) {
            player.health -= e.dmg;
            e.enemyProj.remove(pe);
          }
        }
        for (int j = 0; j<playerProj.size(); j ++) {
          Projectile p = playerProj.get(j);
          if (p.isHit(e)) {
            if (p.power == 0) {
              playerProj.remove(p);
            }
            e.health -= p.damage;
          }
          for (int k = 0; k<e.enemyProj.size(); k ++) {
            Projectile pe = e.enemyProj.get(k);
            if (p.isHit(pe)) {
              if (p.power == 0) {
                playerProj.remove(p);
              }
              e.enemyProj.remove(pe);
            }
          }
        }
        if (e.health <= 0) {
          enemies.remove(e);
        }
      }
      //projectiles
      for (int j =0; j <playerProj.size(); j++) {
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
          room.roomCount ++;
          //bg = room.bgList[room.roomCount];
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
    if (key==' ') {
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
    if (key == 'a' || key == 'A' || key == 'd'|| key == 'D'||key == 'w'||
      key == 'W'||key == 's'|| key == 'S') {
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
  fill(100, 0, 0);
  text("GAME OVER", width/2, height/2 - 30);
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
  rect(20, 20, player.health * 2, 30);
  imageMode(CENTER);
  image(barframe, 120, 35);
  // healthbar
}
