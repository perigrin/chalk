my @out; for my $i (1 .. 15) { push @out, ($i % 3 ? "" : "Fizz") . ($i % 5 ? "" : "Buzz") || $i } print "@out\n";
