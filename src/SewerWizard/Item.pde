// Paul Rets
import gifAnimation.*;
class Item {
  // Member
  int x, y, size;
  char type;
  Gif book1, book2, book3;
  // Constructor
  Item(PApplet parent) {
    this.x = height/2;
    this.y = width/2;
    float r = int(random(1, 5));
    if (r==1) {
      type = 'a';
      book1 = new Gif(parent, "book1.gif");
      book2 = new Gif(parent, "book2.gif");
      book3 = new Gif(parent, "book3.gif");
    } else if (r==2) {
      type = 'b';
    } else if (r==3) {
      type = 'c';
    }
  }
  void display() {
    if (type=='a') {
      image(book1, x, y);
    } else if (type=='b') {
      image(book1, x, y);
    } else if (type=='c') {
      image(book3, x, y);
    }
  }
  void funct(Wizard w) {
    if (type=='a') {
      w.health+=15;
    } else if (type =='b') {
      w.health+=45;
    } else if (type=='c') {
      piercePower+=1;
    }
  }
  boolean isHit(Wizard t) {
    float d = dist(x, y, t.pos.x, t.pos.y);
    if (d<30) {
      return true;
    } else {
      return false;
    }
  }
}
