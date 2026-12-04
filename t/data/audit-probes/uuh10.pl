use v5.38; my $d = "D"; sub f($x //= $d) { $x } say f(undef); $d = "E"; say f(undef), f("v");
