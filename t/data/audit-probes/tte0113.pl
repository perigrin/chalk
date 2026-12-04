my $x = 1; my $r = \$x; sub c { $x = 9; "c" } my $s = $$r . "," . c(); print "$s\n";
