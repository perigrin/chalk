my %x = (a => 1); my $k = "a"; sub c { $k = "b"; "c" } sub f { join ",", map { $_ // "u" } @_ } print f($x{$k}, c()), "\n";
