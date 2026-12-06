my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { return (reverse @x, c()) } my $v = (r())[1]; print "$v\n";
