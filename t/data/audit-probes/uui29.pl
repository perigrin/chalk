my $j; for $j (1..3) { last if $j == 2 } print defined $j ? "d$j" : "u", "\n";
