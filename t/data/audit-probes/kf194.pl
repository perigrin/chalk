sub f { return ('ab', 'cd') } my @o = map { s/./X/; $_ } f(); print "[@o]\n";
