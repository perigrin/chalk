my $r = [1, 2]; sub r { return (@$r, $r->[0] = 9) } print join(",", r()), "\n";
