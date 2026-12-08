// Paul Rets
class Item {
  // Member
  int x, y, size;
  String type;
  char a, b, c, d, e;
  
  // Constructor
  Item(int x, int y) {
    this.x = x;
    this.y = y;
  }
  void grese() {
    float r = int(random(1, 5));
    if (r==1) {
      type = "a";
    } else if (r==2) {
     type = "b";
    } else if (r==3) {
      type = "c";
    } else if (r==4) {
      type = "d";
    } else if (r==5) {
      type = "e";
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
