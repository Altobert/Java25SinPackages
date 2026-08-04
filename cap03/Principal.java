
void main(){

    sayHi();
    sayHi("A lo shoro");
    int sum = calculateSum(3, 4);
    IO.println("Sum: " + sum);
}

public void sayHi() {
    IO.println("Hi!");
}

public void sayHi(String name) {
    IO.println("Hi, " + name + "!");
}

public int calculateSum(int a, int b) {
    return a + b;
}