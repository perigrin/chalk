open(my $o, '>', \my $buf) or die; print $o "xy"; close $o; print "[$buf]\n";
