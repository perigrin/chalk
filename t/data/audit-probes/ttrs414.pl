my $r = [1, 2]; sub c { push @$r, 9; "c" } sub ret { return (@$r, c()) } print join(",", ret()), "\n";
