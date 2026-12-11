my $buf = ''; open(my $o, '>', \$buf) or die; for my $i (1, 2) { print $o $i; print "[$buf]" } close $o; print "[$buf]\n";
