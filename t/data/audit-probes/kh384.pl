our $g = "aa"; sub f { for my $i (1, 2) { $g =~ s/a/b/; print "[$g]" } } f(); print "\n";
