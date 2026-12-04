my $x = 1; my $z = 5; my $r = \$x; sub c { $r = \$z; "c" } my $s = $$r . "," . c(); print "$s\n";
