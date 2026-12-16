//Karlyn Tran
import gifAnimation.*;
import processing.sound.*;
class Boss {
  Timer attackCd, dmgCd;
  PVector pos;
  int health, dmg, speed, orientation, attackStart;
  boolean isSlashing, isSneezing,sneezeFired;
  float slashRange = 100, slashHitDistance = 70, slashHitRadius = 45;
  ArrayList<Projectile> snot = new ArrayList<Projectile>();
  Gif[] walkFrames = new Gif[4];
  Gif[] slashFrames = new Gif[4];
  Gif[] sneezeFrames = new Gif[4];
  Gif currentGif;
  SoundFile sneeze, slash;
  Boss(PApplet parent) {
    pos = new PVector(width/2, 100);
    health = 400;
    dmg = 10;
    speed = 1;
    orientation = 3;
    attackCd = new Timer(1200);
    dmgCd = new Timer(700);
    attackCd.start();
    sneeze = new SoundFile(parent, "sneeze.mp3");
    slash = new SoundFile(parent, "slash.mp3");
    walkFrames[0] = new Gif(parent, "ratwalkl.gif");
    walkFrames[1] = new Gif(parent, "ratwalkr.gif");
    walkFrames[2] = new Gif(parent, "ratwalka.gif");
    walkFrames[3] = new Gif(parent, "ratwalkt.gif");
    slashFrames[0] = new Gif(parent, "ratslashl.gif");
    slashFrames[1] = new Gif(parent, "ratslashr.gif");
    slashFrames[2] = new Gif(parent, "ratslasha.gif");
    slashFrames[3] = new Gif(parent, "ratslasht.gif");
    sneezeFrames[0] = new Gif(parent, "ratsneezel.gif");
    sneezeFrames[1] = new Gif(parent, "ratsneezer.gif");
    sneezeFrames[2] = new Gif(parent, "ratsneezea.gif");
    sneezeFrames[3] = new Gif(parent, "ratsneezet.gif");
    for (int i = 0; i < 4; i++) {
      walkFrames[i].loop();
    }
    currentGif = walkFrames[orientation];
  }
  void update(Wizard w) {
    if (health <= 0) return;
    if (!isSlashing && !isSneezing) {
      track(w.pos);
      if (attackCd.isFinished()) {
        float d = PVector.dist(pos, w.pos);
        orientation = getOrientation(w.pos);
        if (d <= slashRange) {
          startSlash();
        } else {
          startSneeze();
        }
      }
    }
    updateSlash(w);
    updateSneeze();
    updateProjectiles(w);
  }

  void track(PVector target) {
    if (isSlashing || isSneezing) return;
    orientation = getOrientation(target);
    PVector dir = PVector.sub(target, pos);
    if (dir.mag() > slashRange * 0.7) {
      dir.normalize();
      dir.mult(speed);
      pos.add(dir);
    }
  }

  void startSlash() {
    if (isSlashing || isSneezing) return;
    slash.play();
    isSlashing = true;
    attackStart = millis();
    attackCd.start();
    currentGif = slashFrames[orientation];
    currentGif.play();
  }

  void updateSlash(Wizard w) {
    if (!isSlashing) return;
    PVector hitPos = getHitboxPos();
    float d = PVector.dist(hitPos, w.pos);
    if (d <= slashHitRadius && dmgCd.isFinished()) {
      w.health -= dmg;
      dmgCd.start();
    }
    //end animation after final frame
    if (currentGif.currentFrame() >=
        currentGif.getPImages().length - 1) {
      currentGif.stop();
      isSlashing = false;

      currentGif = walkFrames[orientation];
    }
  }

  void startSneeze() {
    if (isSlashing || isSneezing) return;
    sneeze.play();
    isSneezing = true;
    sneezeFired = false;
    attackStart = millis();
    attackCd.start();
    currentGif = sneezeFrames[orientation];
    currentGif.play();
  }

  void updateSneeze() {
    if (!isSneezing) return;
    int frame = currentGif.currentFrame();
    int totalFrames = currentGif.getPImages().length;
    // Fire once halfway through the animation
    if (!sneezeFired && frame >= totalFrames/2) {
      sneezeFired = true;
      snot.add(new Projectile(
        pos.x, pos.y, orientation, 1,
        "enemy", SewerWizard.this
      ));
    }
    //sneeze animation
    if (frame >= totalFrames - 1) {
      currentGif.stop();
      isSneezing = false;
      currentGif = walkFrames[orientation];
    }
  }

  void updateProjectiles(Wizard w) {
    for (int i = snot.size()-1; i >= 0; i--) {
      Projectile p = snot.get(i);
      p.move();
      if (p.isOffScreen()) {
        snot.remove(i);
        continue;
      }
      if (w.isHite(p)) {
        w.health -= dmg;
        snot.remove(i);
      }
    }
  }
  PVector getHitboxPos() {
    float dx = 0;
    float dy = 0;
    if (orientation == 0) dx = -slashHitDistance;
    else if (orientation == 1) dx = slashHitDistance;
    else if (orientation == 2) dy = -slashHitDistance;
    else if (orientation == 3) dy = slashHitDistance;
    return new PVector(pos.x + dx, pos.y + dy);
  }
  void display() {
    imageMode(CENTER);
    image(currentGif, pos.x, pos.y, 192, 192);
    // healthbar
    rectMode(CORNER);
    fill(255, 100, 100);
    rect(pos.x-50, pos.y-65, 100, 10);  
    fill(50, 255, 50);
    rect(pos.x-50, pos.y-65,
    constrain(health / 400.0, 0, 1) * 100, 10);
    // hitbox for debugging
    if (isSlashing) {
      PVector hitPos = getHitboxPos();
      noFill();
      stroke(255, 0, 0);
      ellipse(hitPos.x, hitPos.y,
        slashHitRadius*2, slashHitRadius*2);
      noStroke();
    }
    //boss projectiles
    for (Projectile p : snot) {
      p.display();
    }
  }
  int getOrientation(PVector w) {
    float dx = w.x - pos.x;
    float dy = w.y - pos.y;
    float angle = degrees(atan2(dy, dx));
    if (angle >= -45 && angle < 45) {
      return 1;
    } else if (angle >= 45 && angle < 135) {
      return 3;
    } else if (angle >= -135 && angle < -45) {
      return 2;
    } else {
      return 0;
    }
  }
}
