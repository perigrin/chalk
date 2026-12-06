my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { return (@$r, c()) } my $v = (r())[1]; print "$v\n";
