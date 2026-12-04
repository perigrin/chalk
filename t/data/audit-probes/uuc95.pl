sub f { wantarray ? "l" : "s" } my $v = do { f() }; my @w = do { f() }; my $u = eval { f() }; my @t = eval { f() }; print "$v@w$u@t\n";
