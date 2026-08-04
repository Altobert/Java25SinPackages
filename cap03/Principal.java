
void main(){

    sayHi();
    sayHi("A lo shoro");
}

public void sayHi() {
    IO.println("Hi!");
}

public void sayHi(String name) {
    IO.println("Hi, " + name + "!");
}