my $x = "a"; sub rv { $x } sub c { $x = 9; "c" } my $s = (rv()) . c(); print "$s\n";
