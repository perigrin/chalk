my @a = ('a', 'b'); $_ .= '!' for map { $_ } @a; print "@a\n";
