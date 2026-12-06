my $r = [1, 2]; sub c { push @$r, 9; "c" } sub r { return (@$r, c()) } my $v = (r())[1]; print "$v\n";
