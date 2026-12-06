my %h = (a => 1, b => 2); my %inv = reverse %h; $inv{3} = "c"; delete $inv{1}; print join(",", map { "$_=$inv{$_}" } sort keys %inv), "\n";
