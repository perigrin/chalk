my $x = sub { 1 }; sub c { $x = sub { 9 }; "c" } my ($p, $q) = ($x->(), c()); print $p // "u", "\n";
