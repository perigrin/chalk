use v5.38; sub f ($s) { for my $w (split /,/, $s) { $w =~ s/^\s+//; print "[$w]" } print "\n" } f('a, b');
