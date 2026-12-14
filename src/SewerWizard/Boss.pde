import gifAnimation.*;
class Boss {
  Timer attackCd, slashDuration, dmgCd;
  Gif rat;
  PVector pos;
  int x, y, dmg, speed, orientation, health, fireTime;
  boolean isSneezing, isSlashing;
  float slashRange = 70;
  float slashHitRadius = 45;
  ArrayList<Projectile> snot = new ArrayList<Projectile>();
  Gif [] walkFrames = new Gif[4];
  Gif [] slashFrames = new Gif[4];
  Gif [] sneezeFrames = new Gif[4];
  Gif currentGif;
  Boss(PApplet parent) {
    x = width/2;
    y = 100;
    health = 1600;
    speed = 1;
    pos = new PVector(x, y);
    attackCd = new Timer(1000);
    slashDuration = new Timer(400);
    dmgCd = new Timer(700);
    orientation = 3;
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
      slashFrames[i].loop();
      sneezeFrames[i].loop();
    }
    currentGif = walkFrames[orientation];
    //size = 70;
  }
  void display() {
    imageMode(CENTER);
    if (!isSneezing && !isSlashing) {
      currentGif = walkFrames[orientation];
    }
    if (isSneezing) {
      currentGif = sneezeFrames[orientation];
    }
    if (isSlashing) {
      currentGif = slashFrames[orientation];
    }
    image(currentGif, pos.x, pos.y);
  }
  void track(PVector target) {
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
  void sneeze() {
    if (isSneezing) {
      fireTime = millis();
      snot.add(new Projectile(pos.x, pos.y, orientation, 1, "enemy", SewerWizard.this));
      attackCd.start();
    }
  }
  void startSlash() {
    if (!isSlashing && attackCd.isFinished()) {
      isSlashing = true;
      slashDuration.start();
      attackCd.start();
      currentGif = slashFrames[orientation];
    }
  }
  PVector getHitboxPos() {
    float dx = 0;
    float dy = 0;
    if (orientation == 0) dx = -slashRange;
    else if (orientation == 1) dx = slashRange;
    else if (orientation == 2) dy = -slashRange;
    else if (orientation == 3) dy = slashRange;
    return new PVector(pos.x + dx, pos.y + dy);
  }
  void updateSlash(Wizard w) {
  if (!isSlashing) return;

  currentGif = slashFrames[orientation];
  PVector hitPos = getHitboxPos();

  // Optional: draw hitbox while debugging
   noFill();
   stroke(255, 0, 0);
   ellipse(hitPos.x, hitPos.y, slashHitRadius * 2, slashHitRadius * 2);

  float d = dist(hitPos.x, hitPos.y, w.pos.x, w.pos.y);
  if (d <= slashHitRadius && dmgCd.isFinished()) {
    w.health -= dmg;
    dmgCd.start();
  }

  if (dmgCd.isFinished()) {
    isSlashing = false;
    currentGif = walkFrames[orientation];
  }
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
