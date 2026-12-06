my $x = "a"; my $cp; sub c { $cp = 9; "c" } my $s = (($cp = $x)) . c(); print "$s\n";
