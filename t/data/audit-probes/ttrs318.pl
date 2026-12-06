my $r = eval { die "x\n" }; print defined $r ? "d" : "u", "\n";
