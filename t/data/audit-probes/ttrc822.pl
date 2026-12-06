my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } my $t = [${$w[0]}, c()]; print join(",", map { $_ // "u" } @$t), "\n";
