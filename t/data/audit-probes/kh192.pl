my $buf = ''; open(my $o, '>', \$buf) or die; printf $o "%03d", 7; close $o; print "[$buf]\n";
