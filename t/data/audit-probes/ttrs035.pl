sub set { my $r = \$_[0]; $$r = 9 } set(1); print "alive\n";
