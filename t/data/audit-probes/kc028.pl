our $X = 1; my $y = $ENV{CHALK_NO_SUCH} // 5; my $r = \$y; sub g { $X } { local $X = $y; $X++; print g(), " $y "; } print "$X\n";
