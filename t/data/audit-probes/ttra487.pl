my $r = [1, 2]; sub c { push @$r, 9; "c" } my $s = join("", @$r, c()) . "!"; print "$s\n";
