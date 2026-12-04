my $r = eval { eval { die "a\n" }; print "caught:$@"; die "b\n"; 1 }; print "outer:$@"; eval { 1 }; print "[", $@, "]\n"; my $ok = eval { die "x\n" } || "fallback"; print "$ok\n";
