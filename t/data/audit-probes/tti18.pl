my $s = ""; for my $i (reverse 1..3) { $s .= $i } for my $c ("a".."e") { $s .= $c } for my $i (-2..2) { $s .= $i } for my $x (1.5..3.5) { $s .= $x } print "$s\n";
