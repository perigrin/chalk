my @a = (1, 2, 3); sub f { $_[0] *= 10 } f($_) for @a; print "@a\n"; f($a[$_]) for 0..1; print "@a\n"; map { f($_) } @a; print "@a\n";
