my @x = (2, 1); sub c { $x[1] = 9; "c" } sub r { return (sort { $a <=> $b } @x, c()) } my $v = (r())[1]; print "$v\n";
