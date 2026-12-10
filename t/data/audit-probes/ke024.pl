use feature 'state'; sub g { state $s = 'ab'; for my $e ($s) { $e .= 'z'; print "$s " } } g(); g(); print "\n";
