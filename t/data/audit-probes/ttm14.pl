my %h = (a => 1); print "x\n"; my $v = $h{b}{c}; my @a = (1); print "y\n"; die { code => 3 } if @a > 5; print "z\n"; exit 0;
