my $s = ""; my $x = "outer"; { local $_ = "topic"; $s .= $_; for (1..2) { $s .= $_ } $s .= $_; } for my $i (1) { $s .= $x; my $x = "in"; $s .= $x } $s .= $x; print "$s\n";
