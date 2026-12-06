my %h; my ($i, $j) = (3, 4); $h{$i, $j} = 1; print exists $h{3, 4} ? "e" : "n", exists $h{"3,4"} ? "e" : "n", "\n";
