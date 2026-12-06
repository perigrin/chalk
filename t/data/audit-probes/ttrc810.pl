my $x = sub { 1 }; sub c { $x = sub { 9 }; "c" } my $t = [$x->(), c()]; print join(",", map { $_ // "u" } @$t), "\n";
