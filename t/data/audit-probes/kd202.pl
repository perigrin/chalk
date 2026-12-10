my @a = ('a', 'b'); my @b = grep { 1 } @a; $_ .= '!' for @b; print "@a @b\n";
