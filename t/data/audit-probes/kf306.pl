sub g { $_[0] .= '!' } sub f { return ('ab', 'cd') } my @o = grep { g($_); 1 } f(); print "[@o]\n";
