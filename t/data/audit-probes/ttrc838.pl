my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } my ($p, $q) = ($$w, c()); print $p // "u", "\n";
