my $s = "abc"; print "[$s]"; open(my $o, '>', \$s) or die; print "[$s]"; close $o; print "[$s]\n";
