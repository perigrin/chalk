my $r = [1, 2]; sub c { push @$r, 9; "c" } my $f = sub { (@$r, c()) }; print join(",", $f->()), "\n";
