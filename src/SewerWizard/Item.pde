// Paul Rets
class Item {
  // Member
  int x, y, size;
  char a, b, c, d, e, f, g, h, i, j, k;
  String type;
  // Constructor
  Item(int x, int y, int frame, String type, PApplet parent) {
    this.x = x;
    this.y = y;
    this.frame = frame;
    this.type = type;
    item = new Gif(parent, "item.gif");
  }


  boolean isHit(Wizard w) {
    float d = dist(x, y, w.x, w.y);
    if (d<30 && type != "item") {
      return true;
    } else {
      return false;
    }
  }
  void display(){
  
  }
}
