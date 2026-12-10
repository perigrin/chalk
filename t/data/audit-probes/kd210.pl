my @a = (1); sub f { $_[0] = 'z' } f($a[2]); print scalar(@a), "\n";
