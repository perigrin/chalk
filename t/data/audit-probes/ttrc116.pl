my $x = "a"; my $rx = \$x; sub c { $x = 9; "c" } my $t = [$$rx =~ s/z/b/r, c()]; print join(",", map { $_ // "u" } @$t), "\n";
