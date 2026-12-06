my @x = (2, 1); sub c { $x[1] = 9; "c" } sub r { (sort { $a <=> $b } @x, c()) } my $n = () = r(); my @l = r(); print "$n @l\n";
