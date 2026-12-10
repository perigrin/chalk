my %h = (a => undef, b => 0); $h{$_} //= 'D' for qw(a b c); print join(',', map { "$_=$h{$_}" } sort keys %h), "\n";
