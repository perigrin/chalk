our $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f(local($x), $x += 2, $x), "$x\n";
