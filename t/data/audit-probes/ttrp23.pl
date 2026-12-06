my $f = "/tmp/_trp_$$.v"; open(my $o, ">", $f) or die; { my $old = select($o); $| = 1; print "to file\n"; select($old) } close $o; open(my $i, "<", $f) or die; print <$i>; close $i; unlink $f;
