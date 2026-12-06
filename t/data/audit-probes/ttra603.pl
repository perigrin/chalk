my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub r { (map { @$_ } @x, c()) } my $n = () = r(); my @l = r(); print "$n @l\n";
