my $r = [1, 2]; sub c { $r->[1] = 9; "c" } sub r { (@$r, c()) } my $n = () = r(); my @l = r(); print "$n @l\n";
