our %x = (k => 1); sub f { join ",", map { $_ // "u" } @_ } print f(local($x{k}), $x{k} = 9), "$x{k}\n";
