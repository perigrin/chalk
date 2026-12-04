our $x = 1; sub f { join ",", map { $_ // "u" } @_ } sub c { $x = 9; "c" } print f(local($x), c()), "$x\n";
