my $r = [1, 2]; sub c { $r = [7]; "c" } my $k = $r; sub r { return (@$r, c()) } print join(",", r()), "\n";
