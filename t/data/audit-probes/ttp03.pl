our $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f(local($x) = 5, $x = 9), "$x\n";
