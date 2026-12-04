our @x = (1); sub f { join ",", map { $_ // "u" } @_ } print f(local($x[0]), $x[0] = 9), "@x\n";
