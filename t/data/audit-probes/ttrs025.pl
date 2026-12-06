sub set { $_[0]++ } my $x = 1; set($x + 1); set("$x"); set($x . "a"); print "alive $x\n";
