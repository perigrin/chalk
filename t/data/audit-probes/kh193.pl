my $buf = ''; open(my $o, '>', \$buf) or die; $o->print("m"); close $o; print "[$buf]\n";
