my $x = 1; sub c { $x = 9; "c" } my $s = join("", $x, c()) . "!"; print "$s\n";
