use v5.38; my $n = 0; my @s = grep { $n++ % 2 } 1..5; say "@s$n";
