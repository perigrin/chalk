my @a = ('a', 'b'); my @b = map { $_ . 'z' } @a; $_ .= '!' for @b; print "@a @b\n";
