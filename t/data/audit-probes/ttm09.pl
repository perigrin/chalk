local $SIG{__DIE__} = sub { print "D:$_[0]" }; my $r = eval { die "x\n"; 1 }; print "after:", defined $r ? "d" : "u", ":$@";
