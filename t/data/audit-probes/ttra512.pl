my $r = [1, 2]; sub c { $_++ for @$r; "c" } my $f = sub { (@$r, c()) }; print join(",", $f->()), "\n";
