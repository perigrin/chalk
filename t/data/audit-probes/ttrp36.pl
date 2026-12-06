open(my $o, ">&", \*STDOUT) or die; print $o "dup\n"; close $o; print "still\n";
