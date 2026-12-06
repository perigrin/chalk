my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my $s = join("", @$r, c()) . "!"; print "$s\n";
