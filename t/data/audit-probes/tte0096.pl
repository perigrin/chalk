my $x = 1; my $r = \$x; sub c { $$r = 9; "c" } my $s = $x . "," . c(); print "$s\n";
