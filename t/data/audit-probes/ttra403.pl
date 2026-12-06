my $x = 1; sub c { $x = 9; "c" } sub r { ($x, c()) } my $n = () = r(); my @l = r(); print "$n @l\n";
