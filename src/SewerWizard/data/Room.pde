
class Room {
  int roomCount, x, y;
  PImage bg, hole;
  int choosingBg;
  //String [] coords = new String[4];
  ArrayList<int[]> coords = new ArrayList<>();
  PImage [] bgList = new PImage[4];
  //  PImage [] bgList = {loadImage("gamebackgrounda.png"), loadImage("gamebackgroundb.png")};
  PImage [] roomList = new PImage[4];
  Room(int roomCount) {
    this.roomCount = roomCount;
    hole = loadImage("hole.png");
    for (int i = 0; i < 4; i++) {
      choosingBg = int(random(1, 3));
      if (choosingBg == 1) {
        bgList[i] = (loadImage("gamebackgrounda.png"));
      } else {
        bgList[i] = (loadImage("gamebackgroundb.png"));
      }
      coords.add(new int[]{int(random(50, 750)), int(random(50, 550))});
      // if want to access coords  = coords.get(door number)[0 for x, 1 for y]
    }
    x = coords.get(roomCount)[0];
    y = coords.get(roomCount)[1];
  }
  void display() {
    fill(200);
    x = coords.get(roomCount)[0];
    y = coords.get(roomCount)[1];
    image(hole, x, y);
    //rect(x,y, 50, 50);
  }
  boolean isFall(Wizard w) {
    float d = dist(x, y, w.pos.x, w.pos.y);
    if (d<30) {
      return true;
    } else {
      return false;
    }
  }
}
