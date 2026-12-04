my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { my @t = (@$r, c()); return @t } print join(",", r()), "\n";
