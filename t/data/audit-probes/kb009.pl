package P; our $V = 3; package main; my $t = 0; for (1 .. 3) { $t += $P::V; $P::V++ } print "$t $P::V\n";
