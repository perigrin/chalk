my $x = 1; my $r = \$x; sub c { $$r++; "c" } my $s = $x . "," . c(); print "$s\n";
