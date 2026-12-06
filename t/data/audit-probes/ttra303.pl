my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { (@x[0, 1], c()) } my $n = () = r(); my @l = r(); print "$n @l\n";
