our $g = "aa"; sub f { $g =~ s/a/b/; print "[$g]" } f(); f(); print "\n";
