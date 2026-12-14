// Paul Rets
import gifAnimation.*;
class Item {
  // Member
  int x, y, size;
  char type;
  Gif book;
  // Constructor
  Item(int x, int y, PApplet parent) {
    this.x = x;
    this.y = y;
    float r = int(random(1, 5));
    if (r==1) {
      type = 'a';
      book = new Gif(parent, "book1.gif");
    } else if (r==2) {
      type = 'b';
      book = new Gif(parent, "book2.gif");
    } else if (r==3) {
      type = 'c';
      book = new Gif(parent, "book3.gif");
    }
  }
  void display() {
  }
  void funct(Wizard w){
    if (type=='a') {
       w.health+=15;
    } else if (type =='b'){
      w.health += 45;
    } else {
      piercePower+=1;
    }
  }
  boolean isHit(Wizard t){
    float d = dist(x,y, t.pos.x, t.pos.y);
    if(d<30){
      return true;
    }else{ return false;}
  }
}
