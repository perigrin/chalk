my %h = (a => 1, b => 2); my $inv = {reverse %h}; print join(",", map { "$_=$inv->{$_}" } sort keys %$inv), "\n";
