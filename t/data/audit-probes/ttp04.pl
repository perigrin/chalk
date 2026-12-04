our $x = 1; sub f { join ",", map { $_ // "u" } @_ } sub t { f(local($x), $x = 9) } print t(), "$x\n";
