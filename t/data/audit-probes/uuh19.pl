use v5.38; sub f($x = 5, $y //= $x) { "$x$y" } say f(), f(1), f(1, undef), f(undef, undef) =~ s/^$/e/r;
