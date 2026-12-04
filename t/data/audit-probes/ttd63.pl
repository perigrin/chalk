use v5.38; my $n = 0; my @s = map { $n += $_; $n } 1..3; say "@s$n";
