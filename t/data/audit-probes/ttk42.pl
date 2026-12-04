my @log; sub lg { push @log, "@_"; scalar @log } sub a1 { lg("a1"); b1(@_) + 1 } sub b1 { lg("b1"); $_[0] * 2 } my $r = a1(a1(1)); lg("end") for 1..2; print "$r @log\n";
