my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub r { return (map { @$_ } @x, c()) } my $v = (r())[1]; print "$v\n";
