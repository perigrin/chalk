my $x = "a"; sub c { $x = 9; "c" } my $s = (ref(\$x)) . c(); print "$s\n";
