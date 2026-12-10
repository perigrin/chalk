my @a = (1, 2); sub f { $_ *= 2 for @_ } f(@a); f(my @b = @a); print "@a @b\n";
