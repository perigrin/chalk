my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } $_ .= "!" for (($x, $y) = ($y, $x))[0]; print "|$x $y @a $h{k}\n";
