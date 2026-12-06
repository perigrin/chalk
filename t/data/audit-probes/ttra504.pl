my $r = [1, 2]; sub c { $_++ for @$r; "c" } sub r { return (@$r, c()) } my ($p, $q, $s) = r(); print join(",", map { $_ // "u" } $p, $q, $s), "\n";
