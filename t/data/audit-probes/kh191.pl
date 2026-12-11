my $buf = ''; open(my $o, '>', \$buf) or die; my $old = select($o); print "x"; select($old); close $o; print "[$buf]\n";
