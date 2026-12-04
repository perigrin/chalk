my $x = 1; my $cf = sub { $x }; sub c { $x = 9; "c" } my $s = $cf->() . "," . c(); print "$s\n";
