my $j = "o"; sub f { for $j (1..3) { return $j if $j == 2 } } print f(), $j, "\n";
