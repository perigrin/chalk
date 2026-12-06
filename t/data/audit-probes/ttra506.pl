my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { return (@$r, c()) } my $v = (r())[1]; print "$v\n";
