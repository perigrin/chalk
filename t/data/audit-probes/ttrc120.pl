my $x = "a"; my $rx = \$x; sub c { $x = 9; "c" } my ($p, $q) = ($$rx =~ s/z/b/r, c()); print $p // "u", "\n";
