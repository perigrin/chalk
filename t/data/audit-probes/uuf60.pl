sub thrower { die "t\n" } sub mid { thrower(); "notreached" } my $r = eval { mid() }; print defined $r ? "d" : "u", $@; eval { eval { thrower() }; print "i:$@"; }; print "o:[$@]\n";
