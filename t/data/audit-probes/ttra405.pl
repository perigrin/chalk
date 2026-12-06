my $x = 1; sub c { $x = 9; "c" } sub r { return ($x, c()) } my $v = r(); print "$v\n";
