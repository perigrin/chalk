my $f = 1; my %h; %h = (a => 1) if $f; print join(",", keys %h), "\n"; my %g = (b => 2) if $f; print join(",", keys %g), "\n";
