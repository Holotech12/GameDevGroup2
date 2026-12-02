// Paul Rets
class Item {
  // Member
  int x, y, size;
  String type;
  // Constructor
  Item(int x, int y) {
    this.x = x;
    this.y = y;
  }
  void grese() {
    float r = int(random(1, 5));
    if (r==1) {
    } else if (r==2) {
      
    } else if (r==3) {
      
    } else if (r==4) {
      
    } else if (r==5) {
      
    }
  }


  boolean isHit(Wizard w) {
    float d = dist(x, y, w.x, w.y);
    if (d<30 && type != "item") {
      return true;
    } else {
      return false;
    }
  }
  void display() {
  }
}
