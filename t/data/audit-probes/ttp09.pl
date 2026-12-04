our $x = 1; our $y = 2; sub f { join ",", map { $_ // "u" } @_ } print f(local($x, $y), $y = 9), "$x$y\n";
