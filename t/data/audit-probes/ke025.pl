use feature 'state'; sub g { state $s = 'ab'; for my $e ($s) { $s .= 'y'; print "$e " } } g(); g(); print "\n";
