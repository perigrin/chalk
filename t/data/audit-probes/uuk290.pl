my %x = (a => 1); my $r = \%x; sub c { $x{a} = 9; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($r->{a}, c()), "\n";
