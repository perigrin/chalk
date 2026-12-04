use v5.38; my $r = eval { f(1, 2); 1 } ? "ok" : "died"; sub f($x) { $x } say $r; my $q = eval { f(); 1 } ? "ok" : "died"; say $q;
