my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { if ($_[0]) { return (@$r, c()) } return } print join(",", r(1)), "\n";
