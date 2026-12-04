my @x = (1, 2); my $r = \@x; sub c { $x[0] = 9; "c" } my $s = $$r[0] . "," . c(); print "$s\n";
