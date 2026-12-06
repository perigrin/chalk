my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } my $t = [$$w, c()]; print join(",", map { $_ // "u" } @$t), "\n";
