my @a = ('a', 'b'); $_ .= '!' for grep { 1 } @a; print "@a\n";
