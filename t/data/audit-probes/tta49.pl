use v5.38; my %h = (a => 1, b => 2); say $h{a} < $h{b} < 3 ? "y" : "n", $h{b} < $h{a} < 3 ? "y" : "n";
