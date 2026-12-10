my @a = (5, 6); for my $x (@a[0, 1]) { $x-- } my %h = (p => 1); $_ .= 'z' for @h{qw(p)}; print "@a $h{p}\n";
