my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } my $s = ($$w) . c(); print "$s\n";
