sub f { return (' ab', ' cd') } my @o = grep { s/^\s+//; 1 } f(); print "[@o]\n";
