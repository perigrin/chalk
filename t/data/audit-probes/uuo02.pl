my $f = @ARGV ? 0 : 1; my %g = (b => 2) if $f; print join(",", keys %g), "\n";
