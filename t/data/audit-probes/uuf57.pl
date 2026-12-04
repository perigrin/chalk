my $r = eval { eval { die "in\n" }; print "c:$@"; die "out\n"; 1 }; print "o:$@"; print defined $r ? "d" : "u", "\n";
