my $s = ""; { local *STDOUT; open(STDOUT, ">", \$s) or die; print "captured" } print "got:$s\n";
