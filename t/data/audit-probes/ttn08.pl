my $r = [1, 2]; sub r { my @l = (@$r, ($r->[0] = 9)); @l } print join(",", r()), "\n";
