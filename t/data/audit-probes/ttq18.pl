our $x = 1; sub f { join ",", map { $_ // "u" } @_ } print f(local($x), $x .= "a", $x), "$x\n";
