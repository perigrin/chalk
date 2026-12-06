my $r = [1, 2]; sub c { $_++ for @$r; "c" } my $s = join("", @$r, c()) . "!"; print "$s\n";
