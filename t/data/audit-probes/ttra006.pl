my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return (@$r, c()) } my $v = r(); print "$v\n";
