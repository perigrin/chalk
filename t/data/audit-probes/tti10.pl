my $s = ""; my $i = 0; { $i++; $s .= $i; redo if $i < 3; } { $s .= "b"; last; $s .= "never" } print "$s\n";
