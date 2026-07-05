void main(){
    var a = IO.readln("Ingrese el primer número: ");
    var b = IO.readln("Ingrese el segundo número: ");

    var resultado = Integer.parseInt(a) + Integer.parseInt(b);
    //IO.println("El resultado de la suma es: " + resultado);

    var salidaFormateada = String.format("%s + %s = %s", a, b, resultado);
    IO.println(salidaFormateada);
}