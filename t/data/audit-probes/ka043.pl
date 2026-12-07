my %d = (add => sub { $_[0] + $_[1] }, mul => sub { $_[0] * $_[1] }); print join(",", map { $d{$_}->(3, 4) } sort keys %d), "\n";
