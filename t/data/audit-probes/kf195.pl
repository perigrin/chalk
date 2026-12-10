sub f { return ('ab', 'cd') } my @o = map { $_ .= '!'; $_ } f(); print "[@o]\n";
