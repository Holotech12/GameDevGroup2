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
  void randomItemTable() {
    float r = int(random(1, 5));
    if (r==1) {
      type = "a";
    } else if (r==2) {
      type = "b";
    } else if (r==3) {
      type = "c";
    }
  }
  void display() {
  }
}
