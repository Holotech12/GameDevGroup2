//Torbjorn Harvey
import gifAnimation.*;
import processing.sound.*;
class Enemy {
  boolean isDashing = false, attacking, isTrailing;
  PVector pos, dashDir;
  int x, y, size, speed, dashSpeed, dashFrms, dashMaxFrms, health, lvl, dmg, fireTime, orientation;
  ArrayList<PVector> trail = new ArrayList<PVector>();
  Gif [] turnFrames = new Gif[4];
  int maxTrailLength = 50; // max length
  float trailRadius = 15;  // size of node
  ArrayList<Projectile> enemyProj = new ArrayList<Projectile>();
  PImage skull;
  SoundFile sound;
  Timer cooldown;
  Timer damageCd = new Timer(1000);
  Timer trailDuration;
  Enemy() {
  }
  void track(PVector target) {
    if (isDashing) {
      orientation = getOrientation(target);
      PVector move = PVector.mult(dashDir, dashSpeed);
      pos.add(move);
      dashFrms++;
      if (dashFrms >= dashMaxFrms) {
        isDashing = false; // stop dashing after reaching max frames
      }
    } else {
      if (millis() - fireTime >= 1000) {
        orientation = getOrientation(target);
        PVector dir = PVector.sub(target, pos);
        if (dir.mag() > 2) {
          dir.normalize();
          dir.mult(speed);
          pos.add(dir);
        }
      }
    }
  }
  boolean canAttack(Wizard w) {
    float d = dist(pos.x, pos.y, w.pos.x, w.pos.y);
    //println("distance from player: " + d);
    if (d<=200 && cooldown.isFinished() && !isTrailing) {
      return true;
    } else {
      return false;
    }
  }
  void attack(Wizard w) {
    w.health -= dmg;
    cooldown.start();
  }
  void display() {
    imageMode(CENTER);
    image(turnFrames[orientation], pos.x, pos.y);
    if (health < lvl*20) {
      rectMode(CORNER);
      fill(255, 100, 100);
      float ratio = float(health) / (lvl * 20);
      rect(pos.x-40, pos.y-50, 80, 10);
      fill(50, 255, 50);
      rect(pos.x-40, pos.y-50, ratio*80, 10);
    }
    drawTrail();
    drawProj();
  }
  void drawProj() {
    if (enemyProj.size() > 0) {
      for (int j =0; j <enemyProj.size(); j++) {
        attacking = true;
        Projectile p = enemyProj.get(j);
        if (p.isOffScreen()) {
          enemyProj.remove(p);
        }
        p.display();
        p.move();
      }
    }
  }
  void drawTrail() {
    if (isTrailing) {
      if (trail.size() < maxTrailLength) {
        trail.add(pos.copy());
      }
      // draw each item in the trail
      fill(70, 155, 50, 150);
      noStroke();
      for (PVector node : trail) {
        ellipse(node.x, node.y, trailRadius * 2, trailRadius * 2);
      }
      if (trailDuration.isFinished()) {
        isTrailing = false;
        trail.clear();
        cooldown.start();
      }
    }
  }
  boolean isOffScreen() {
    if (y>height+size/2) {
      return true;
    } else {
      return false;
    }
  }
  boolean trailHit(PVector playerPos, float playerRadius) {
    for (PVector node : trail) {
      float distance = PVector.dist(playerPos, node);
      // check if the distance is less than the two radii combined
      if (distance < playerRadius + trailRadius + 15 && damageCd.isFinished()) {
        damageCd.start();
        return true;
      }
    }
    return false;
  }
  int getOrientation(PVector w) {
    float dx = w.x - pos.x;
    float dy = w.y - pos.y;
    float angle = degrees(atan2(dy, dx));
    if (angle >= -45 && angle < 45) {
      return 1; // right
    } else if (angle >= 45 && angle < 135) {
      return 3; // toward
    } else if (angle >= -135 && angle < -45) {
      return 2; // away
    } else {
      return 0; //left
    }
  }
}


class Spider extends Enemy {
  Spider(int x, int y, int lvl, PApplet parent) {
    this.x = x;
    this.y = y;
    this.lvl = lvl;
    health = lvl*20;
    speed = lvl/2;
    pos = new PVector(x, y);
    size = 100;
    cooldown = new Timer(1300);
    cooldown.start();
    dmg = lvl*2;
    dashSpeed = speed*3;
    dashFrms = 0;
    dashMaxFrms = 30;
    orientation = 0;
    sound = new SoundFile(parent, "dash.mp3");
    turnFrames[0] = new Gif(parent, "dashenemyl.gif");
    turnFrames[1] = new Gif(parent, "dashenemyr.gif");
    turnFrames[2] = new Gif(parent, "dashenemya.gif");
    turnFrames[3] = new Gif(parent, "dashenemyt.gif");
    for (int i = 0; i < 4; i++) {
      turnFrames[i].loop();
    }
  }

  @Override
    void attack(Wizard w) {
    sound.play();
    dashDir = PVector.sub(w.pos, pos);
    dashDir.normalize();
    isDashing = true;
    dashFrms = 0;
    cooldown.start();
  }
}
class Slime extends Enemy {
  Slime(int x, int y, int lvl, PApplet parent) {
    this.x = x;
    this.y = y;
    this.lvl = lvl;
    health = lvl*20;
    speed = lvl/2;
    pos = new PVector(x, y);
    size = 100;
    cooldown = new Timer(int(random(0, 13))*100+1000);
    trailDuration  = new Timer(int(random(1, 10))*100+1000);
    cooldown.start();
    dmg = 2;
    orientation = 0;
    sound = new SoundFile(parent, "trail.mp3");
    turnFrames[0] = new Gif(parent, "trailenemyl.gif");
    turnFrames[1] = new Gif(parent, "trailenemyr.gif");
    turnFrames[2] = new Gif(parent, "trailenemya.gif");
    turnFrames[3] = new Gif(parent, "trailenemyt.gif");
    for (int i = 0; i < 4; i++) {
      turnFrames[i].loop();
    }
  }
  @Override
    void attack(Wizard w) {
    sound.play();
    trail.clear();// clear list
    isTrailing = true;
    trailDuration.start();
    cooldown.start();
  }
  @Override
    boolean canAttack(Wizard w) {
    if (!isTrailing && cooldown.isFinished() && speed>0) {
      return true;
    } else {
      return false;
    }
  }
}
class Spitter extends Enemy {
  Spitter(int x, int y, int lvl, PApplet parent) {
    this.x = x;
    this.y = y;
    this.lvl = lvl;
    health = lvl*20;
    speed = lvl/2;
    pos = new PVector(x, y);
    size = 100;
    cooldown = new Timer(int(random(5, 11))*100+2000);
    cooldown.start();
    dmg = lvl*2;
    orientation = 0;
    sound = new SoundFile(parent, "projectileEnemy.mp3");
    turnFrames[0] = new Gif(parent, "spitterl.gif");
    turnFrames[1] = new Gif(parent, "spitterr.gif");
    turnFrames[2] = new Gif(parent, "spittera.gif");
    turnFrames[3] = new Gif(parent, "spittert.gif");
    for (int i = 0; i < 4; i++) {
      turnFrames[i].loop();
    }
  }

  @Override
    void attack(Wizard w) {
    sound.play();
    fireTime = millis();
    enemyProj.add(new Projectile(pos.x, pos.y, orientation, 1, "enemy", SewerWizard.this));
    cooldown.start();
  }
  @Override
    boolean canAttack(Wizard w) {
    if (cooldown.isFinished() && speed>0) {
      return true;
    } else {
      return false;
    }
  }
}
