our $L = 'a'; sub f { local $L = 'b'; die "f\n" } eval { f() }; print "$L $@";
