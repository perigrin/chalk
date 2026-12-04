my @a = ((), ()); my @b = ((), (), 1, ()); my $c = () = ((), ()); my @d = (()) x 5; my ($e) = ((), ()); print scalar(@a), scalar(@b), $c, scalar(@d), defined $e ? "d" : "u", "\n";
