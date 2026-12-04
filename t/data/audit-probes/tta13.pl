use v5.38; sub f($x //= []) { push @$x, 1; scalar @$x } say f(undef), f([1, 2]), f();
