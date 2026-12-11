sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } my @o = map { g($_); $_ } f(); print "[@o]\n";
