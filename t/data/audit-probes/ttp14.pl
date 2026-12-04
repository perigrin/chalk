our $x = 1; sub f { join ",", map { $_ // "u" } @_ } for my $i (1..2) { print f(local($x), $x = $i), ";" } print "$x\n";
