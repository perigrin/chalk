my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { (@$r, c()) } my $n = () = r(); my @l = r(); print "$n @l\n";
