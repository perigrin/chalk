our $x = 1; sub f { $x = 7; join ",", map { $_ // "u" } @_ } print f(local($x)), "$x\n";
