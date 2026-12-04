our $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f(local($x), $x--, $x), "$x\n";
