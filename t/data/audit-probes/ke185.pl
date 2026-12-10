sub f { return ('ab', 'cd') } my @o = map { tr/a-z/A-Z/; $_ } f(); print "@o\n";
