my %h = (a => 1, b => 2); my %inv = map { $h{$_} => $_ } keys %h; print join(",", map { "$_=$inv{$_}" } sort keys %inv), "\n";
