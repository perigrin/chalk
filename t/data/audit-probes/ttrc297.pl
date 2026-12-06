my $x = "a"; sub c { $x = 9; "c" } my $s = ((my $cp = $x)) . c(); print "$s\n";
