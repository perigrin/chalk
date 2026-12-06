my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { return (@$r, c()) } my $v = r(); print "$v\n";
