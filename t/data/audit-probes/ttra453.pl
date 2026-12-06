my $r = [1, 2]; sub c { push @$r, 9; "c" } sub r { (@$r, c()) } my $n = () = r(); my @l = r(); print "$n @l\n";
