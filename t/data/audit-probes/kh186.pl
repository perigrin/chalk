my $buf = "q"; my $fh; open($fh, '>>', \$buf) or die; print $fh "z"; close $fh; print "[$buf]\n";
