my @objs = map { {id => $_} } 1..3; my $pick = $objs[1]; my ($idx) = grep { $objs[$_] == $pick } 0..$#objs; my @others = grep { $_ != $pick } @objs; print $idx, scalar(@others), "\n";
