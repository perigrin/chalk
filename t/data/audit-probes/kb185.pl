my %h = (a => 1); %h = (%h, b => 2); my %inv = reverse %h; print join(',', map { "$_$inv{$_}" } sort keys %inv), "\n";
